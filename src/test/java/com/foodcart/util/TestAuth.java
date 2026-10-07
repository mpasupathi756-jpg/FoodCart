package com.foodcart.util;

import com.foodcart.model.User;
import com.foodcart.service.UserService;
import com.foodcart.service.impl.UserServiceImpl;

public class TestAuth {
    public static void main(String[] args) {
        UserService service = new UserServiceImpl();
        User u = service.authenticate("customer@example.com", "customer123");
        System.out.println("Customer auth result: " + (u != null ? "SUCCESS (id=" + u.getId() + ", name=" + u.getName() + ")" : "FAILED"));

        User admin = service.authenticate("admin@foodcart.com", "admin123");
        System.out.println("Admin auth result: " + (admin != null ? "SUCCESS (id=" + admin.getId() + ")" : "FAILED"));

        User owner = service.authenticate("owner@spicehub.com", "owner123");
        System.out.println("Owner auth result: " + (owner != null ? "SUCCESS (id=" + owner.getId() + ")" : "FAILED"));
    }
}
