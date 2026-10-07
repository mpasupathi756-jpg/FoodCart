package com.foodcart.service;

import com.foodcart.model.FoodItem;
import java.util.List;
import java.util.Optional;

public interface FoodItemService {
    FoodItem addFoodItem(FoodItem foodItem);
    Optional<FoodItem> getFoodById(Integer id);
    List<FoodItem> getAllFoodItems();
    List<FoodItem> getFoodsByRestaurantId(Integer restaurantId);
    List<FoodItem> getAvailableFoodsByRestaurantId(Integer restaurantId);
    void updateFood(FoodItem foodItem);
    void deleteFood(Integer id, Integer restaurantId);
    void toggleAvailability(Integer id, Integer restaurantId, boolean available);
}
