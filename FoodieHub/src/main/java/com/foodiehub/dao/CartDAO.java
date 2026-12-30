package com.foodiehub.dao;

import com.foodiehub.model.Cart;
import com.foodiehub.model.CartItem;
import com.foodiehub.util.AppConstants;
import com.foodiehub.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object managing `cart` and `cart_items`.
 * Always fetches live prices from `food_items` on the server so clients
 * cannot tamper with prices or subtotals.
 */
public class CartDAO {

    public Cart getCartByUserId(int userId) throws SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            Cart cart = findCartHeader(conn, userId);
            if (cart == null) {
                int newCartId = createCart(conn, userId);
                cart = new Cart();
                cart.setCartId(newCartId);
                cart.setUserId(userId);
                return cart;
            }
            cart.setItems(findCartItems(conn, cart.getCartId()));
            return cart;
        }
    }

    /**
     * Adds a food item to the customer's cart.
     * Returns: "ADDED", "UNAVAILABLE", or "DIFFERENT_RESTAURANT".
     */
    public String addItem(int userId, int foodId, int quantity, boolean replaceCart) throws SQLException {
        if (quantity < AppConstants.MIN_CART_QTY) {
            quantity = AppConstants.MIN_CART_QTY;
        }
        if (quantity > AppConstants.MAX_CART_QTY) {
            quantity = AppConstants.MAX_CART_QTY;
        }

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 1. Verify food item exists, is available, and its restaurant is active
                String foodSql = "SELECT f.restaurant_id, f.is_available, r.is_active "
                               + "FROM food_items f JOIN restaurants r ON f.restaurant_id = r.restaurant_id "
                               + "WHERE f.food_id = ?";
                int foodRestaurantId;
                try (PreparedStatement ps = conn.prepareStatement(foodSql)) {
                    ps.setInt(1, foodId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next() || !rs.getBoolean("is_available") || !rs.getBoolean("is_active")) {
                            conn.rollback();
                            return "UNAVAILABLE";
                        }
                        foodRestaurantId = rs.getInt("restaurant_id");
                    }
                }

                // 2. Get or create the user's cart
                Cart cart = findCartHeader(conn, userId);
                int cartId;
                Integer cartRestaurantId = null;
                if (cart == null) {
                    cartId = createCart(conn, userId);
                } else {
                    cartId = cart.getCartId();
                    cartRestaurantId = cart.getRestaurantId();
                }

                // 3. Enforce single-restaurant cart
                if (cartRestaurantId != null && cartRestaurantId != foodRestaurantId) {
                    int existingCount = countItemsInCart(conn, cartId);
                    if (existingCount > 0 && !replaceCart) {
                        conn.rollback();
                        return "DIFFERENT_RESTAURANT";
                    }
                    // Clear items if replacing cart or if cart was already empty
                    deleteAllCartItems(conn, cartId);
                }

                // 4. Update cart's restaurant_id
                setCartRestaurant(conn, cartId, foodRestaurantId);

                // 5. Insert or increment quantity
                String upsertSql = "INSERT INTO cart_items (cart_id, food_id, quantity) VALUES (?, ?, ?) "
                                 + "ON DUPLICATE KEY UPDATE quantity = LEAST(quantity + VALUES(quantity), ?)";
                try (PreparedStatement ps = conn.prepareStatement(upsertSql)) {
                    ps.setInt(1, cartId);
                    ps.setInt(2, foodId);
                    ps.setInt(3, quantity);
                    ps.setInt(4, AppConstants.MAX_CART_QTY);
                    ps.executeUpdate();
                }

                conn.commit();
                return "ADDED";
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public boolean updateItemQuantity(int userId, int cartItemId, int quantity) throws SQLException {
        if (quantity <= 0) {
            return removeItem(userId, cartItemId);
        }
        if (quantity > AppConstants.MAX_CART_QTY) {
            quantity = AppConstants.MAX_CART_QTY;
        }

        String sql = "UPDATE cart_items ci "
                   + "JOIN cart c ON ci.cart_id = c.cart_id "
                   + "SET ci.quantity = ? "
                   + "WHERE ci.cart_item_id = ? AND c.user_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, quantity);
            ps.setInt(2, cartItemId);
            ps.setInt(3, userId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean removeItem(int userId, int cartItemId) throws SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                Cart cart = findCartHeader(conn, userId);
                if (cart == null) {
                    conn.rollback();
                    return false;
                }

                String deleteSql = "DELETE FROM cart_items WHERE cart_item_id = ? AND cart_id = ?";
                int deleted;
                try (PreparedStatement ps = conn.prepareStatement(deleteSql)) {
                    ps.setInt(1, cartItemId);
                    ps.setInt(2, cart.getCartId());
                    deleted = ps.executeUpdate();
                }

                if (countItemsInCart(conn, cart.getCartId()) == 0) {
                    setCartRestaurant(conn, cart.getCartId(), null);
                }

                conn.commit();
                return deleted > 0;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public void clearCart(int userId) throws SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                Cart cart = findCartHeader(conn, userId);
                if (cart != null) {
                    deleteAllCartItems(conn, cart.getCartId());
                    setCartRestaurant(conn, cart.getCartId(), null);
                }
                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public int getCartItemCount(int userId) throws SQLException {
        String sql = "SELECT COALESCE(SUM(ci.quantity), 0) "
                   + "FROM cart c LEFT JOIN cart_items ci ON c.cart_id = ci.cart_id "
                   + "WHERE c.user_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    // --- Package/private helpers reusing an existing Connection (supports transactions) ---

    Cart findCartHeader(Connection conn, int userId) throws SQLException {
        String sql = "SELECT c.cart_id, c.user_id, c.restaurant_id, r.name AS restaurant_name, c.created_at, c.updated_at "
                   + "FROM cart c LEFT JOIN restaurants r ON c.restaurant_id = r.restaurant_id "
                   + "WHERE c.user_id = ?";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                Cart cart = new Cart();
                cart.setCartId(rs.getInt("cart_id"));
                cart.setUserId(rs.getInt("user_id"));
                int restId = rs.getInt("restaurant_id");
                cart.setRestaurantId(rs.wasNull() ? null : restId);
                cart.setRestaurantName(rs.getString("restaurant_name"));
                cart.setCreatedAt(rs.getTimestamp("created_at"));
                cart.setUpdatedAt(rs.getTimestamp("updated_at"));
                return cart;
            }
        }
    }

    List<CartItem> findCartItems(Connection conn, int cartId) throws SQLException {
        String sql = "SELECT ci.cart_item_id, ci.cart_id, ci.food_id, ci.quantity, ci.added_at, "
                   + "f.restaurant_id, f.name AS food_name, f.image_url, f.is_veg, f.is_available, f.price "
                   + "FROM cart_items ci "
                   + "JOIN food_items f ON ci.food_id = f.food_id "
                   + "WHERE ci.cart_id = ? "
                   + "ORDER BY ci.added_at ASC";

        List<CartItem> items = new ArrayList<>();
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, cartId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CartItem item = new CartItem();
                    item.setCartItemId(rs.getInt("cart_item_id"));
                    item.setCartId(rs.getInt("cart_id"));
                    item.setFoodId(rs.getInt("food_id"));
                    item.setRestaurantId(rs.getInt("restaurant_id"));
                    item.setFoodName(rs.getString("food_name"));
                    item.setImageUrl(rs.getString("image_url"));
                    item.setVeg(rs.getBoolean("is_veg"));
                    item.setAvailable(rs.getBoolean("is_available"));
                    item.setUnitPrice(rs.getBigDecimal("price"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setAddedAt(rs.getTimestamp("added_at"));
                    items.add(item);
                }
            }
        }
        return items;
    }

    void deleteAllCartItems(Connection conn, int cartId) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement("DELETE FROM cart_items WHERE cart_id = ?")) {
            ps.setInt(1, cartId);
            ps.executeUpdate();
        }
    }

    void setCartRestaurant(Connection conn, int cartId, Integer restaurantId) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement("UPDATE cart SET restaurant_id = ? WHERE cart_id = ?")) {
            if (restaurantId == null) {
                ps.setNull(1, Types.INTEGER);
            } else {
                ps.setInt(1, restaurantId);
            }
            ps.setInt(2, cartId);
            ps.executeUpdate();
        }
    }

    private int createCart(Connection conn, int userId) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO cart (user_id) VALUES (?)", Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
        }
        throw new SQLException("Failed to create cart for user_id=" + userId);
    }

    private int countItemsInCart(Connection conn, int cartId) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM cart_items WHERE cart_id = ?")) {
            ps.setInt(1, cartId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }
}
