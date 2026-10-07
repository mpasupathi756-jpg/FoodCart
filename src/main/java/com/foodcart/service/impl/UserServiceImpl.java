package com.foodcart.service.impl;

import com.foodcart.dao.UserDAO;
import com.foodcart.dao.impl.UserDAOImpl;
import com.foodcart.model.User;
import com.foodcart.model.enums.UserRole;
import com.foodcart.service.UserService;
import com.foodcart.util.PasswordUtil;
import com.foodcart.exception.FoodCartException;

import java.util.Optional;

public class UserServiceImpl implements UserService {

    private final UserDAO userDAO;

    public UserServiceImpl() {
        this.userDAO = new UserDAOImpl();
    }
    
    public UserServiceImpl(UserDAO userDAO) {
        this.userDAO = userDAO;
    }

    @Override
    public User registerUser(User user) {
        // Validation
        if (user.getName() == null || user.getName().trim().isEmpty()) {
            throw new FoodCartException("Name cannot be empty.");
        }
        if (user.getEmail() == null || !user.getEmail().matches("^[A-Za-z0-9+_.-]+@(.+)$")) {
            throw new FoodCartException("Invalid email format.");
        }
        if (user.getPassword() == null || user.getPassword().length() < 6) {
            throw new FoodCartException("Password must be at least 6 characters.");
        }
        if (user.getRole() == UserRole.ADMIN) {
            throw new FoodCartException("Cannot register as ADMIN.");
        }
        if (userDAO.emailExists(user.getEmail())) {
            throw new FoodCartException("Email is already registered.");
        }
        
        // Hash password
        user.setPassword(PasswordUtil.hashPassword(user.getPassword()));
        
        return userDAO.save(user);
    }

    @Override
    public Optional<User> getUserById(Integer id) {
        return userDAO.findById(id);
    }

    @Override
    public Optional<User> getUserByEmail(String email) {
        return userDAO.findByEmail(email);
    }

    @Override
    public User authenticate(String email, String plainPassword) {
        Optional<User> userOpt = userDAO.findByEmail(email);
        if (userOpt.isPresent()) {
            User user = userOpt.get();
            if (PasswordUtil.verifyPassword(plainPassword, user.getPassword())) {
                return user;
            }
        }
        return null;
    }

    @Override
    public boolean emailExists(String email) {
        return userDAO.emailExists(email);
    }
}
