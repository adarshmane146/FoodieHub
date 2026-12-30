package com.foodiehub.dao;

import com.foodiehub.model.Restaurant;
import com.foodiehub.util.AppConstants;
import com.foodiehub.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for the `restaurants` table.
 */
public class RestaurantDAO {

    private static final String BASE_SELECT =
        "SELECT r.restaurant_id, r.owner_id, u.full_name AS owner_name, r.name, r.description, "
      + "r.cuisine_type, r.address, r.phone, r.image_url, r.rating, r.opening_hours, r.is_active, "
      + "r.created_at, r.updated_at "
      + "FROM restaurants r "
      + "JOIN users u ON r.owner_id = u.user_id ";

    public List<Restaurant> findActiveRestaurants() throws SQLException {
        String sql = BASE_SELECT + "WHERE r.is_active = TRUE ORDER BY r.rating DESC, r.name ASC";
        List<Restaurant> list = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Restaurant> searchActiveRestaurants(String keyword) throws SQLException {
        String sql = BASE_SELECT
                   + "WHERE r.is_active = TRUE AND (r.name LIKE ? OR r.cuisine_type LIKE ? OR r.description LIKE ?) "
                   + "ORDER BY r.rating DESC, r.name ASC";
        String like = "%" + keyword.trim() + "%";
        List<Restaurant> list = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, like);
            ps.setString(2, like);
            ps.setString(3, like);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<Restaurant> findAllRestaurants() throws SQLException {
        String sql = BASE_SELECT + "ORDER BY r.created_at DESC";
        List<Restaurant> list = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public Restaurant findById(int restaurantId) throws SQLException {
        String sql = BASE_SELECT + "WHERE r.restaurant_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, restaurantId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public Restaurant findByOwnerId(int ownerId) throws SQLException {
        String sql = BASE_SELECT + "WHERE r.owner_id = ? LIMIT 1";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, ownerId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public int addRestaurant(Restaurant r) throws SQLException {
        String sql = "INSERT INTO restaurants (owner_id, name, description, cuisine_type, address, phone, image_url, rating, opening_hours, is_active) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, r.getOwnerId());
            ps.setString(2, r.getName());
            ps.setString(3, r.getDescription());
            ps.setString(4, r.getCuisineType());
            ps.setString(5, r.getAddress());
            ps.setString(6, r.getPhone());
            ps.setString(7, r.getImageUrl());
            ps.setBigDecimal(8, r.getRating() != null ? r.getRating() : AppConstants.DEFAULT_RATING);
            ps.setString(9, r.getOpeningHours() != null ? r.getOpeningHours() : AppConstants.DEFAULT_OPENING_HOURS);
            ps.setBoolean(10, r.isActive());

            if (ps.executeUpdate() == 0) {
                return -1;
            }
            try (ResultSet keys = ps.getGeneratedKeys()) {
                return keys.next() ? keys.getInt(1) : -1;
            }
        }
    }

    public boolean updateRestaurant(Restaurant r) throws SQLException {
        String sql = "UPDATE restaurants SET owner_id = ?, name = ?, description = ?, cuisine_type = ?, "
                   + "address = ?, phone = ?, image_url = ?, rating = ?, opening_hours = ?, is_active = ? "
                   + "WHERE restaurant_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, r.getOwnerId());
            ps.setString(2, r.getName());
            ps.setString(3, r.getDescription());
            ps.setString(4, r.getCuisineType());
            ps.setString(5, r.getAddress());
            ps.setString(6, r.getPhone());
            ps.setString(7, r.getImageUrl());
            ps.setBigDecimal(8, r.getRating() != null ? r.getRating() : AppConstants.DEFAULT_RATING);
            ps.setString(9, r.getOpeningHours());
            ps.setBoolean(10, r.isActive());
            ps.setInt(11, r.getRestaurantId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean updateActiveStatus(int restaurantId, boolean active) throws SQLException {
        String sql = "UPDATE restaurants SET is_active = ? WHERE restaurant_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setBoolean(1, active);
            ps.setInt(2, restaurantId);
            return ps.executeUpdate() > 0;
        }
    }

    public int countAllRestaurants() throws SQLException {
        return countQuery("SELECT COUNT(*) FROM restaurants");
    }

    public int countActiveRestaurants() throws SQLException {
        return countQuery("SELECT COUNT(*) FROM restaurants WHERE is_active = TRUE");
    }

    private int countQuery(String sql) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    private Restaurant mapRow(ResultSet rs) throws SQLException {
        Restaurant r = new Restaurant();
        r.setRestaurantId(rs.getInt("restaurant_id"));
        r.setOwnerId(rs.getInt("owner_id"));
        r.setOwnerName(rs.getString("owner_name"));
        r.setName(rs.getString("name"));
        r.setDescription(rs.getString("description"));
        r.setCuisineType(rs.getString("cuisine_type"));
        r.setAddress(rs.getString("address"));
        r.setPhone(rs.getString("phone"));
        r.setImageUrl(rs.getString("image_url"));
        r.setRating(rs.getBigDecimal("rating"));
        r.setOpeningHours(rs.getString("opening_hours"));
        r.setActive(rs.getBoolean("is_active"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        r.setUpdatedAt(rs.getTimestamp("updated_at"));
        return r;
    }
}
