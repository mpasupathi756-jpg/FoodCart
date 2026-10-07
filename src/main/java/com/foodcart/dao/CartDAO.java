package com.foodcart.dao;

import com.foodcart.model.Cart;
import java.util.Optional;

public interface CartDAO {
    Optional<Cart> findByUserId(Integer userId);
    Cart create(Cart cart);
    void update(Cart cart);
    void clearCart(Integer cartId);
}
