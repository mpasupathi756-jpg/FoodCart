package com.foodcart.dao.impl;

import com.foodcart.dao.RestaurantDAO;
import com.foodcart.model.Restaurant;
import com.foodcart.util.DBConnection;
import com.foodcart.exception.FoodCartException;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class RestaurantDAOImpl implements RestaurantDAO {

    @Override
    public List<Restaurant> findAll() {
        List<Restaurant> list = new ArrayList<>();
        String sql = "SELECT * FROM restaurants WHERE status = 'ACTIVE' ORDER BY id ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                list.add(mapRowToRestaurant(rs));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding all restaurants", e);
        }
        return list;
    }

    @Override
    public Optional<Restaurant> findByUserId(Integer userId) {
        String sql = "SELECT * FROM restaurants WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(mapRowToRestaurant(rs));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding restaurant by user id", e);
        }
        return Optional.empty();
    }

    @Override
    public Optional<Restaurant> findById(Integer restaurantId) {
        String sql = "SELECT * FROM restaurants WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, restaurantId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(mapRowToRestaurant(rs));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding restaurant by id", e);
        }
        return Optional.empty();
    }

    @Override
    public void save(Restaurant restaurant) {
        String sql = "INSERT INTO restaurants (user_id, restaurant_name, description, address, phone, image, status) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, restaurant.getUserId());
            stmt.setString(2, restaurant.getRestaurantName());
            stmt.setString(3, restaurant.getDescription());
            stmt.setString(4, restaurant.getAddress());
            stmt.setString(5, restaurant.getPhone());
            stmt.setString(6, restaurant.getImage());
            stmt.setString(7, restaurant.getStatus());
            
            stmt.executeUpdate();
            try (ResultSet rs = stmt.getGeneratedKeys()) {
                if (rs.next()) restaurant.setId(rs.getInt(1));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error saving restaurant", e);
        }
    }

    @Override
    public void update(Restaurant restaurant) {
        String sql = "UPDATE restaurants SET restaurant_name=?, description=?, address=?, phone=?, image=?, status=? WHERE id=? AND user_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, restaurant.getRestaurantName());
            stmt.setString(2, restaurant.getDescription());
            stmt.setString(3, restaurant.getAddress());
            stmt.setString(4, restaurant.getPhone());
            stmt.setString(5, restaurant.getImage());
            stmt.setString(6, restaurant.getStatus());
            stmt.setInt(7, restaurant.getId());
            stmt.setInt(8, restaurant.getUserId()); // Security check
            stmt.executeUpdate();
        } catch (SQLException e) {
            throw new FoodCartException("Error updating restaurant", e);
        }
    }

    @Override
    public boolean existsByUserId(Integer userId) {
        String sql = "SELECT 1 FROM restaurants WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error checking restaurant existence", e);
        }
    }

    private Restaurant mapRowToRestaurant(ResultSet rs) throws SQLException {
        Restaurant r = new Restaurant();
        r.setId(rs.getInt("id"));
        r.setUserId(rs.getInt("user_id"));
        r.setRestaurantName(rs.getString("restaurant_name"));
        r.setDescription(rs.getString("description"));
        r.setAddress(rs.getString("address"));
        r.setPhone(rs.getString("phone"));
        r.setImage(rs.getString("image"));
        r.setStatus(rs.getString("status"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        r.setUpdatedAt(rs.getTimestamp("updated_at"));
        return r;
    }
}
