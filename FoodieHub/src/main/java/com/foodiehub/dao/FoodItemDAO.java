package com.foodiehub.dao;

import com.foodiehub.model.FoodItem;
import com.foodiehub.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for the `food_items` table.
 * Update, availability, and delete queries always verify restaurant_id
 * to prevent one restaurant admin from modifying another restaurant's menu.
 */
public class FoodItemDAO {

    private static final String BASE_SELECT =
        "SELECT f.food_id, f.restaurant_id, r.name AS restaurant_name, f.category_id, c.name AS category_name, "
      + "f.name, f.description, f.price, f.image_url, f.is_veg, f.is_available, f.created_at, f.updated_at "
      + "FROM food_items f "
      + "JOIN restaurants r ON f.restaurant_id = r.restaurant_id "
      + "JOIN food_categories c ON f.category_id = c.category_id ";

    public List<FoodItem> findByRestaurant(int restaurantId, boolean onlyAvailable) throws SQLException {
        return searchAndFilter(restaurantId, null, null, onlyAvailable);
    }

    public List<FoodItem> searchAndFilter(Integer restaurantId, Integer categoryId, String keyword, boolean onlyAvailable)
            throws SQLException {

        StringBuilder sql = new StringBuilder(BASE_SELECT).append("WHERE 1=1 ");
        List<Object> params = new ArrayList<>();

        if (onlyAvailable) {
            sql.append("AND r.is_active = TRUE AND f.is_available = TRUE ");
        }
        if (restaurantId != null && restaurantId > 0) {
            sql.append("AND f.restaurant_id = ? ");
            params.add(restaurantId);
        }
        if (categoryId != null && categoryId > 0) {
            sql.append("AND f.category_id = ? ");
            params.add(categoryId);
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (f.name LIKE ? OR f.description LIKE ? OR c.name LIKE ?) ");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
        }

        sql.append("ORDER BY c.display_order ASC, f.name ASC");

        List<FoodItem> items = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    items.add(mapRow(rs));
                }
            }
        }
        return items;
    }

    public FoodItem findById(int foodId) throws SQLException {
        String sql = BASE_SELECT + "WHERE f.food_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, foodId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public int addFoodItem(FoodItem item) throws SQLException {
        String sql = "INSERT INTO food_items (restaurant_id, category_id, name, description, price, image_url, is_veg, is_available) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, item.getRestaurantId());
            ps.setInt(2, item.getCategoryId());
            ps.setString(3, item.getName());
            ps.setString(4, item.getDescription());
            ps.setBigDecimal(5, item.getPrice());
            ps.setString(6, item.getImageUrl());
            ps.setBoolean(7, item.isVeg());
            ps.setBoolean(8, item.isAvailable());

            if (ps.executeUpdate() == 0) {
                return -1;
            }
            try (ResultSet keys = ps.getGeneratedKeys()) {
                return keys.next() ? keys.getInt(1) : -1;
            }
        }
    }

    public boolean updateFoodItem(FoodItem item, int ownerRestaurantId) throws SQLException {
        String sql = "UPDATE food_items SET category_id = ?, name = ?, description = ?, price = ?, "
                   + "image_url = ?, is_veg = ?, is_available = ? "
                   + "WHERE food_id = ? AND restaurant_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, item.getCategoryId());
            ps.setString(2, item.getName());
            ps.setString(3, item.getDescription());
            ps.setBigDecimal(4, item.getPrice());
            ps.setString(5, item.getImageUrl());
            ps.setBoolean(6, item.isVeg());
            ps.setBoolean(7, item.isAvailable());
            ps.setInt(8, item.getFoodId());
            ps.setInt(9, ownerRestaurantId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean updateAvailability(int foodId, int ownerRestaurantId, boolean available) throws SQLException {
        String sql = "UPDATE food_items SET is_available = ? WHERE food_id = ? AND restaurant_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setBoolean(1, available);
            ps.setInt(2, foodId);
            ps.setInt(3, ownerRestaurantId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteFoodItem(int foodId, int ownerRestaurantId) throws SQLException {
        String sql = "DELETE FROM food_items WHERE food_id = ? AND restaurant_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, foodId);
            ps.setInt(2, ownerRestaurantId);
            return ps.executeUpdate() > 0;
        }
    }

    public int countByRestaurant(int restaurantId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM food_items WHERE restaurant_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, restaurantId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    private FoodItem mapRow(ResultSet rs) throws SQLException {
        FoodItem item = new FoodItem();
        item.setFoodId(rs.getInt("food_id"));
        item.setRestaurantId(rs.getInt("restaurant_id"));
        item.setRestaurantName(rs.getString("restaurant_name"));
        item.setCategoryId(rs.getInt("category_id"));
        item.setCategoryName(rs.getString("category_name"));
        item.setName(rs.getString("name"));
        item.setDescription(rs.getString("description"));
        item.setPrice(rs.getBigDecimal("price"));
        item.setImageUrl(rs.getString("image_url"));
        item.setVeg(rs.getBoolean("is_veg"));
        item.setAvailable(rs.getBoolean("is_available"));
        item.setCreatedAt(rs.getTimestamp("created_at"));
        item.setUpdatedAt(rs.getTimestamp("updated_at"));
        return item;
    }
}
