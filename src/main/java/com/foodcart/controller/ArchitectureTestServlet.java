package com.foodcart.controller;

import com.foodcart.service.FoodItemService;
import com.foodcart.service.impl.FoodItemServiceImpl;
import com.foodcart.model.FoodItem;
import com.foodcart.exception.FoodCartException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/test-arch")
public class ArchitectureTestServlet extends HttpServlet {
    
    private final FoodItemService foodItemService = new FoodItemServiceImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        var session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("role"))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<html><body>");
        out.println("<h2>Architecture Layer Test (Phase 3)</h2>");
        
        try {
            List<FoodItem> items = foodItemService.getAllFoodItems();
            out.println("<p style='color:green;'>SUCCESS: Service and DAO layer working. Found " + items.size() + " food items.</p>");
            out.println("<ul>");
            for (FoodItem item : items) {
                out.println("<li>" + item.getName() + " - ₹" + item.getPrice() + "</li>");
            }
            out.println("</ul>");
        } catch (FoodCartException e) {
            out.println("<p style='color:red;'>FAILED: Database or business operation failed.</p>");
        } catch (Exception e) {
            out.println("<p style='color:red;'>FAILED: Architecture check could not complete.</p>");
        }
        
        out.println("<br><a href='home'>Go to Home Servlet</a>");
        out.println("</body></html>");
    }
}
