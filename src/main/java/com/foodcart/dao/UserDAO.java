package com.foodcart.dao;

import com.foodcart.model.User;
import java.util.Optional;
import java.util.List;

public interface UserDAO {
    User save(User user);
    Optional<User> findById(Integer id);
    Optional<User> findByEmail(String email);
    boolean update(User user);
    boolean delete(Integer id);
    Optional<User> findById(Long id);
    boolean emailExists(String email);
}
