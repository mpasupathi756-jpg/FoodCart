package com.foodcart.service.impl;

import com.foodcart.dao.NutritionDAO;
import com.foodcart.dao.impl.NutritionDAOImpl;
import com.foodcart.model.Nutrition;
import com.foodcart.service.NutritionService;
import java.util.Optional;

public class NutritionServiceImpl implements NutritionService {

    private final NutritionDAO nutritionDAO;
    
    public NutritionServiceImpl() {
        this.nutritionDAO = new NutritionDAOImpl();
    }

    @Override
    public void saveNutrition(Nutrition nutrition) {
        nutritionDAO.save(nutrition);
    }

    @Override
    public void updateNutrition(Nutrition nutrition) {
        nutritionDAO.update(nutrition);
    }

    @Override
    public Optional<Nutrition> getNutritionByFoodId(Integer foodId) {
        return nutritionDAO.findByFoodId(foodId);
    }

    @Override
    public void deleteNutritionByFoodId(Integer foodId) {
        nutritionDAO.deleteByFoodId(foodId);
    }
}
