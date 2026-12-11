package com.foodcart.controller;

import com.foodcart.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;

@WebServlet("/test-db")
public class TestDBConnectionServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        if (!isAdmin(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<!DOCTYPE html><html><head><title>Database Connection Test</title></head><body style='font-family: Arial, sans-serif; padding: 20px;'>");
        out.println("<h2>FoodCart Database Connection Test</h2>");
        
        try (Connection conn = DBConnection.getConnection()) {
            if (conn != null && !conn.isClosed()) {
                out.println("<h3 style='color: green;'>✅ SUCCESS</h3>");
                out.println("<p>FoodCart database connectivity is healthy.</p>");
                out.println("<p>The JDBC Driver is working perfectly.</p>");
            } else {
                out.println("<h3 style='color: red;'>❌ FAILED</h3>");
                out.println("<p>Connection could not be established. Unknown error.</p>");
            }
        } catch (Exception e) {
            out.println("<h3 style='color: red;'>❌ FAILED</h3>");
            out.println("<p>Could not connect to the database.</p>");
            out.println("<p>The database is unavailable. Check the deployment database configuration and server logs.</p>");
        }
        
        out.println("</body></html>");
    }

    private boolean isAdmin(HttpServletRequest request) {
        var session = request.getSession(false);
        return session != null && "ADMIN".equals(session.getAttribute("role"));
    }
}
