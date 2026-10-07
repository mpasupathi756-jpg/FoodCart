package com.foodcart.dao.impl;

import com.foodcart.dao.FoodItemDAO;
import com.foodcart.model.FoodItem;
import com.foodcart.util.DBConnection;
import com.foodcart.exception.FoodCartException;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class FoodItemDAOImpl implements FoodItemDAO {

    @Override
    public FoodItem save(FoodItem foodItem) {
        String sql = "INSERT INTO food_items (restaurant_id, category_id, name, description, price, image, available) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, foodItem.getRestaurantId());
            stmt.setInt(2, foodItem.getCategoryId());
            stmt.setString(3, foodItem.getName());
            stmt.setString(4, foodItem.getDescription());
            stmt.setBigDecimal(5, foodItem.getPrice());
            stmt.setString(6, foodItem.getImage());
            stmt.setBoolean(7, foodItem.getAvailable() != null ? foodItem.getAvailable() : true);
            
            stmt.executeUpdate();
            try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    foodItem.setId(generatedKeys.getInt(1));
                }
            }
            return foodItem;
        } catch (SQLException e) {
            throw new FoodCartException("Error saving food item", e);
        }
    }

    @Override
    public Optional<FoodItem> findById(Integer id) {
        String sql = "SELECT * FROM food_items WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(mapRowToFoodItem(rs));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding food item", e);
        }
        return Optional.empty();
    }

    @Override
    public List<FoodItem> findByRestaurantId(Integer restaurantId) {
        List<FoodItem> items = new ArrayList<>();
        String sql = "SELECT * FROM food_items WHERE restaurant_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, restaurantId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) items.add(mapRowToFoodItem(rs));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding food items by restaurant", e);
        }
        return items;
    }

    @Override
    public List<FoodItem> findByCategoryId(Integer categoryId) {
        List<FoodItem> items = new ArrayList<>();
        String sql = "SELECT * FROM food_items WHERE category_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, categoryId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) items.add(mapRowToFoodItem(rs));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding food items by category", e);
        }
        return items;
    }
    
    @Override
    public List<FoodItem> findAll() {
        List<FoodItem> items = new ArrayList<>();
        String sql = "SELECT * FROM food_items";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) items.add(mapRowToFoodItem(rs));
        } catch (SQLException e) {
            throw new FoodCartException("Error fetching all food items", e);
        }
        return items;
    }

    @Override
    public List<FoodItem> findAllAvailableByRestaurantId(Integer restaurantId) {
        List<FoodItem> items = new ArrayList<>();
        String sql = "SELECT * FROM food_items WHERE restaurant_id = ? AND available = true";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, restaurantId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) items.add(mapRowToFoodItem(rs));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error fetching available food items", e);
        }
        return items;
    }

    @Override
    public boolean update(FoodItem foodItem) {
        String sql = "UPDATE food_items SET category_id=?, name=?, description=?, price=?, image=?, available=? WHERE id=? AND restaurant_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, foodItem.getCategoryId());
            stmt.setString(2, foodItem.getName());
            stmt.setString(3, foodItem.getDescription());
            stmt.setBigDecimal(4, foodItem.getPrice());
            stmt.setString(5, foodItem.getImage());
            stmt.setBoolean(6, foodItem.getAvailable());
            stmt.setInt(7, foodItem.getId());
            stmt.setInt(8, foodItem.getRestaurantId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new FoodCartException("Error updating food item", e);
        }
    }

    @Override
    public boolean delete(Integer id, Integer restaurantId) {
        String sql = "DELETE FROM food_items WHERE id = ? AND restaurant_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            stmt.setInt(2, restaurantId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new FoodCartException("Error deleting food item", e);
        }
    }
    
    @Override
    public boolean updateAvailability(Integer id, Integer restaurantId, boolean available) {
        String sql = "UPDATE food_items SET available = ? WHERE id = ? AND restaurant_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setBoolean(1, available);
            stmt.setInt(2, id);
            stmt.setInt(3, restaurantId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new FoodCartException("Error updating food availability", e);
        }
    }

    private FoodItem mapRowToFoodItem(ResultSet rs) throws SQLException {
        FoodItem item = new FoodItem();
        item.setId(rs.getInt("id"));
        item.setRestaurantId(rs.getInt("restaurant_id"));
        item.setCategoryId(rs.getInt("category_id"));
        item.setName(rs.getString("name"));
        item.setDescription(rs.getString("description"));
        item.setPrice(rs.getBigDecimal("price"));
        item.setImage(rs.getString("image"));
        item.setAvailable(rs.getBoolean("available"));
        item.setCreatedAt(rs.getTimestamp("created_at"));
        item.setUpdatedAt(rs.getTimestamp("updated_at"));
        return item;
    }
}
