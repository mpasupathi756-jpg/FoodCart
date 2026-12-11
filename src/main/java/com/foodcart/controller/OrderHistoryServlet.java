package com.foodcart.controller;

import com.foodcart.model.Order;
import com.foodcart.model.OrderItem;
import com.foodcart.service.OrderService;
import com.foodcart.service.impl.OrderServiceImpl;
import com.foodcart.service.RestaurantService;
import com.foodcart.service.impl.RestaurantServiceImpl;
import com.foodcart.model.Restaurant;
import com.foodcart.exception.FoodCartException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;
import java.util.Optional;

@WebServlet({"/customer/orders", "/customer/order-details", "/customer/order-cancel", "/restaurant/order-status"})
public class OrderHistoryServlet extends HttpServlet {

    private OrderService orderService;
    private RestaurantService restaurantService;

    @Override
    public void init() {
        orderService = new OrderServiceImpl();
        restaurantService = new RestaurantServiceImpl();
    }

    private Integer getUserId(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            return null;
        }
        return (Integer) session.getAttribute("userId");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String path = request.getServletPath();
        Integer userId = getUserId(request);
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Please log in.");
            return;
        }

        try {
            if ("/customer/orders".equals(path)) {
                List<Order> orders = orderService.getCustomerOrders(userId);
                request.setAttribute("orders", orders);
                request.getRequestDispatcher("/customer/orders.jsp").forward(request, response);
            } else if ("/customer/order-details".equals(path)) {
                String idStr = request.getParameter("id");
                if (idStr == null) {
                    response.sendRedirect(request.getContextPath() + "/customer/orders?error=Invalid order ID.");
                    return;
                }
                Integer orderId = Integer.parseInt(idStr);
                Optional<Order> orderOpt = orderService.getOrderDetails(userId, orderId);
                
                if (orderOpt.isPresent()) {
                    List<OrderItem> items = orderService.getOrderItems(userId, orderId);
                    request.setAttribute("order", orderOpt.get());
                    request.setAttribute("orderItems", items);
                    request.getRequestDispatcher("/customer/order-details.jsp").forward(request, response);
                } else {
                    response.sendRedirect(request.getContextPath() + "/customer/orders?error=Order not found.");
                }
            }
        } catch (FoodCartException e) {
            response.sendRedirect(request.getContextPath() + "/customer/orders?error=" + e.getMessage());
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/customer/orders?error=An unexpected error occurred.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        Integer userId = getUserId(request);
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Please log in.");
            return;
        }
        String path = request.getServletPath();
        try {
            Integer orderId = Integer.parseInt(request.getParameter("orderId"));
            if ("/customer/order-cancel".equals(path)) {
                orderService.cancelOrder(orderId, userId);
                response.sendRedirect(request.getContextPath() + "/customer/orders?success=Order cancelled.");
                return;
            }
            if ("/restaurant/order-status".equals(path)) {
                Restaurant restaurant = restaurantService.getRestaurantByUserId(userId)
                        .orElseThrow(() -> new FoodCartException("Restaurant profile not found."));
                orderService.updateRestaurantOrderStatus(orderId, restaurant.getId(), request.getParameter("status"));
                response.sendRedirect(request.getContextPath() + "/restaurant/dashboard.jsp?success=Order status updated.");
                return;
            }
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/customer/orders?error=Invalid order ID.");
        } catch (FoodCartException e) {
            String target = "/restaurant/order-status".equals(path) ? "/restaurant/dashboard.jsp" : "/customer/orders";
            response.sendRedirect(request.getContextPath() + target + "?error=" + java.net.URLEncoder.encode(e.getMessage(), java.nio.charset.StandardCharsets.UTF_8));
        }
    }
}
