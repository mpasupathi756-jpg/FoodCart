package com.foodcart.dao;

import com.foodcart.model.Nutrition;
import java.util.Optional;

public interface NutritionDAO {
    void save(Nutrition nutrition);
    void update(Nutrition nutrition);
    Optional<Nutrition> findByFoodId(Integer foodId);
    void deleteByFoodId(Integer foodId);
}
