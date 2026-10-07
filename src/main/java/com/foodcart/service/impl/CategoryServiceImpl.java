package com.foodcart.service.impl;

import com.foodcart.dao.CategoryDAO;
import com.foodcart.dao.impl.CategoryDAOImpl;
import com.foodcart.model.Category;
import com.foodcart.service.CategoryService;
import java.util.List;
import java.util.Optional;

public class CategoryServiceImpl implements CategoryService {
    
    private final CategoryDAO categoryDAO;
    
    public CategoryServiceImpl() {
        this.categoryDAO = new CategoryDAOImpl();
    }

    @Override
    public List<Category> getAllCategories() {
        return categoryDAO.findAll();
    }
    
    @Override
    public Optional<Category> getCategoryById(Integer id) {
        return categoryDAO.findById(id);
    }
}
