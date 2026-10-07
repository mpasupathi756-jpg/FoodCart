package com.foodcart.dao.impl;

import com.foodcart.dao.OrderItemDAO;
import com.foodcart.model.OrderItem;
import com.foodcart.util.DBConnection;
import com.foodcart.exception.FoodCartException;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OrderItemDAOImpl implements OrderItemDAO {

    @Override
    public void create(Connection conn, OrderItem orderItem) throws SQLException {
        String sql = "INSERT INTO order_items (order_id, food_id, quantity, price, subtotal) VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, orderItem.getOrderId());
            stmt.setInt(2, orderItem.getFoodId());
            stmt.setInt(3, orderItem.getQuantity());
            stmt.setBigDecimal(4, orderItem.getPrice());
            stmt.setBigDecimal(5, orderItem.getSubtotal());
            stmt.executeUpdate();
        }
    }

    @Override
    public List<OrderItem> findByOrderId(Integer orderId) {
        List<OrderItem> items = new ArrayList<>();
        String sql = "SELECT oi.*, f.name as food_name, f.image as food_image FROM order_items oi JOIN food_items f ON oi.food_id = f.id WHERE oi.order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, orderId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    OrderItem item = new OrderItem();
                    item.setId(rs.getInt("id"));
                    item.setOrderId(rs.getInt("order_id"));
                    item.setFoodId(rs.getInt("food_id"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setPrice(rs.getBigDecimal("price"));
                    item.setSubtotal(rs.getBigDecimal("subtotal"));
                    item.setFoodName(rs.getString("food_name"));
                    item.setFoodImage(rs.getString("food_image"));
                    items.add(item);
                }
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding order items", e);
        }
        return items;
    }
}
