package com.foodcart.dao;

import com.foodcart.model.FoodItem;
import java.util.List;
import java.util.Optional;

public interface FoodItemDAO {
    FoodItem save(FoodItem foodItem);
    Optional<FoodItem> findById(Integer id);
    List<FoodItem> findByRestaurantId(Integer restaurantId);
    List<FoodItem> findByCategoryId(Integer categoryId);
    List<FoodItem> findAll();
    List<FoodItem> findAllAvailableByRestaurantId(Integer restaurantId);
    boolean update(FoodItem foodItem);
    boolean delete(Integer id, Integer restaurantId);
    boolean updateAvailability(Integer id, Integer restaurantId, boolean available);
}
