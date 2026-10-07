package com.foodcart.service;

import com.foodcart.model.Nutrition;
import java.util.Optional;

public interface NutritionService {
    void saveNutrition(Nutrition nutrition);
    void updateNutrition(Nutrition nutrition);
    Optional<Nutrition> getNutritionByFoodId(Integer foodId);
    void deleteNutritionByFoodId(Integer foodId);
}
