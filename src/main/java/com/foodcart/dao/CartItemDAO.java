package com.foodcart.dao;

import com.foodcart.model.CartItem;
import java.util.List;
import java.util.Optional;

public interface CartItemDAO {
    Optional<CartItem> findByCartIdAndFoodId(Integer cartId, Integer foodId);
    List<CartItem> findByCartId(Integer cartId);
    void save(CartItem cartItem);
    void updateQuantity(Integer cartItemId, int quantity);
    void delete(Integer cartItemId);
    void deleteByCartId(Integer cartId);
    Optional<CartItem> findById(Integer cartItemId);
}
