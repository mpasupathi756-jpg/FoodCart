package com.foodcart.service.impl;

import com.foodcart.dao.RestaurantDAO;
import com.foodcart.dao.impl.RestaurantDAOImpl;
import com.foodcart.model.Restaurant;
import com.foodcart.service.RestaurantService;
import com.foodcart.exception.FoodCartException;
import java.util.List;
import java.util.Optional;

public class RestaurantServiceImpl implements RestaurantService {

    private final RestaurantDAO restaurantDAO;

    public RestaurantServiceImpl() {
        this.restaurantDAO = new RestaurantDAOImpl();
    }
    
    public RestaurantServiceImpl(RestaurantDAO restaurantDAO) {
        this.restaurantDAO = restaurantDAO;
    }

    @Override
    public List<Restaurant> getAllRestaurants() {
        return restaurantDAO.findAll();
    }

    @Override
    public Optional<Restaurant> getRestaurantByUserId(Integer userId) {
        return restaurantDAO.findByUserId(userId);
    }

    @Override
    public Optional<Restaurant> getRestaurantById(Integer restaurantId) {
        return restaurantDAO.findById(restaurantId);
    }

    @Override
    public void createRestaurant(Restaurant restaurant) {
        validateRestaurant(restaurant);
        restaurantDAO.save(restaurant);
    }

    @Override
    public void updateRestaurant(Restaurant restaurant) {
        validateRestaurant(restaurant);
        restaurantDAO.update(restaurant);
    }

    @Override
    public boolean existsByUserId(Integer userId) {
        return restaurantDAO.existsByUserId(userId);
    }
    
    private void validateRestaurant(Restaurant r) {
        if (r.getRestaurantName() == null || r.getRestaurantName().trim().isEmpty() || r.getRestaurantName().length() > 150 || containsMarkup(r.getRestaurantName())) {
            throw new FoodCartException("Restaurant name is required.");
        }
        if (r.getAddress() == null || r.getAddress().trim().isEmpty() || r.getAddress().length() > 255 || containsMarkup(r.getAddress())) {
            throw new FoodCartException("Restaurant address is required.");
        }
        if (r.getPhone() == null || !r.getPhone().matches("^[0-9]{10}$")) {
            throw new FoodCartException("Phone must contain exactly 10 digits.");
        }
        if (containsMarkup(r.getDescription()) || containsMarkup(r.getImage())) {
            throw new FoodCartException("Text fields cannot contain HTML markup.");
        }
    }

    private boolean containsMarkup(String value) {
        return value != null && (value.contains("<") || value.contains(">"));
    }
}
