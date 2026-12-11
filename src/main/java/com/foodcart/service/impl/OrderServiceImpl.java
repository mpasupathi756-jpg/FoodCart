package com.foodcart.service.impl;

import com.foodcart.dao.OrderDAO;
import com.foodcart.dao.impl.OrderDAOImpl;
import com.foodcart.dao.OrderItemDAO;
import com.foodcart.dao.impl.OrderItemDAOImpl;
import com.foodcart.dao.CartDAO;
import com.foodcart.dao.impl.CartDAOImpl;
import com.foodcart.dao.CartItemDAO;
import com.foodcart.dao.impl.CartItemDAOImpl;
import com.foodcart.dao.FoodItemDAO;
import com.foodcart.dao.impl.FoodItemDAOImpl;
import com.foodcart.model.*;
import com.foodcart.model.enums.OrderStatus;
import com.foodcart.service.OrderService;
import com.foodcart.service.CartService;
import com.foodcart.service.impl.CartServiceImpl;
import com.foodcart.exception.FoodCartException;
import com.foodcart.util.DBConnection;

import java.sql.Connection;
import java.sql.SQLException;
import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;

public class OrderServiceImpl implements OrderService {

    private final OrderDAO orderDAO = new OrderDAOImpl();
    private final OrderItemDAO orderItemDAO = new OrderItemDAOImpl();
    private final CartDAO cartDAO = new CartDAOImpl();
    private final CartItemDAO cartItemDAO = new CartItemDAOImpl();
    private final FoodItemDAO foodItemDAO = new FoodItemDAOImpl();
    private final CartService cartService = new CartServiceImpl();
    private static final ConcurrentHashMap<Integer, Object> CHECKOUT_LOCKS = new ConcurrentHashMap<>();

    @Override
    public Order placeOrder(Integer userId, String deliveryAddress, String phone) {
        Object lock = CHECKOUT_LOCKS.computeIfAbsent(userId, ignored -> new Object());
        synchronized (lock) {
            try {
                return placeOrderLocked(userId, deliveryAddress, phone);
            } finally {
                CHECKOUT_LOCKS.remove(userId, lock);
            }
        }
    }

    private Order placeOrderLocked(Integer userId, String deliveryAddress, String phone) {
        if (deliveryAddress == null || deliveryAddress.trim().isEmpty() || deliveryAddress.length() > 255
                || deliveryAddress.contains("<") || deliveryAddress.contains(">")
                || phone == null || !phone.matches("^[0-9]{10}$")) {
            throw new FoodCartException("Delivery address and phone are required.");
        }

        Cart cart = cartDAO.findByUserId(userId)
                .orElseThrow(() -> new FoodCartException("Cart not found."));

        List<CartItem> cartItems = cartItemDAO.findByCartId(cart.getId());
        if (cartItems.isEmpty()) {
            throw new FoodCartException("Cannot place an order with an empty cart.");
        }

        Integer restaurantId = cartItems.get(0).getRestaurantId();
        BigDecimal totalAmount;

        for (CartItem item : cartItems) {
            FoodItem food = foodItemDAO.findById(item.getFoodId())
                    .orElseThrow(() -> new FoodCartException("Food item no longer exists."));
            if (!food.getAvailable()) {
                throw new FoodCartException("Item '" + food.getName() + "' is no longer available.");
            }
            if (item.getQuantity() < 1) {
                throw new FoodCartException("Invalid quantity for item '" + food.getName() + "'.");
            }
        }
        totalAmount = cartService.calculateTotal(cartItems);

        Order order = new Order();
        order.setUserId(userId);
        order.setRestaurantId(restaurantId);
        order.setDeliveryAddress(deliveryAddress);
        order.setPhone(phone);
        order.setTotalAmount(totalAmount);
        order.setStatus("PLACED");

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Begin Transaction

            // 1. Create order
            order = orderDAO.create(conn, order);

            // 2. Create order items
            for (CartItem item : cartItems) {
                FoodItem food = foodItemDAO.findById(item.getFoodId()).get();
                OrderItem oi = new OrderItem();
                oi.setOrderId(order.getId());
                oi.setFoodId(food.getId());
                oi.setQuantity(item.getQuantity());
                oi.setPrice(food.getPrice()); // authoritative price
                oi.setSubtotal(food.getPrice().multiply(new BigDecimal(item.getQuantity())));
                orderItemDAO.create(conn, oi);
            }

            // 3. Clear cart
            try (java.sql.PreparedStatement stmt = conn.prepareStatement("DELETE FROM cart_items WHERE cart_id = ?")) {
                stmt.setInt(1, cart.getId());
                stmt.executeUpdate();
            }

            conn.commit(); // Commit Transaction
            return order;
        } catch (Exception e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
            if (e instanceof FoodCartException foodCartException) {
                throw foodCartException;
            }
            throw new FoodCartException("Failed to place order. No order was created.", e);
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
        }
    }

    @Override
    public List<Order> getCustomerOrders(Integer userId) {
        return orderDAO.findByUserId(userId);
    }

    @Override
    public Optional<Order> getOrderDetails(Integer userId, Integer orderId) {
        Optional<Order> orderOpt = orderDAO.findById(orderId);
        if (orderOpt.isPresent() && !orderOpt.get().getUserId().equals(userId)) {
            throw new FoodCartException("Unauthorized access to order.");
        }
        return orderOpt;
    }

    @Override
    public List<OrderItem> getOrderItems(Integer userId, Integer orderId) {
        getOrderDetails(userId, orderId).orElseThrow(() -> new FoodCartException("Order not found."));
        return orderItemDAO.findByOrderId(orderId);
    }

    @Override
    public void updateRestaurantOrderStatus(Integer orderId, Integer restaurantId, String status) {
        try {
            OrderStatus.valueOf(status);
        } catch (Exception e) {
            throw new FoodCartException("Invalid order status.");
        }
        Order order = orderDAO.findById(orderId)
                .orElseThrow(() -> new FoodCartException("Order not found."));
        if (!restaurantId.equals(order.getRestaurantId())) {
            throw new FoodCartException("Order not found for this restaurant.");
        }
        OrderStatus current = OrderStatus.valueOf(order.getStatus());
        OrderStatus next = OrderStatus.valueOf(status);
        boolean cancellationAllowed = next == OrderStatus.CANCELLED
                && (current == OrderStatus.PLACED || current == OrderStatus.CONFIRMED || current == OrderStatus.PREPARING);
        boolean forwardProgress = next.ordinal() >= current.ordinal()
                && current != OrderStatus.CANCELLED && current != OrderStatus.DELIVERED;
        if (!cancellationAllowed && !forwardProgress) {
            throw new FoodCartException("Order status cannot move backwards.");
        }
        if (!orderDAO.updateStatusByRestaurant(orderId, restaurantId, status)) {
            throw new FoodCartException("Order not found for this restaurant.");
        }
    }

    @Override
    public void cancelOrder(Integer orderId, Integer userId) {
        if (!orderDAO.updateStatusByCustomer(orderId, userId, OrderStatus.CANCELLED.name())) {
            throw new FoodCartException("Only placed or confirmed orders can be cancelled.");
        }
    }
}
