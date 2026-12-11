package com.foodcart.controller;

import com.foodcart.model.User;
import com.foodcart.model.enums.UserRole;
import com.foodcart.service.UserService;
import com.foodcart.service.impl.UserServiceImpl;
import com.foodcart.exception.FoodCartException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private UserService userService;

    @Override
    public void init() {
        userService = new UserServiceImpl();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.getRequestDispatcher("/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String roleStr = request.getParameter("role");

        try {
            if (password == null || !password.equals(confirmPassword)) {
                throw new FoodCartException("Passwords do not match.");
            }

            User user = new User();
            user.setName(name);
            user.setEmail(email);
            user.setPhone(phone);
            user.setPassword(password);
            
            UserRole role = roleStr == null ? UserRole.CUSTOMER : UserRole.valueOf(roleStr.toUpperCase());
            if (role == UserRole.ADMIN) {
                throw new FoodCartException("Invalid role selected.");
            }
            user.setRole(role);

            userService.registerUser(user);

            response.sendRedirect(request.getContextPath() + "/login?success=Registration successful. Please login.");
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", "Invalid role selected.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        } catch (FoodCartException e) {
            request.setAttribute("error", e.getMessage());
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "An unexpected error occurred.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        }
    }
}
