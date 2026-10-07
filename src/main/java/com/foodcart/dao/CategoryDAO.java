package com.foodcart.dao;
import com.foodcart.model.Category;
import java.util.List;
import java.util.Optional;

public interface CategoryDAO {
    List<Category> findAll();
    Optional<Category> findById(Integer id);
}
