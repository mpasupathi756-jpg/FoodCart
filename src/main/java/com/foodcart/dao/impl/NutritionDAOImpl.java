package com.foodcart.dao.impl;

import com.foodcart.dao.NutritionDAO;
import com.foodcart.model.Nutrition;
import com.foodcart.util.DBConnection;
import com.foodcart.exception.FoodCartException;

import java.sql.*;
import java.util.Optional;

public class NutritionDAOImpl implements NutritionDAO {

    @Override
    public void save(Nutrition nutrition) {
        String sql = "INSERT INTO nutrition (food_id, calories, protein, carbohydrates, fat, fiber, serving_size) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            setNutritionParams(stmt, nutrition);
            stmt.executeUpdate();
            try (ResultSet rs = stmt.getGeneratedKeys()) {
                if (rs.next()) nutrition.setId(rs.getInt(1));
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error saving nutrition", e);
        }
    }

    @Override
    public void update(Nutrition nutrition) {
        String sql = "UPDATE nutrition SET calories=?, protein=?, carbohydrates=?, fat=?, fiber=?, serving_size=? WHERE food_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, nutrition.getCalories());
            stmt.setBigDecimal(2, nutrition.getProtein());
            stmt.setBigDecimal(3, nutrition.getCarbohydrates());
            stmt.setBigDecimal(4, nutrition.getFat());
            stmt.setBigDecimal(5, nutrition.getFiber());
            stmt.setString(6, nutrition.getServingSize());
            stmt.setInt(7, nutrition.getFoodId());
            stmt.executeUpdate();
        } catch (SQLException e) {
            throw new FoodCartException("Error updating nutrition", e);
        }
    }

    @Override
    public Optional<Nutrition> findByFoodId(Integer foodId) {
        String sql = "SELECT * FROM nutrition WHERE food_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, foodId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Nutrition n = new Nutrition();
                    n.setId(rs.getInt("id"));
                    n.setFoodId(rs.getInt("food_id"));
                    n.setCalories(rs.getInt("calories"));
                    n.setProtein(rs.getBigDecimal("protein"));
                    n.setCarbohydrates(rs.getBigDecimal("carbohydrates"));
                    n.setFat(rs.getBigDecimal("fat"));
                    n.setFiber(rs.getBigDecimal("fiber"));
                    n.setServingSize(rs.getString("serving_size"));
                    return Optional.of(n);
                }
            }
        } catch (SQLException e) {
            throw new FoodCartException("Error finding nutrition", e);
        }
        return Optional.empty();
    }

    @Override
    public void deleteByFoodId(Integer foodId) {
        String sql = "DELETE FROM nutrition WHERE food_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, foodId);
            stmt.executeUpdate();
        } catch (SQLException e) {
            throw new FoodCartException("Error deleting nutrition", e);
        }
    }

    private void setNutritionParams(PreparedStatement stmt, Nutrition nutrition) throws SQLException {
        stmt.setInt(1, nutrition.getFoodId());
        stmt.setInt(2, nutrition.getCalories());
        stmt.setBigDecimal(3, nutrition.getProtein());
        stmt.setBigDecimal(4, nutrition.getCarbohydrates());
        stmt.setBigDecimal(5, nutrition.getFat());
        stmt.setBigDecimal(6, nutrition.getFiber());
        stmt.setString(7, nutrition.getServingSize());
    }
}
