package com.foodcart.dao;

import com.foodcart.model.OrderItem;
import java.util.List;
import java.sql.Connection;
import java.sql.SQLException;

public interface OrderItemDAO {
    void create(Connection conn, OrderItem orderItem) throws SQLException;
    List<OrderItem> findByOrderId(Integer orderId);
}
