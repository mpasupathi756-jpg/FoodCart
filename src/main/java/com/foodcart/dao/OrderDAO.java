package com.foodcart.dao;

import com.foodcart.model.Order;
import java.util.List;
import java.util.Optional;
import java.sql.Connection;
import java.sql.SQLException;

public interface OrderDAO {
    Order create(Connection conn, Order order) throws SQLException;
    Optional<Order> findById(Integer orderId);
    List<Order> findByUserId(Integer userId);
    List<Order> findByRestaurantId(Integer restaurantId);
    boolean updateStatusByRestaurant(Integer orderId, Integer restaurantId, String status);
    boolean updateStatusByCustomer(Integer orderId, Integer userId, String status);
}
