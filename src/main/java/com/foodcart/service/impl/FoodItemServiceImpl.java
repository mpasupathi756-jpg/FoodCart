package com.foodcart.service.impl;

import com.foodcart.dao.FoodItemDAO;
import com.foodcart.dao.impl.FoodItemDAOImpl;
import com.foodcart.model.FoodItem;
import com.foodcart.service.FoodItemService;
import com.foodcart.exception.FoodCartException;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

public class FoodItemServiceImpl implements FoodItemService {
    
    private final FoodItemDAO foodItemDAO;

    public FoodItemServiceImpl() {
        this.foodItemDAO = new FoodItemDAOImpl();
    }
    
    public FoodItemServiceImpl(FoodItemDAO foodItemDAO) {
        this.foodItemDAO = foodItemDAO;
    }

    @Override
    public FoodItem addFoodItem(FoodItem foodItem) {
        validateFoodItem(foodItem);
        return foodItemDAO.save(foodItem);
    }
    
    @Override
    public Optional<FoodItem> getFoodById(Integer id) {
        return foodItemDAO.findById(id);
    }
    
    @Override
    public List<FoodItem> getAllFoodItems() {
        return foodItemDAO.findAll();
    }
    
    @Override
    public List<FoodItem> getFoodsByRestaurantId(Integer restaurantId) {
        return foodItemDAO.findByRestaurantId(restaurantId);
    }

    @Override
    public List<FoodItem> getAvailableFoodsByRestaurantId(Integer restaurantId) {
        return foodItemDAO.findAllAvailableByRestaurantId(restaurantId);
    }

    @Override
    public void updateFood(FoodItem foodItem) {
        validateFoodItem(foodItem);
        boolean updated = foodItemDAO.update(foodItem);
        if (!updated) {
            throw new FoodCartException("Failed to update food. It may not belong to you.");
        }
    }
    
    @Override
    public void deleteFood(Integer id, Integer restaurantId) {
        boolean deleted = foodItemDAO.delete(id, restaurantId);
        if (!deleted) {
            throw new FoodCartException("Failed to delete food. It may not belong to you.");
        }
    }
    
    @Override
    public void toggleAvailability(Integer id, Integer restaurantId, boolean available) {
        boolean toggled = foodItemDAO.updateAvailability(id, restaurantId, available);
        if (!toggled) {
            throw new FoodCartException("Failed to change availability. It may not belong to you.");
        }
    }
    
    private void validateFoodItem(FoodItem f) {
        if (f.getName() == null || f.getName().trim().isEmpty() || f.getName().length() > 100 || containsMarkup(f.getName())) {
            throw new FoodCartException("Food name is required.");
        }
        if (containsMarkup(f.getDescription()) || containsMarkup(f.getImage())) {
            throw new FoodCartException("Text fields cannot contain HTML markup.");
        }
        if (f.getPrice() == null || f.getPrice().compareTo(BigDecimal.ZERO) <= 0) {
            throw new FoodCartException("Price must be greater than zero.");
        }
        if (f.getCategoryId() == null || f.getCategoryId() <= 0) {
            throw new FoodCartException("Category must be selected.");
        }
        if (f.getRestaurantId() == null || f.getRestaurantId() <= 0) {
            throw new FoodCartException("Restaurant ownership cannot be verified.");
        }
    }

    private boolean containsMarkup(String value) {
        return value != null && (value.contains("<") || value.contains(">"));
    }
}
