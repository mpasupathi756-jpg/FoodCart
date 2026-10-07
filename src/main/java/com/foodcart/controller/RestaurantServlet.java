package com.foodcart.controller;

import com.foodcart.model.Restaurant;
import com.foodcart.service.RestaurantService;
import com.foodcart.service.impl.RestaurantServiceImpl;
import com.foodcart.exception.FoodCartException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.Optional;

@WebServlet("/restaurant/profile")
public class RestaurantServlet extends HttpServlet {

    private RestaurantService restaurantService;

    @Override
    public void init() {
        restaurantService = new RestaurantServiceImpl();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        Integer userId = (Integer) session.getAttribute("userId");
        
        Optional<Restaurant> resOpt = restaurantService.getRestaurantByUserId(userId);
        if (resOpt.isPresent()) {
            request.setAttribute("restaurant", resOpt.get());
        }
        
        request.getRequestDispatcher("/restaurant/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        Integer userId = (Integer) session.getAttribute("userId");
        
        String name = request.getParameter("restaurantName");
        String description = request.getParameter("description");
        String address = request.getParameter("address");
        String phone = request.getParameter("phone");
        String image = request.getParameter("image");
        String status = request.getParameter("status");
        
        try {
            Restaurant r = new Restaurant();
            r.setUserId(userId);
            r.setRestaurantName(name);
            r.setDescription(description);
            r.setAddress(address);
            r.setPhone(phone);
            r.setImage(image);
            r.setStatus(status);
            
            Optional<Restaurant> existing = restaurantService.getRestaurantByUserId(userId);
            if (existing.isPresent()) {
                r.setId(existing.get().getId());
                restaurantService.updateRestaurant(r);
            } else {
                restaurantService.createRestaurant(r);
            }
            
            response.sendRedirect(request.getContextPath() + "/restaurant/profile?success=Profile updated successfully");
        } catch (FoodCartException e) {
            request.setAttribute("error", e.getMessage());
            doGet(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "An unexpected error occurred.");
            doGet(request, response);
        }
    }
}
