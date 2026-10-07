package com.foodcart.service.impl;

import com.foodcart.dao.CartDAO;
import com.foodcart.dao.impl.CartDAOImpl;
import com.foodcart.dao.CartItemDAO;
import com.foodcart.dao.impl.CartItemDAOImpl;
import com.foodcart.dao.FoodItemDAO;
import com.foodcart.dao.impl.FoodItemDAOImpl;
import com.foodcart.model.Cart;
import com.foodcart.model.CartItem;
import com.foodcart.model.FoodItem;
import com.foodcart.service.CartService;
import com.foodcart.exception.FoodCartException;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

public class CartServiceImpl implements CartService {

    private final CartDAO cartDAO;
    private final CartItemDAO cartItemDAO;
    private final FoodItemDAO foodItemDAO;

    public CartServiceImpl() {
        this.cartDAO = new CartDAOImpl();
        this.cartItemDAO = new CartItemDAOImpl();
        this.foodItemDAO = new FoodItemDAOImpl();
    }

    @Override
    public Cart getOrCreateCart(Integer userId) {
        Optional<Cart> cartOpt = cartDAO.findByUserId(userId);
        if (cartOpt.isPresent()) {
            return cartOpt.get();
        }
        Cart newCart = new Cart();
        newCart.setUserId(userId);
        return cartDAO.create(newCart);
    }

    @Override
    public void addItem(Integer userId, Integer foodId, int quantity) {
        if (quantity <= 0 || quantity > 20) {
            throw new FoodCartException("Quantity must be between 1 and 20.");
        }

        FoodItem food = foodItemDAO.findById(foodId)
            .orElseThrow(() -> new FoodCartException("Food item not found."));

        if (!food.getAvailable()) {
            throw new FoodCartException("Sorry, this food is currently unavailable.");
        }

        Cart cart = getOrCreateCart(userId);
        List<CartItem> existingItems = cartItemDAO.findByCartId(cart.getId());

        // Single Restaurant Constraint
        if (!existingItems.isEmpty()) {
            Integer existingRestaurantId = existingItems.get(0).getRestaurantId();
            if (!food.getRestaurantId().equals(existingRestaurantId)) {
                throw new FoodCartException("Your cart contains items from another restaurant. Clear the cart before adding this item.");
            }
        }

        Optional<CartItem> existingItemOpt = cartItemDAO.findByCartIdAndFoodId(cart.getId(), foodId);
        if (existingItemOpt.isPresent()) {
            CartItem existingItem = existingItemOpt.get();
            int newQty = existingItem.getQuantity() + quantity;
            if (newQty > 20) newQty = 20; // Cap at 20
            cartItemDAO.updateQuantity(existingItem.getId(), newQty);
        } else {
            CartItem newItem = new CartItem();
            newItem.setCartId(cart.getId());
            newItem.setFoodId(foodId);
            newItem.setQuantity(quantity);
            newItem.setPrice(food.getPrice());
            cartItemDAO.save(newItem);
        }
        
        cartDAO.update(cart);
    }

    @Override
    public void updateQuantity(Integer userId, Integer cartItemId, int newQuantity) {
        if (newQuantity <= 0 || newQuantity > 20) {
            throw new FoodCartException("Quantity must be between 1 and 20.");
        }
        Cart cart = getCartVerified(userId);
        CartItem item = getCartItemVerified(cart.getId(), cartItemId);
        cartItemDAO.updateQuantity(item.getId(), newQuantity);
        cartDAO.update(cart);
    }

    @Override
    public void increaseQuantity(Integer userId, Integer cartItemId) {
        Cart cart = getCartVerified(userId);
        CartItem item = getCartItemVerified(cart.getId(), cartItemId);
        int newQty = item.getQuantity() + 1;
        if (newQty > 20) throw new FoodCartException("Maximum quantity is 20.");
        cartItemDAO.updateQuantity(item.getId(), newQty);
        cartDAO.update(cart);
    }

    @Override
    public void decreaseQuantity(Integer userId, Integer cartItemId) {
        Cart cart = getCartVerified(userId);
        CartItem item = getCartItemVerified(cart.getId(), cartItemId);
        int newQty = item.getQuantity() - 1;
        if (newQty <= 0) {
            cartItemDAO.delete(item.getId());
        } else {
            cartItemDAO.updateQuantity(item.getId(), newQty);
        }
        cartDAO.update(cart);
    }

    @Override
    public void removeItem(Integer userId, Integer cartItemId) {
        Cart cart = getCartVerified(userId);
        CartItem item = getCartItemVerified(cart.getId(), cartItemId);
        cartItemDAO.delete(item.getId());
        cartDAO.update(cart);
    }

    @Override
    public void clearCart(Integer userId) {
        Cart cart = getCartVerified(userId);
        cartItemDAO.deleteByCartId(cart.getId());
        cartDAO.update(cart);
    }

    @Override
    public List<CartItem> getCartItems(Integer userId) {
        Cart cart = getOrCreateCart(userId);
        return cartItemDAO.findByCartId(cart.getId());
    }

    @Override
    public BigDecimal calculateSubtotal(List<CartItem> items) {
        return items.stream()
            .map(CartItem::getItemSubtotal)
            .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    @Override
    public BigDecimal calculateTotal(List<CartItem> items) {
        // Delivery and Taxes are placeholder for now, so total = subtotal
        return calculateSubtotal(items);
    }

    private Cart getCartVerified(Integer userId) {
        return cartDAO.findByUserId(userId)
            .orElseThrow(() -> new FoodCartException("Cart not found."));
    }

    private CartItem getCartItemVerified(Integer cartId, Integer cartItemId) {
        CartItem item = cartItemDAO.findById(cartItemId)
            .orElseThrow(() -> new FoodCartException("Cart item not found."));
        if (!item.getCartId().equals(cartId)) {
            throw new FoodCartException("Unauthorized access to cart item.");
        }
        return item;
    }
}
