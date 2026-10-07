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
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<!DOCTYPE html><html><head><title>Database Connection Test</title></head><body style='font-family: Arial, sans-serif; padding: 20px;'>");
        out.println("<h2>MySQL Database Connection Test</h2>");
        
        try (Connection conn = DBConnection.getConnection()) {
            if (conn != null && !conn.isClosed()) {
                out.println("<h3 style='color: green;'>✅ SUCCESS</h3>");
                out.println("<p>Successfully connected to MySQL Database: <strong>foodcart_db</strong>.</p>");
                out.println("<p>The JDBC Driver is working perfectly.</p>");
            } else {
                out.println("<h3 style='color: red;'>❌ FAILED</h3>");
                out.println("<p>Connection could not be established. Unknown error.</p>");
            }
        } catch (Exception e) {
            out.println("<h3 style='color: red;'>❌ FAILED</h3>");
            out.println("<p>Could not connect to the database.</p>");
            out.println("<div style='background-color: #ffe6e6; padding: 15px; border-left: 5px solid red;'>");
            out.println("<strong>Error Message:</strong> " + e.getMessage());
            out.println("</div>");
            out.println("<p>Please check your MySQL server status, username, and password in <code>db.properties</code>.</p>");
        }
        
        out.println("</body></html>");
    }
}
