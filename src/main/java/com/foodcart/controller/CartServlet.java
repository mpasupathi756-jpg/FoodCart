package com.foodcart.controller;

import com.foodcart.model.CartItem;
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

@WebServlet({
    "/customer/cart", 
    "/customer/cart/add", 
    "/customer/cart/update", 
    "/customer/cart/increase", 
    "/customer/cart/decrease", 
    "/customer/cart/remove", 
    "/customer/cart/clear"
})
public class CartServlet extends HttpServlet {

    private CartService cartService;

    @Override
    public void init() {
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
        String path = request.getServletPath();
        Integer userId = getUserId(request);
        
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Please log in.");
            return;
        }

        if ("/customer/cart".equals(path)) {
            List<CartItem> items = cartService.getCartItems(userId);
            BigDecimal subtotal = cartService.calculateSubtotal(items);
            request.setAttribute("deliveryFee", cartService.calculateDeliveryFee(items));
            request.setAttribute("tax", cartService.calculateTax(items));
            request.setAttribute("discount", cartService.calculateDiscount(items));
            BigDecimal total = cartService.calculateTotal(items);
            
            request.setAttribute("cartItems", items);
            request.setAttribute("subtotal", subtotal);
            request.setAttribute("total", total);
            
            request.getRequestDispatcher("/customer/cart.jsp").forward(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "GET not supported for this action.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String path = request.getServletPath();
        Integer userId = getUserId(request);

        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Please log in.");
            return;
        }

        try {
            if ("/customer/cart/add".equals(path)) {
                Integer foodId = Integer.parseInt(request.getParameter("foodId"));
                int quantity = Integer.parseInt(request.getParameter("quantity"));
                cartService.addItem(userId, foodId, quantity);
                response.sendRedirect(request.getContextPath() + "/customer/cart?success=Added to cart.");
                
            } else if ("/customer/cart/update".equals(path)) {
                Integer cartItemId = Integer.parseInt(request.getParameter("cartItemId"));
                int quantity = Integer.parseInt(request.getParameter("quantity"));
                cartService.updateQuantity(userId, cartItemId, quantity);
                response.sendRedirect(request.getContextPath() + "/customer/cart?success=Quantity updated.");
                
            } else if ("/customer/cart/increase".equals(path)) {
                Integer cartItemId = Integer.parseInt(request.getParameter("cartItemId"));
                cartService.increaseQuantity(userId, cartItemId);
                response.sendRedirect(request.getContextPath() + "/customer/cart?success=Quantity increased.");
                
            } else if ("/customer/cart/decrease".equals(path)) {
                Integer cartItemId = Integer.parseInt(request.getParameter("cartItemId"));
                cartService.decreaseQuantity(userId, cartItemId);
                response.sendRedirect(request.getContextPath() + "/customer/cart?success=Quantity decreased.");
                
            } else if ("/customer/cart/remove".equals(path)) {
                Integer cartItemId = Integer.parseInt(request.getParameter("cartItemId"));
                cartService.removeItem(userId, cartItemId);
                response.sendRedirect(request.getContextPath() + "/customer/cart?success=Item removed.");
                
            } else if ("/customer/cart/clear".equals(path)) {
                cartService.clearCart(userId);
                response.sendRedirect(request.getContextPath() + "/customer/cart?success=Cart cleared.");
            }
        } catch (FoodCartException e) {
            response.sendRedirect(request.getContextPath() + "/customer/cart?error=" + e.getMessage());
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/customer/cart?error=Invalid numeric value.");
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/customer/cart?error=An unexpected error occurred.");
        }
    }
}
