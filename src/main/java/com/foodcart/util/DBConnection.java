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
    private static final String DEMO_URL = "jdbc:h2:mem:foodcart;MODE=MySQL;DB_CLOSE_DELAY=-1;DATABASE_TO_LOWER=TRUE";

    public static Connection getConnection() throws SQLException {
        String url = System.getenv("DB_URL");
        String user = System.getenv("DB_USERNAME");
        String password = System.getenv("DB_PASSWORD");

        if (url == null || url.isBlank()) {
            try (InputStream input = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
                if (input != null) {
                    Properties prop = new Properties();
                    prop.load(input);
                    url = prop.getProperty("DB_URL", DEFAULT_URL);
                    user = prop.getProperty("DB_USERNAME", DEFAULT_USER);
                    password = prop.getProperty("DB_PASSWORD", DEFAULT_PASSWORD);
                } else {
                    url = DEMO_URL;
                    user = "sa";
                    password = "";
                }
            } catch (Exception e) {
                System.err.println("Warning: Could not load db.properties. Using embedded demo database.");
                url = DEMO_URL;
                user = "sa";
                password = "";
            }
        }

        try {
            boolean h2 = url.startsWith("jdbc:h2:");
            Class.forName(h2 ? "org.h2.Driver" : "com.mysql.cj.jdbc.Driver");
            return DriverManager.getConnection(url, user, password);
        } catch (ClassNotFoundException e) {
            throw new SQLException("Database JDBC driver not found in classpath.", e);
        }
    }
}
