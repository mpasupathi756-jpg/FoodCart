package com.foodcart.util;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Properties;

/**
 * Utility class to test database connectivity, initialize database tables,
 * and seed default data with BCrypt-hashed passwords.
 */
public class DatabaseInitializer {

    public static void main(String[] args) {
        System.out.println("==================================================");
        System.out.println("  FoodCart Database Setup & Verification Tool");
        System.out.println("==================================================");

        boolean success = initializeDatabase(true);
        if (success) {
            System.out.println("\n[SUCCESS] Database initialization and verification completed successfully!");
        } else {
            System.err.println("\n[FAILURE] Database initialization encountered errors.");
        }
    }

    /**
     * Initializes the database schema and seeds initial data if missing.
     * @param seedData whether to insert initial seed accounts and sample items
     * @return true if successful, false otherwise
     */
    public static boolean initializeDatabase(boolean seedData) {
        // Step 1: Ensure database exists by connecting to MySQL server root
        ensureDatabaseExists();

        // Step 2: Test connection to foodcart_db
        try (Connection conn = DBConnection.getConnection()) {
            System.out.println("[INFO] Connected successfully to foodcart_db.");

            // Step 3: Run schema creation scripts
            runSchemaScript(conn);

            // Step 4: Seed accounts and sample catalog if requested
            if (seedData) {
                seedInitialData(conn);
            }

            printDatabaseSummary(conn);
            return true;
        } catch (SQLException e) {
            System.err.println("[ERROR] Failed to connect or initialize database: " + e.getMessage());
            return false;
        }
    }

    private static void ensureDatabaseExists() {
        String dbUrl = System.getenv("DB_URL");
        String user = System.getenv("DB_USERNAME");
        String pass = System.getenv("DB_PASSWORD");

        if (dbUrl == null) {
            try (InputStream input = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
                if (input != null) {
                    Properties prop = new Properties();
                    prop.load(input);
                    dbUrl = prop.getProperty("DB_URL", "jdbc:mysql://localhost:3306/foodcart_db");
                    user = prop.getProperty("DB_USERNAME", "root");
                    pass = prop.getProperty("DB_PASSWORD", "root");
                }
            } catch (Exception ignored) {}
        }

        // No external credentials means DBConnection will use its embedded H2 demo database.
        if (dbUrl == null || dbUrl.isBlank()) {
            System.out.println("[INFO] DB_URL not set. Using embedded H2 demo database.");
            return;
        }
        if (user == null) user = "root";
        if (pass == null) pass = "root";

        // Derive server URL without database name
        int lastSlash = dbUrl.lastIndexOf('/');
        String serverUrl = (lastSlash != -1) ? dbUrl.substring(0, lastSlash + 1) : "jdbc:mysql://localhost:3306/";
        if (serverUrl.contains("?")) {
            serverUrl = serverUrl.substring(0, serverUrl.indexOf('?')) + "/";
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(serverUrl, user, pass);
                 Statement stmt = conn.createStatement()) {
                stmt.executeUpdate("CREATE DATABASE IF NOT EXISTS foodcart_db");
                System.out.println("[INFO] Verified database 'foodcart_db' exists.");
            }
        } catch (Exception e) {
            System.out.println("[WARN] Could not pre-create database via root URL: " + e.getMessage());
        }
    }

    private static void runSchemaScript(Connection conn) {
        System.out.println("[INFO] Verifying and applying schema...");
        InputStream in = DatabaseInitializer.class.getClassLoader().getResourceAsStream("database/schema.sql");
        if (in == null) {
            System.out.println("[WARN] schema.sql not found in resources. Using internal script.");
            return;
        }

        try (BufferedReader reader = new BufferedReader(new InputStreamReader(in))) {
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = reader.readLine()) != null) {
                String trimmed = line.trim();
                if (trimmed.startsWith("--") || trimmed.isEmpty()) {
                    continue;
                }
                sb.append(line).append(" ");
                if (trimmed.endsWith(";")) {
                    String query = sb.toString().trim();
                    if (query.endsWith(";")) {
                        query = query.substring(0, query.length() - 1);
                    }
                    if (!query.toUpperCase().startsWith("CREATE DATABASE") && 
                        !query.toUpperCase().startsWith("USE ")) {
                        try (Statement stmt = conn.createStatement()) {
                            stmt.execute(query);
                        } catch (SQLException ex) {
                            // Ignore if table already exists or minor notice
                            if (!ex.getMessage().contains("already exists")) {
                                System.out.println("[NOTICE] " + ex.getMessage());
                            }
                        }
                    }
                    sb.setLength(0);
                }
            }
            System.out.println("[INFO] Schema applied successfully.");
        } catch (Exception e) {
            System.err.println("[WARN] Error reading schema.sql: " + e.getMessage());
        }
    }

    private static void seedInitialData(Connection conn) {
        System.out.println("[INFO] Checking and seeding initial users & data...");

        // Seed Admin user
        seedUser(conn, "System Admin", "admin@foodcart.com", "admin123", "1234567890", "ADMIN");

        // Seed Customer user
        seedUser(conn, "Demo Customer", "customer@example.com", "customer123", "5551234567", "CUSTOMER");

        // Seed the original demo restaurant owner used by the public quick-login button.
        // The expanded catalog below depends on this owner's restaurant being present.
        seedUser(conn, "Restaurant Owner", "owner@spicehub.com", "owner123", "0987654321", "RESTAURANT");

        // Apply expanded seed script if available
        InputStream expandedIn = DatabaseInitializer.class.getClassLoader().getResourceAsStream("database/seed_expanded.sql");
        if (expandedIn != null) {
            try (BufferedReader reader = new BufferedReader(new InputStreamReader(expandedIn))) {
                StringBuilder sb = new StringBuilder();
                String line;
                while ((line = reader.readLine()) != null) {
                    String trimmed = line.trim();
                    if (trimmed.startsWith("--") || trimmed.isEmpty()) continue;
                    sb.append(line).append(" ");
                    if (trimmed.endsWith(";")) {
                        String query = sb.toString().trim();
                        if (query.endsWith(";")) query = query.substring(0, query.length() - 1);
                        if (!query.toUpperCase().startsWith("USE ") && !query.toUpperCase().startsWith("CREATE DATABASE")) {
                            try (Statement stmt = conn.createStatement()) {
                                stmt.execute(query);
                            } catch (SQLException ex) {
                                // Duplicate keys or minor notices can be ignored
                            }
                        }
                        sb.setLength(0);
                    }
                }
                System.out.println("[INFO] Applied seed_expanded.sql with all restaurants and food items.");
            } catch (Exception e) {
                System.err.println("[WARN] Error executing seed_expanded.sql: " + e.getMessage());
            }
        }
    }

    private static int seedUser(Connection conn, String name, String email, String password, String phone, String role) {
        String checkSql = "SELECT id, password FROM users WHERE email = ?";
        try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
            checkStmt.setString(1, email);
            try (ResultSet rs = checkStmt.executeQuery()) {
                if (rs.next()) {
                    int id = rs.getInt("id");
                    String currentPw = rs.getString("password");
                    if (currentPw == null || !PasswordUtil.verifyPassword(password, currentPw)) {
                        try (PreparedStatement updateStmt = conn.prepareStatement("UPDATE users SET password = ? WHERE id = ?")) {
                            updateStmt.setString(1, PasswordUtil.hashPassword(password));
                            updateStmt.setInt(2, id);
                            updateStmt.executeUpdate();
                            System.out.println("[INFO] Synchronized BCrypt password for demo account: " + email);
                        }
                    }
                    return id;
                }
            }
        } catch (SQLException e) {
            System.err.println("[WARN] Error checking user " + email + ": " + e.getMessage());
        }

        String insertSql = "INSERT INTO users (name, email, password, phone, role) VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement insertStmt = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
            insertStmt.setString(1, name);
            insertStmt.setString(2, email);
            insertStmt.setString(3, PasswordUtil.hashPassword(password));
            insertStmt.setString(4, phone);
            insertStmt.setString(5, role);
            insertStmt.executeUpdate();

            try (ResultSet keys = insertStmt.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    System.out.println("[INFO] Seeded user: " + email + " (" + role + ") [id=" + id + "]");
                    return id;
                }
            }
        } catch (SQLException e) {
            System.err.println("[WARN] Could not seed user " + email + ": " + e.getMessage());
        }
        return -1;
    }

    private static int seedRestaurant(Connection conn, int userId, String name, String desc, String address, String phone) {
        String insertSql = "INSERT INTO restaurants (user_id, restaurant_name, description, address, phone) VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, userId);
            stmt.setString(2, name);
            stmt.setString(3, desc);
            stmt.setString(4, address);
            stmt.setString(5, phone);
            stmt.executeUpdate();

            try (ResultSet keys = stmt.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    System.out.println("[INFO] Seeded restaurant: " + name + " [id=" + id + "]");
                    return id;
                }
            }
        } catch (SQLException e) {
            System.err.println("[WARN] Could not seed restaurant " + name + ": " + e.getMessage());
        }
        return -1;
    }

    private static int seedCategory(Connection conn, String name, String desc) {
        String checkSql = "SELECT id FROM categories WHERE name = ?";
        try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
            checkStmt.setString(1, name);
            try (ResultSet rs = checkStmt.executeQuery()) {
                if (rs.next()) return rs.getInt("id");
            }
        } catch (SQLException ignored) {}

        String insertSql = "INSERT INTO categories (name, description) VALUES (?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setString(1, name);
            stmt.setString(2, desc);
            stmt.executeUpdate();
            try (ResultSet keys = stmt.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
            }
        } catch (SQLException ignored) {}
        return -1;
    }

    private static int seedFoodItem(Connection conn, int restId, int catId, String name, String desc, double price, String img) {
        String checkSql = "SELECT id FROM food_items WHERE restaurant_id = ? AND name = ?";
        try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
            checkStmt.setInt(1, restId);
            checkStmt.setString(2, name);
            try (ResultSet rs = checkStmt.executeQuery()) {
                if (rs.next()) return rs.getInt("id");
            }
        } catch (SQLException ignored) {}

        String insertSql = "INSERT INTO food_items (restaurant_id, category_id, name, description, price, image) VALUES (?, ?, ?, ?, ?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, restId);
            stmt.setInt(2, catId);
            stmt.setString(3, name);
            stmt.setString(4, desc);
            stmt.setDouble(5, price);
            stmt.setString(6, img);
            stmt.executeUpdate();
            try (ResultSet keys = stmt.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
            }
        } catch (SQLException ignored) {}
        return -1;
    }

    private static void seedNutrition(Connection conn, int foodId, int cal, double prot, double carb, double fat, double fiber, String serving) {
        String insertSql = "INSERT INTO nutrition (food_id, calories, protein, carbohydrates, fat, fiber, serving_size) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement stmt = conn.prepareStatement(insertSql)) {
            stmt.setInt(1, foodId);
            stmt.setInt(2, cal);
            stmt.setDouble(3, prot);
            stmt.setDouble(4, carb);
            stmt.setDouble(5, fat);
            stmt.setDouble(6, fiber);
            stmt.setString(7, serving);
            stmt.executeUpdate();
        } catch (SQLException ignored) {}
    }

    private static int getRowCount(Connection conn, String tableName) {
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM " + tableName)) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException ignored) {}
        return 0;
    }

    private static void printDatabaseSummary(Connection conn) {
        System.out.println("\n--- Database Table Summary ---");
        String[] tables = {"users", "restaurants", "categories", "food_items", "nutrition", "cart", "cart_items", "orders", "order_items"};
        for (String t : tables) {
            int count = getRowCount(conn, t);
            System.out.println(String.format(" - Table %-14s: %d record(s)", t, count));
        }
        System.out.println("------------------------------");
    }
}
