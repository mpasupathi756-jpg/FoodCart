package com.foodcart.util;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

public class DBConnection {
    private static final String DEFAULT_URL = "jdbc:mysql://localhost:3306/foodcart_db";
    private static final String DEFAULT_USER = "root";
    private static final String DEFAULT_PASSWORD = "root";

    public static Connection getConnection() throws SQLException {
        String url = System.getenv("DB_URL");
        String user = System.getenv("DB_USERNAME");
        String password = System.getenv("DB_PASSWORD");

        if (url == null) {
            try (InputStream input = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
                if (input != null) {
                    Properties prop = new Properties();
                    prop.load(input);
                    url = prop.getProperty("DB_URL", DEFAULT_URL);
                    user = prop.getProperty("DB_USERNAME", DEFAULT_USER);
                    password = prop.getProperty("DB_PASSWORD", DEFAULT_PASSWORD);
                } else {
                    url = DEFAULT_URL;
                    user = DEFAULT_USER;
                    password = DEFAULT_PASSWORD;
                }
            } catch (Exception e) {
                System.err.println("Warning: Could not load db.properties. Using default credentials.");
                url = DEFAULT_URL;
                user = DEFAULT_USER;
                password = DEFAULT_PASSWORD;
            }
        }

        try {
            // Explicitly load MySQL driver for older environments (Tomcat usually handles it, but good practice)
            Class.forName("com.mysql.cj.jdbc.Driver");
            return DriverManager.getConnection(url, user, password);
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC Driver (com.mysql.cj.jdbc.Driver) not found in classpath.", e);
        }
    }
}
