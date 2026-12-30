package com.foodiehub.dao;

import com.foodiehub.model.Cart;
import com.foodiehub.model.CartItem;
import com.foodiehub.model.Order;
import com.foodiehub.model.OrderItem;
import com.foodiehub.util.AppConstants;
import com.foodiehub.util.DBConnection;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object managing `orders` and `order_items`.
 * Order placement runs inside a JDBC transaction so partial orders can never happen.
 */
public class OrderDAO {

    private static final String BASE_ORDER_SELECT =
        "SELECT o.order_id, o.user_id, u.full_name AS customer_name, u.email AS customer_email, u.phone AS customer_phone, "
      + "o.restaurant_id, r.name AS restaurant_name, o.subtotal, o.delivery_fee, o.total_amount, "
      + "o.delivery_address, o.payment_method, o.payment_status, o.status, o.special_instructions, "
      + "o.ordered_at, o.updated_at "
      + "FROM orders o "
      + "JOIN users u ON o.user_id = u.user_id "
      + "JOIN restaurants r ON o.restaurant_id = r.restaurant_id ";

    private final CartDAO cartDAO = new CartDAO();

    /**
     * Places an order atomically from the user's database cart using a JDBC transaction.
     * Prices and totals are calculated strictly from live `food_items.price` rows.
     */
    public int placeOrderFromCart(int userId, String deliveryAddress, String paymentMethod,
                                  String specialInstructions, BigDecimal deliveryFee) throws SQLException {

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 1. Load cart and items inside the transaction
                Cart cart = cartDAO.findCartHeader(conn, userId);
                if (cart == null || cart.getRestaurantId() == null) {
                    conn.rollback();
                    return -1;
                }

                List<CartItem> items = cartDAO.findCartItems(conn, cart.getCartId());
                if (items.isEmpty()) {
                    conn.rollback();
                    return -1;
                }

                // 2. Verify restaurant is still active
                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT is_active FROM restaurants WHERE restaurant_id = ?")) {
                    ps.setInt(1, cart.getRestaurantId());
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next() || !rs.getBoolean("is_active")) {
                            conn.rollback();
                            return -2; // Restaurant inactive
                        }
                    }
                }

                // 3. Recompute subtotal strictly from live DB prices and check availability
                BigDecimal subtotal = BigDecimal.ZERO;
                for (CartItem item : items) {
                    if (!item.isAvailable() || item.getRestaurantId() != cart.getRestaurantId()) {
                        conn.rollback();
                        return -3; // One or more items unavailable
                    }
                    subtotal = subtotal.add(item.getLineTotal());
                }

                BigDecimal fee = deliveryFee != null ? deliveryFee : AppConstants.DELIVERY_FEE;
                BigDecimal totalAmount = subtotal.add(fee);
                String paymentStatus = AppConstants.PAY_COD.equals(paymentMethod)
                    ? AppConstants.PAY_STATUS_PENDING
                    : AppConstants.PAY_STATUS_PAID;

                // 4. Insert order header
                String orderSql = "INSERT INTO orders "
                                + "(user_id, restaurant_id, subtotal, delivery_fee, total_amount, "
                                + "delivery_address, payment_method, payment_status, status, special_instructions) "
                                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

                int orderId;
                try (PreparedStatement ps = conn.prepareStatement(orderSql, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, userId);
                    ps.setInt(2, cart.getRestaurantId());
                    ps.setBigDecimal(3, subtotal);
                    ps.setBigDecimal(4, fee);
                    ps.setBigDecimal(5, totalAmount);
                    ps.setString(6, deliveryAddress);
                    ps.setString(7, paymentMethod);
                    ps.setString(8, paymentStatus);
                    ps.setString(9, AppConstants.STATUS_PENDING);
                    ps.setString(10, specialInstructions);
                    ps.executeUpdate();

                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (!keys.next()) {
                            conn.rollback();
                            return -1;
                        }
                        orderId = keys.getInt(1);
                    }
                }

                // 5. Insert order_items snapshots in batch
                String itemSql = "INSERT INTO order_items (order_id, food_id, item_name, unit_price, quantity, line_total) "
                               + "VALUES (?, ?, ?, ?, ?, ?)";
                try (PreparedStatement ps = conn.prepareStatement(itemSql)) {
                    for (CartItem item : items) {
                        ps.setInt(1, orderId);
                        ps.setInt(2, item.getFoodId());
                        ps.setString(3, item.getFoodName());
                        ps.setBigDecimal(4, item.getUnitPrice());
                        ps.setInt(5, item.getQuantity());
                        ps.setBigDecimal(6, item.getLineTotal());
                        ps.addBatch();
                    }
                    ps.executeBatch();
                }

                // 6. Clear the user's cart
                cartDAO.deleteAllCartItems(conn, cart.getCartId());
                cartDAO.setCartRestaurant(conn, cart.getCartId(), null);

                // 7. Commit all changes together
                conn.commit();
                return orderId;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    public List<Order> findOrdersByUser(int userId) throws SQLException {
        String sql = BASE_ORDER_SELECT + "WHERE o.user_id = ? ORDER BY o.ordered_at DESC";
        return queryOrders(sql, userId);
    }

    public List<Order> findOrdersByRestaurant(int restaurantId) throws SQLException {
        String sql = BASE_ORDER_SELECT + "WHERE o.restaurant_id = ? ORDER BY o.ordered_at DESC";
        return queryOrders(sql, restaurantId);
    }

    public List<Order> findAllOrders() throws SQLException {
        String sql = BASE_ORDER_SELECT + "ORDER BY o.ordered_at DESC";
        return queryOrders(sql, null);
    }

    public Order findOrderById(int orderId) throws SQLException {
        String sql = BASE_ORDER_SELECT + "WHERE o.order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                Order order = mapOrderRow(rs);
                order.setItems(findOrderItems(conn, orderId));
                return order;
            }
        }
    }

    /**
     * Updates order status only if the order belongs to the given restaurantId.
     */
    public boolean updateOrderStatus(int orderId, int restaurantId, String newStatus) throws SQLException {
        String sql = "UPDATE orders SET status = ? WHERE order_id = ? AND restaurant_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, newStatus);
            ps.setInt(2, orderId);
            ps.setInt(3, restaurantId);
            return ps.executeUpdate() > 0;
        }
    }

    public int countAllOrders() throws SQLException {
        return countSingleInt("SELECT COUNT(*) FROM orders", null);
    }

    public int countOrdersByRestaurant(int restaurantId) throws SQLException {
        return countSingleInt("SELECT COUNT(*) FROM orders WHERE restaurant_id = ?", restaurantId);
    }

    public int countPendingOrdersByRestaurant(int restaurantId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM orders WHERE restaurant_id = ? AND status NOT IN (?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, restaurantId);
            ps.setString(2, AppConstants.STATUS_DELIVERED);
            ps.setString(3, AppConstants.STATUS_CANCELLED);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public BigDecimal calculateTotalRevenue() throws SQLException {
        String sql = "SELECT COALESCE(SUM(total_amount), 0.00) FROM orders WHERE status <> ?";
        return queryDecimal(sql, null, AppConstants.STATUS_CANCELLED);
    }

    public BigDecimal calculateRestaurantRevenue(int restaurantId) throws SQLException {
        String sql = "SELECT COALESCE(SUM(total_amount), 0.00) FROM orders WHERE restaurant_id = ? AND status <> ?";
        return queryDecimal(sql, restaurantId, AppConstants.STATUS_CANCELLED);
    }

    private List<Order> queryOrders(String sql, Integer param) throws SQLException {
        List<Order> orders = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            if (param != null) {
                ps.setInt(1, param);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order order = mapOrderRow(rs);
                    order.setItems(findOrderItems(conn, order.getOrderId()));
                    orders.add(order);
                }
            }
        }
        return orders;
    }

    private List<OrderItem> findOrderItems(Connection conn, int orderId) throws SQLException {
        String sql = "SELECT order_item_id, order_id, food_id, item_name, unit_price, quantity, line_total "
                   + "FROM order_items WHERE order_id = ? ORDER BY order_item_id ASC";
        List<OrderItem> items = new ArrayList<>();
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderItem item = new OrderItem();
                    item.setOrderItemId(rs.getInt("order_item_id"));
                    item.setOrderId(rs.getInt("order_id"));
                    int fId = rs.getInt("food_id");
                    item.setFoodId(rs.wasNull() ? null : fId);
                    item.setItemName(rs.getString("item_name"));
                    item.setUnitPrice(rs.getBigDecimal("unit_price"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setLineTotal(rs.getBigDecimal("line_total"));
                    items.add(item);
                }
            }
        }
        return items;
    }

    private int countSingleInt(String sql, Integer param) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (param != null) {
                ps.setInt(1, param);
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    private BigDecimal queryDecimal(String sql, Integer restaurantId, String excludedStatus) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            int idx = 1;
            if (restaurantId != null) {
                ps.setInt(idx++, restaurantId);
            }
            ps.setString(idx, excludedStatus);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getBigDecimal(1) : BigDecimal.ZERO;
            }
        }
    }

    private Order mapOrderRow(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setOrderId(rs.getInt("order_id"));
        o.setUserId(rs.getInt("user_id"));
        o.setCustomerName(rs.getString("customer_name"));
        o.setCustomerEmail(rs.getString("customer_email"));
        o.setCustomerPhone(rs.getString("customer_phone"));
        o.setRestaurantId(rs.getInt("restaurant_id"));
        o.setRestaurantName(rs.getString("restaurant_name"));
        o.setSubtotal(rs.getBigDecimal("subtotal"));
        o.setDeliveryFee(rs.getBigDecimal("delivery_fee"));
        o.setTotalAmount(rs.getBigDecimal("total_amount"));
        o.setDeliveryAddress(rs.getString("delivery_address"));
        o.setPaymentMethod(rs.getString("payment_method"));
        o.setPaymentStatus(rs.getString("payment_status"));
        o.setStatus(rs.getString("status"));
        o.setSpecialInstructions(rs.getString("special_instructions"));
        o.setOrderedAt(rs.getTimestamp("ordered_at"));
        o.setUpdatedAt(rs.getTimestamp("updated_at"));
        return o;
    }
}
