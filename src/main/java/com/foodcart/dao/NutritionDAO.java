package com.foodcart.dao;

import com.foodcart.model.Nutrition;
import java.util.Collection;
import java.util.Map;
import java.util.Optional;

public interface NutritionDAO {
    void save(Nutrition nutrition);
    void update(Nutrition nutrition);
    Optional<Nutrition> findByFoodId(Integer foodId);
    Map<Integer, Nutrition> findByFoodIds(Collection<Integer> foodIds);
    void deleteByFoodId(Integer foodId);
}
