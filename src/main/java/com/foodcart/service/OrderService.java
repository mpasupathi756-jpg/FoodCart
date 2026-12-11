package com.foodcart.service;

import com.foodcart.model.Order;
import com.foodcart.model.OrderItem;
import java.util.List;
import java.util.Optional;

public interface OrderService {
    Order placeOrder(Integer userId, String deliveryAddress, String phone);
    List<Order> getCustomerOrders(Integer userId);
    Optional<Order> getOrderDetails(Integer userId, Integer orderId);
    List<OrderItem> getOrderItems(Integer userId, Integer orderId);
    void updateRestaurantOrderStatus(Integer orderId, Integer restaurantId, String status);
    void cancelOrder(Integer orderId, Integer userId);
}
