package com.foodcart.service;

import com.foodcart.model.Cart;
import com.foodcart.model.CartItem;
import java.math.BigDecimal;
import java.util.List;

public interface CartService {
    Cart getOrCreateCart(Integer userId);
    void addItem(Integer userId, Integer foodId, int quantity);
    void updateQuantity(Integer userId, Integer cartItemId, int newQuantity);
    void increaseQuantity(Integer userId, Integer cartItemId);
    void decreaseQuantity(Integer userId, Integer cartItemId);
    void removeItem(Integer userId, Integer cartItemId);
    void clearCart(Integer userId);
    List<CartItem> getCartItems(Integer userId);
    BigDecimal calculateSubtotal(List<CartItem> items);
    BigDecimal calculateDeliveryFee(List<CartItem> items);
    BigDecimal calculateTax(List<CartItem> items);
    BigDecimal calculateDiscount(List<CartItem> items);
    BigDecimal calculateTotal(List<CartItem> items);
}
