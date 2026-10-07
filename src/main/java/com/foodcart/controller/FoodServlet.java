package com.foodcart.controller;

import com.foodcart.model.FoodItem;
import com.foodcart.model.Restaurant;
import com.foodcart.model.Category;
import com.foodcart.service.FoodItemService;
import com.foodcart.service.impl.FoodItemServiceImpl;
import com.foodcart.service.RestaurantService;
import com.foodcart.service.impl.RestaurantServiceImpl;
import com.foodcart.service.CategoryService;
import com.foodcart.service.impl.CategoryServiceImpl;
import com.foodcart.service.NutritionService;
import com.foodcart.service.impl.NutritionServiceImpl;
import com.foodcart.model.Nutrition;
import com.foodcart.exception.FoodCartException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

@WebServlet({"/restaurant/food", "/restaurant/food/add", "/restaurant/food/edit", "/restaurant/food/delete", "/restaurant/food/toggle-availability"})
public class FoodServlet extends HttpServlet {

    private FoodItemService foodItemService;
    private RestaurantService restaurantService;
    private CategoryService categoryService;
    private NutritionService nutritionService;

    @Override
    public void init() {
        foodItemService = new FoodItemServiceImpl();
        restaurantService = new RestaurantServiceImpl();
        categoryService = new CategoryServiceImpl();
        nutritionService = new NutritionServiceImpl();
    }

    private Integer getRestaurantId(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        Integer userId = (Integer) session.getAttribute("userId");
        Optional<Restaurant> res = restaurantService.getRestaurantByUserId(userId);
        return res.map(Restaurant::getId).orElse(null);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String path = request.getServletPath();
        Integer restaurantId = getRestaurantId(request);

        if (restaurantId == null && !path.equals("/restaurant/profile")) {
            response.sendRedirect(request.getContextPath() + "/restaurant/profile?error=Please create a restaurant profile first.");
            return;
        }

        try {
            if ("/restaurant/food".equals(path)) {
                List<FoodItem> foods = foodItemService.getFoodsByRestaurantId(restaurantId);
                request.setAttribute("foods", foods);
                request.getRequestDispatcher("/restaurant/food/list.jsp").forward(request, response);
            } else if ("/restaurant/food/add".equals(path)) {
                List<Category> categories = categoryService.getAllCategories();
                request.setAttribute("categories", categories);
                request.getRequestDispatcher("/restaurant/food/add.jsp").forward(request, response);
            } else if ("/restaurant/food/edit".equals(path)) {
                Integer id = Integer.parseInt(request.getParameter("id"));
                Optional<FoodItem> foodOpt = foodItemService.getFoodById(id);
                if (foodOpt.isPresent() && foodOpt.get().getRestaurantId().equals(restaurantId)) {
                    request.setAttribute("food", foodOpt.get());
                    request.setAttribute("categories", categoryService.getAllCategories());
                    
                    Optional<Nutrition> nutritionOpt = nutritionService.getNutritionByFoodId(id);
                    nutritionOpt.ifPresent(nutrition -> request.setAttribute("nutrition", nutrition));
                    
                    request.getRequestDispatcher("/restaurant/food/edit.jsp").forward(request, response);
                } else {
                    response.sendRedirect(request.getContextPath() + "/restaurant/food?error=Food item not found or access denied.");
                }
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/restaurant/food?error=An error occurred.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String path = request.getServletPath();
        Integer restaurantId = getRestaurantId(request);

        if (restaurantId == null) {
            response.sendRedirect(request.getContextPath() + "/restaurant/profile?error=Please create a restaurant profile first.");
            return;
        }

        try {
            if ("/restaurant/food/add".equals(path)) {
                FoodItem food = new FoodItem();
                food.setRestaurantId(restaurantId);
                food.setName(request.getParameter("name"));
                food.setDescription(request.getParameter("description"));
                food.setPrice(new BigDecimal(request.getParameter("price")));
                food.setCategoryId(Integer.parseInt(request.getParameter("categoryId")));
                food.setImage(request.getParameter("image"));
                food.setAvailable("on".equals(request.getParameter("available")));
                
                FoodItem savedFood = foodItemService.addFoodItem(food);
                
                // Nutrition
                String caloriesStr = request.getParameter("calories");
                if (caloriesStr != null && !caloriesStr.isEmpty()) {
                    Nutrition nutrition = new Nutrition();
                    nutrition.setFoodId(savedFood.getId());
                    nutrition.setCalories(Integer.parseInt(caloriesStr));
                    
                    String p = request.getParameter("protein");
                    if(p != null && !p.isEmpty()) nutrition.setProtein(new BigDecimal(p));
                    
                    String c = request.getParameter("carbohydrates");
                    if(c != null && !c.isEmpty()) nutrition.setCarbohydrates(new BigDecimal(c));
                    
                    String f = request.getParameter("fat");
                    if(f != null && !f.isEmpty()) nutrition.setFat(new BigDecimal(f));
                    
                    String fb = request.getParameter("fiber");
                    if(fb != null && !fb.isEmpty()) nutrition.setFiber(new BigDecimal(fb));
                    
                    nutrition.setServingSize(request.getParameter("servingSize"));
                    nutritionService.saveNutrition(nutrition);
                }
                
                response.sendRedirect(request.getContextPath() + "/restaurant/food?success=Food item added successfully.");
                
            } else if ("/restaurant/food/edit".equals(path)) {
                FoodItem food = new FoodItem();
                food.setId(Integer.parseInt(request.getParameter("id")));
                food.setRestaurantId(restaurantId); // enforce ownership
                food.setName(request.getParameter("name"));
                food.setDescription(request.getParameter("description"));
                food.setPrice(new BigDecimal(request.getParameter("price")));
                food.setCategoryId(Integer.parseInt(request.getParameter("categoryId")));
                food.setImage(request.getParameter("image"));
                food.setAvailable("on".equals(request.getParameter("available")));
                
                foodItemService.updateFood(food);
                
                // Nutrition Update
                String caloriesStr = request.getParameter("calories");
                if (caloriesStr != null && !caloriesStr.isEmpty()) {
                    Nutrition nutrition = new Nutrition();
                    nutrition.setFoodId(food.getId());
                    nutrition.setCalories(Integer.parseInt(caloriesStr));
                    
                    String p = request.getParameter("protein");
                    if(p != null && !p.isEmpty()) nutrition.setProtein(new BigDecimal(p));
                    
                    String c = request.getParameter("carbohydrates");
                    if(c != null && !c.isEmpty()) nutrition.setCarbohydrates(new BigDecimal(c));
                    
                    String f = request.getParameter("fat");
                    if(f != null && !f.isEmpty()) nutrition.setFat(new BigDecimal(f));
                    
                    String fb = request.getParameter("fiber");
                    if(fb != null && !fb.isEmpty()) nutrition.setFiber(new BigDecimal(fb));
                    
                    nutrition.setServingSize(request.getParameter("servingSize"));
                    
                    if (nutritionService.getNutritionByFoodId(food.getId()).isPresent()) {
                        nutritionService.updateNutrition(nutrition);
                    } else {
                        nutritionService.saveNutrition(nutrition);
                    }
                }
                
                response.sendRedirect(request.getContextPath() + "/restaurant/food?success=Food item updated successfully.");
                
            } else if ("/restaurant/food/delete".equals(path)) {
                Integer id = Integer.parseInt(request.getParameter("id"));
                nutritionService.deleteNutritionByFoodId(id);
                foodItemService.deleteFood(id, restaurantId);
                response.sendRedirect(request.getContextPath() + "/restaurant/food?success=Food item deleted successfully.");
                
            } else if ("/restaurant/food/toggle-availability".equals(path)) {
                Integer id = Integer.parseInt(request.getParameter("id"));
                boolean available = Boolean.parseBoolean(request.getParameter("available"));
                foodItemService.toggleAvailability(id, restaurantId, available);
                response.sendRedirect(request.getContextPath() + "/restaurant/food?success=Availability updated.");
            }
        } catch (FoodCartException e) {
            response.sendRedirect(request.getContextPath() + "/restaurant/food?error=" + e.getMessage());
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/restaurant/food?error=An unexpected error occurred.");
        }
    }
}
