package com.foodcart.service;

import com.foodcart.model.Restaurant;
import java.util.List;
import java.util.Optional;

public interface RestaurantService {
    List<Restaurant> getAllRestaurants();
    Optional<Restaurant> getRestaurantByUserId(Integer userId);
    Optional<Restaurant> getRestaurantById(Integer restaurantId);
    void createRestaurant(Restaurant restaurant);
    void updateRestaurant(Restaurant restaurant);
    boolean existsByUserId(Integer userId);
}
