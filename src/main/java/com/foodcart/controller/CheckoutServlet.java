package com.foodcart.controller;

import com.foodcart.model.Order;
import com.foodcart.model.CartItem;
import com.foodcart.service.OrderService;
import com.foodcart.service.impl.OrderServiceImpl;
import com.foodcart.service.CartService;
import com.foodcart.service.impl.CartServiceImpl;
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

@WebServlet("/customer/checkout")
public class CheckoutServlet extends HttpServlet {

    private OrderService orderService;
    private CartService cartService;

    @Override
    public void init() {
        orderService = new OrderServiceImpl();
        cartService = new CartServiceImpl();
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
        Integer userId = getUserId(request);
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Please log in.");
            return;
        }

        try {
            List<CartItem> items = cartService.getCartItems(userId);
            if (items == null || items.isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/customer/cart?error=Your cart is empty.");
                return;
            }
            
            BigDecimal subtotal = cartService.calculateSubtotal(items);
            request.setAttribute("deliveryFee", cartService.calculateDeliveryFee(items));
            request.setAttribute("tax", cartService.calculateTax(items));
            request.setAttribute("discount", cartService.calculateDiscount(items));
            request.setAttribute("cartItems", items);
            request.setAttribute("total", cartService.calculateTotal(items));
            
            request.getRequestDispatcher("/customer/checkout.jsp").forward(request, response);
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/customer/cart?error=An unexpected error occurred.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Integer userId = getUserId(request);
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Please log in.");
            return;
        }

        try {
            String address = request.getParameter("deliveryAddress") + ", " + 
                             request.getParameter("city") + ", " + 
                             request.getParameter("state") + " - " + 
                             request.getParameter("pincode");
            String phone = request.getParameter("phone");

            Order order = orderService.placeOrder(userId, address, phone);
            
            // Put order in session flash scope for confirmation page
            HttpSession session = request.getSession();
            session.setAttribute("lastOrder", order);
            
            response.sendRedirect(request.getContextPath() + "/customer/order-confirmation.jsp");
        } catch (FoodCartException e) {
            request.setAttribute("error", e.getMessage());
            doGet(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "An unexpected error occurred.");
            doGet(request, response);
        }
    }
}
