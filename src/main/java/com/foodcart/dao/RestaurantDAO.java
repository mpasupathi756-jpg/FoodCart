package com.foodcart.dao;

import com.foodcart.model.Restaurant;
import java.util.List;
import java.util.Optional;

public interface RestaurantDAO {
    List<Restaurant> findAll();
    Optional<Restaurant> findByUserId(Integer userId);
    Optional<Restaurant> findById(Integer restaurantId);
    void save(Restaurant restaurant);
    void update(Restaurant restaurant);
    boolean existsByUserId(Integer userId);
}
