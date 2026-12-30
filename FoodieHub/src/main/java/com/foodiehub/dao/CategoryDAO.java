package com.foodiehub.dao;

import com.foodiehub.model.FoodCategory;
import com.foodiehub.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for the `food_categories` table.
 */
public class CategoryDAO {

    public List<FoodCategory> findAllCategories() throws SQLException {
        String sql = "SELECT category_id, name, description, display_order "
                   + "FROM food_categories ORDER BY display_order ASC, name ASC";
        List<FoodCategory> list = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public FoodCategory findById(int categoryId) throws SQLException {
        String sql = "SELECT category_id, name, description, display_order "
                   + "FROM food_categories WHERE category_id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, categoryId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    private FoodCategory mapRow(ResultSet rs) throws SQLException {
        FoodCategory category = new FoodCategory();
        category.setCategoryId(rs.getInt("category_id"));
        category.setName(rs.getString("name"));
        category.setDescription(rs.getString("description"));
        category.setDisplayOrder(rs.getInt("display_order"));
        return category;
    }
}
