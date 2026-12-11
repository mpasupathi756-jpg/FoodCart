package com.foodcart.dao.impl;

import com.foodcart.dao.OrderDAO;
import com.foodcart.model.Order;
import com.foodcart.util.DBConnection;
import com.foodcart.exception.FoodCartException;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class OrderDAOImpl implements OrderDAO {

    @Override
    public Order create(Connection conn, Order order) throws SQLException {
        String sql = "INSERT INTO orders (user_id, restaurant_id, total_amount, delivery_address, phone, status) VALUES (?, ?, ?, ?, ?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, order.getUserId());
            stmt.setInt(2, order.getRestaurantId());
            stmt.setBigDecimal(3, order.getTotalAmount());
            stmt.setString(4, order.getDeliveryAddress());
            stmt.setString(5, order.getPhone());
            stmt.setString(6, order.getStatus());
            stmt.executeUpdate();
            
            try (ResultSet rs = stmt.getGeneratedKeys()) {
                if (rs.next()) {
                    order.setId(rs.getInt(1));
                }
            }
            return order;
        }
    }

    @Override
    public Optional<Order> findById(Integer orderId) {
        String sql = "SELECT o.*, r.restaurant_name FROM orders o JOIN restaurants r ON o.restaurant_id = r.id WHERE o.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, orderId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(mapRowToOrder(rs));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding order by id", e);
        }
        return Optional.empty();
    }

    @Override
    public List<Order> findByUserId(Integer userId) {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT o.*, r.restaurant_name FROM orders o JOIN restaurants r ON o.restaurant_id = r.id WHERE o.user_id = ? ORDER BY o.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) orders.add(mapRowToOrder(rs));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding orders by user id", e);
        }
        return orders;
    }

    @Override
    public List<Order> findByRestaurantId(Integer restaurantId) {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT o.*, r.restaurant_name FROM orders o JOIN restaurants r ON o.restaurant_id = r.id WHERE o.restaurant_id = ? ORDER BY o.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, restaurantId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) orders.add(mapRowToOrder(rs));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding orders by restaurant id", e);
        }
        return orders;
    }

    @Override
    public boolean updateStatusByRestaurant(Integer orderId, Integer restaurantId, String status) {
        return updateStatus("UPDATE orders SET status = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ? AND restaurant_id = ?",
                orderId, restaurantId, status);
    }

    @Override
    public boolean updateStatusByCustomer(Integer orderId, Integer userId, String status) {
        return updateStatus("UPDATE orders SET status = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ? AND user_id = ? AND status IN ('PLACED', 'CONFIRMED')",
                orderId, userId, status);
    }

    private boolean updateStatus(String sql, Integer orderId, Integer ownerId, String status) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, status);
            stmt.setInt(2, orderId);
            stmt.setInt(3, ownerId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new FoodCartException("Error updating order status", e);
        }
    }

    private Order mapRowToOrder(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setId(rs.getInt("id"));
        o.setUserId(rs.getInt("user_id"));
        o.setRestaurantId(rs.getInt("restaurant_id"));
        o.setTotalAmount(rs.getBigDecimal("total_amount"));
        o.setDeliveryAddress(rs.getString("delivery_address"));
        o.setPhone(rs.getString("phone"));
        o.setStatus(rs.getString("status"));
        o.setCreatedAt(rs.getTimestamp("created_at"));
        o.setUpdatedAt(rs.getTimestamp("updated_at"));
        
        try { o.setRestaurantName(rs.getString("restaurant_name")); } catch(SQLException ignored){}
        
        return o;
    }
}
