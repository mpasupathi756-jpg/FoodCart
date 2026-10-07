package com.foodcart.dao.impl;

import com.foodcart.dao.CartDAO;
import com.foodcart.model.Cart;
import com.foodcart.util.DBConnection;
import com.foodcart.exception.FoodCartException;

import java.sql.*;
import java.util.Optional;

public class CartDAOImpl implements CartDAO {

    @Override
    public Optional<Cart> findByUserId(Integer userId) {
        String sql = "SELECT * FROM cart WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Cart cart = new Cart();
                    cart.setId(rs.getInt("id"));
                    cart.setUserId(rs.getInt("user_id"));
                    cart.setCreatedAt(rs.getTimestamp("created_at"));
                    cart.setUpdatedAt(rs.getTimestamp("updated_at"));
                    return Optional.of(cart);
                }
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding cart", e);
        }
        return Optional.empty();
    }

    @Override
    public Cart create(Cart cart) {
        String sql = "INSERT INTO cart (user_id) VALUES (?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, cart.getUserId());
            stmt.executeUpdate();
            try (ResultSet rs = stmt.getGeneratedKeys()) {
                if (rs.next()) {
                    cart.setId(rs.getInt(1));
                }
            }
            return cart;
        } catch (SQLException e) {
            throw new FoodCartException("Error creating cart", e);
        }
    }

    @Override
    public void update(Cart cart) {
        String sql = "UPDATE cart SET updated_at = CURRENT_TIMESTAMP WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, cart.getId());
            stmt.executeUpdate();
        } catch (SQLException e) {
            throw new FoodCartException("Error updating cart", e);
        }
    }

    @Override
    public void clearCart(Integer cartId) {
        String sql = "DELETE FROM cart_items WHERE cart_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, cartId);
            stmt.executeUpdate();
        } catch (SQLException e) {
            throw new FoodCartException("Error clearing cart", e);
        }
    }
}
