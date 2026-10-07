package com.foodcart.listener;

import com.foodcart.util.DatabaseInitializer;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;

/**
 * Application Lifecycle Listener that initializes the database and verifies
 * connections when the servlet container starts up.
 */
@WebListener
public class AppContextListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("[FoodCart] Initializing FoodCart application and database connectivity...");
        try {
            boolean initialized = DatabaseInitializer.initializeDatabase(true);
            if (initialized) {
                System.out.println("[FoodCart] Database initialized and verified successfully on startup.");
            } else {
                System.err.println("[FoodCart] Warning: Database initialization had issues on startup.");
            }
        } catch (Exception e) {
            System.err.println("[FoodCart] Error during startup database initialization: " + e.getMessage());
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        System.out.println("[FoodCart] Context destroyed. Shutting down FoodCart.");
    }
}
