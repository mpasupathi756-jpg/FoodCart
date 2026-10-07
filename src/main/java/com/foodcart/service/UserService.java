package com.foodcart.service;

import com.foodcart.model.User;
import java.util.Optional;

public interface UserService {
    User registerUser(User user);
    Optional<User> getUserById(Integer id);
    Optional<User> getUserByEmail(String email);
    User authenticate(String email, String plainPassword);
    boolean emailExists(String email);
}
