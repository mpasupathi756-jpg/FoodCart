package com.foodcart.model;

import java.math.BigDecimal;

public class Nutrition {
    private Integer id;
    private Integer foodId;
    private Integer calories;
    private BigDecimal protein;
    private BigDecimal carbohydrates;
    private BigDecimal fat;
    private BigDecimal fiber;
    private String servingSize;

    public Nutrition() {}

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }
    public Integer getFoodId() { return foodId; }
    public void setFoodId(Integer foodId) { this.foodId = foodId; }
    public Integer getCalories() { return calories; }
    public void setCalories(Integer calories) { this.calories = calories; }
    public BigDecimal getProtein() { return protein; }
    public void setProtein(BigDecimal protein) { this.protein = protein; }
    public BigDecimal getCarbohydrates() { return carbohydrates; }
    public void setCarbohydrates(BigDecimal carbohydrates) { this.carbohydrates = carbohydrates; }
    public BigDecimal getFat() { return fat; }
    public void setFat(BigDecimal fat) { this.fat = fat; }
    public BigDecimal getFiber() { return fiber; }
    public void setFiber(BigDecimal fiber) { this.fiber = fiber; }
    public String getServingSize() { return servingSize; }
    public void setServingSize(String servingSize) { this.servingSize = servingSize; }

    @Override
    public String toString() {
        return "Nutrition{id=" + id + ", foodId=" + foodId + ", calories=" + calories + "}";
    }
}
