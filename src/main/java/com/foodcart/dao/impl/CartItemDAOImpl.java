package com.foodcart.dao.impl;

import com.foodcart.dao.CartItemDAO;
import com.foodcart.model.CartItem;
import com.foodcart.util.DBConnection;
import com.foodcart.exception.FoodCartException;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class CartItemDAOImpl implements CartItemDAO {

    @Override
    public Optional<CartItem> findByCartIdAndFoodId(Integer cartId, Integer foodId) {
        String sql = "SELECT * FROM cart_items WHERE cart_id = ? AND food_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, cartId);
            stmt.setInt(2, foodId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(mapRowToCartItem(rs));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding cart item", e);
        }
        return Optional.empty();
    }

    @Override
    public List<CartItem> findByCartId(Integer cartId) {
        List<CartItem> items = new ArrayList<>();
        // Join with food_items and restaurants to get transient UI data easily safely
        String sql = "SELECT ci.*, f.name as food_name, f.image as food_image, f.price as food_price, f.restaurant_id, r.restaurant_name " +
                     "FROM cart_items ci " +
                     "JOIN food_items f ON ci.food_id = f.id " +
                     "JOIN restaurants r ON f.restaurant_id = r.id " +
                     "WHERE ci.cart_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, cartId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    CartItem item = mapRowToCartItem(rs);
                    item.setFoodName(rs.getString("food_name"));
                    item.setFoodImage(rs.getString("food_image"));
                    // Always show and charge the current menu price, not a stale cart snapshot.
                    item.setPrice(rs.getBigDecimal("food_price"));
                    item.setRestaurantId(rs.getInt("restaurant_id"));
                    item.setRestaurantName(rs.getString("restaurant_name"));
                    items.add(item);
                }
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding cart items", e);
        }
        return items;
    }

    @Override
    public void save(CartItem cartItem) {
        String sql = "INSERT INTO cart_items (cart_id, food_id, quantity, price) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, cartItem.getCartId());
            stmt.setInt(2, cartItem.getFoodId());
            stmt.setInt(3, cartItem.getQuantity());
            stmt.setBigDecimal(4, cartItem.getPrice());
            stmt.executeUpdate();
            try (ResultSet rs = stmt.getGeneratedKeys()) {
                if (rs.next()) cartItem.setId(rs.getInt(1));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error saving cart item", e);
        }
    }

    @Override
    public void updateQuantity(Integer cartItemId, int quantity) {
        String sql = "UPDATE cart_items SET quantity = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, quantity);
            stmt.setInt(2, cartItemId);
            stmt.executeUpdate();
        } catch (SQLException e) {
            throw new FoodCartException("Error updating quantity", e);
        }
    }

    @Override
    public void delete(Integer cartItemId) {
        String sql = "DELETE FROM cart_items WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, cartItemId);
            stmt.executeUpdate();
        } catch (SQLException e) {
            throw new FoodCartException("Error deleting cart item", e);
        }
    }

    @Override
    public void deleteByCartId(Integer cartId) {
        String sql = "DELETE FROM cart_items WHERE cart_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, cartId);
            stmt.executeUpdate();
        } catch (SQLException e) {
            throw new FoodCartException("Error deleting cart items by cart id", e);
        }
    }

    @Override
    public Optional<CartItem> findById(Integer cartItemId) {
        String sql = "SELECT * FROM cart_items WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, cartItemId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(mapRowToCartItem(rs));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding cart item by id", e);
        }
        return Optional.empty();
    }

    private CartItem mapRowToCartItem(ResultSet rs) throws SQLException {
        CartItem item = new CartItem();
        item.setId(rs.getInt("id"));
        item.setCartId(rs.getInt("cart_id"));
        item.setFoodId(rs.getInt("food_id"));
        item.setQuantity(rs.getInt("quantity"));
        item.setPrice(rs.getBigDecimal("price"));
        return item;
    }
}
