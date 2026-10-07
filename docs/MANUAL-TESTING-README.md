# FoodCart - Comprehensive Manual Testing Guide & Project Verification

## 🌐 Project Link

> 🔗 **Active Web Application URL:** [http://localhost:8080/foodcart/](http://localhost:8080/foodcart/)

*(Tomcat is currently active and serving the application on port **8080**)*

---

### ⚠️ Critical Note on Opening the Project
- **Always use `http://localhost:8080/foodcart/` in your browser.**
- **Do NOT double-click `.jsp` files or open `file:///C:/Users/.../login.jsp` in Chrome.**
  - **Reason**: JSP files contain server-side Java code (`<% ... %>`, Jakarta tags, JDBC calls) which can **only** be compiled and executed by Apache Tomcat. Opening them directly with `file://` causes the browser to treat them as raw text files instead of executing the backend application.

---

## 📋 System Prerequisites & Status

| Component | Configured / Installed Version | Status |
| :--- | :--- | :--- |
| **Java Platform** | JDK 21 LTS (`jdk-21.0.10`) | ✅ Verified |
| **Servlet Container** | Apache Tomcat 10.1.59 (Port 8080) | ✅ Active & Running |
| **Database** | MySQL 8.0 (`foodcart_db` on port 3306) | ✅ Connected & Seeded |
| **Build Tool** | Apache Maven 3.9.16 | ✅ Clean Build Success |
| **Security** | BCrypt 12-round salted hashing & Jakarta Filters | ✅ Active |

---

## 👥 Pre-Configured Demo Accounts

All credentials have been seeded into MySQL with BCrypt hashed passwords:

| Role | Email | Password | Landing Page |
| :--- | :--- | :--- | :--- |
| **Customer** | `customer@example.com` | `customer123` | `/customer/dashboard.jsp` |
| **Restaurant Owner** | `owner@spicehub.com` | `owner123` | `/restaurant/dashboard.jsp` |
| **System Admin** | `admin@foodcart.com` | `admin123` | `/admin/dashboard.jsp` |

---

## 🧪 Step-by-Step Manual Testing Test Cases

### Test Case 1: Diagnostics & Database Connectivity
* **Goal:** Verify that the Jakarta Servlets, JDBC Driver, and MySQL server communicate without errors.
* **Steps:**
  1. Open browser to [http://localhost:8080/foodcart/test-db](http://localhost:8080/foodcart/test-db).
     * **Expected:** Displays green **`SUCCESS`** message: *"Successfully connected to MySQL Database: foodcart_db"*.
  2. Open browser to [http://localhost:8080/foodcart/test-arch](http://localhost:8080/foodcart/test-arch).
     * **Expected:** Displays green **`SUCCESS`** message: *"Service and DAO layer working. Found 5 food items"*.

---

### Test Case 2: Discover & Browse Menu (Public Home Page)
* **Goal:** Verify catalog retrieval from the database, search filtering, and responsive UI.
* **Steps:**
  1. Open browser to [http://localhost:8080/foodcart/](http://localhost:8080/foodcart/).
  2. Observe featured delivery restaurants (*"Spice Hub"*) loaded dynamically from `restaurants` table.
  3. Observe dishes with nutritional labels (*Calories, Protein, Carbs*) loaded from `food_items` and `nutrition` tables.
  4. Type `"Biryani"` in the search bar.
     * **Expected:** The dish list dynamically filters to display *"Hyderabadi Dum Biryani"*.
  5. Click the **"Veg Only"** filter button.
     * **Expected:** Only pure-vegetarian items (*Paneer Butter Masala*, *Vegetable Samosa*, *Gulab Jamun*) remain visible.
  6. Click **"All"** to reset the filter.

---

### Test Case 3: Customer Registration (New User)
* **Goal:** Validate user registration with input validation and duplicate prevention.
* **Steps:**
  1. Navigate to [http://localhost:8080/foodcart/register.jsp](http://localhost:8080/foodcart/register.jsp).
  2. Enter details:
     * **Full Name:** `Alex Tester`
     * **Email:** `alex.test@foodcart.com`
     * **Phone:** `9876543210`
     * **Password:** `password123`
     * **Confirm Password:** `password123`
     * **Role:** `Food Customer`
  3. Click **"Create Account"**.
     * **Expected:** Redirected to `/login?success=Registration successful. Please login.` with a green success banner.

---

### Test Case 4: Customer Login & Session Management
* **Goal:** Verify authentication, session creation, and role-based redirection.
* **Steps:**
  1. Navigate to [http://localhost:8080/foodcart/login.jsp](http://localhost:8080/login.jsp).
  2. Enter:
     * **Email:** `customer@example.com`
     * **Password:** `customer123`
  3. Click **"Continue"**.
     * **Expected:** Redirected to [http://localhost:8080/foodcart/customer/dashboard.jsp](http://localhost:8080/foodcart/customer/dashboard.jsp).
     * **Expected:** Displays greeting with user's name (*"Demo Customer"*), role pill (*"CUSTOMER"*), and quick action cards.

---

### Test Case 5: Shopping Cart Operations
* **Goal:** Test adding, incrementing, decrementing, and clearing cart items.
* **Steps:**
  1. Click **"Order Food"** or navigate back to the home page [http://localhost:8080/foodcart/](http://localhost:8080/foodcart/).
  2. On **Chicken Tikka Masala**, click **"ADD +"**.
     * **Expected:** Redirects to `/customer/cart` with success message: *"Added to cart."*
  3. On **Vegetable Samosa**, click **"ADD +"** from the home page.
  4. In the cart view [http://localhost:8080/foodcart/customer/cart](http://localhost:8080/foodcart/customer/cart):
     * Click **`+`** next to Chicken Tikka Masala -> Quantity increments to `2` and subtotal updates automatically.
     * Click **`-`** next to Chicken Tikka Masala -> Quantity decrements to `1`.
     * Update quantity input manually (e.g., enter `3` and click **"Set"**).
     * Observe the Cart Summary sidebar updating Subtotal and Total values correctly.

---

### Test Case 6: Checkout & Order Placement
* **Goal:** Verify address capture, order placement transaction, and cart clearing.
* **Steps:**
  1. From the cart page, click **"Proceed to Checkout"** (or open [http://localhost:8080/foodcart/customer/checkout](http://localhost:8080/foodcart/customer/checkout)).
  2. In the checkout form, enter:
     * **Delivery Address:** `Flat 402, Lotus Towers, MG Road`
     * **City:** `New Delhi`
     * **State:** `Delhi`
     * **Pincode:** `110001`
     * **Phone:** `9876543210`
  3. Click **"Place Order"**.
     * **Expected:** Redirected to [http://localhost:8080/foodcart/customer/order-confirmation.jsp](http://localhost:8080/foodcart/customer/order-confirmation.jsp).
     * **Expected:** Displays:
       - *"Order Placed Successfully! 🎉"*
       - Generated Order ID (e.g. `#1`, `#2`)
       - Total Amount
       - Status: `PLACED`
       - Delivery address and phone number

---

### Test Case 7: Order History & Details Tracking
* **Goal:** Verify that past orders persist in MySQL and can be reviewed in detail.
* **Steps:**
  1. On the confirmation page, click **"View Order Details"** (or open [http://localhost:8080/foodcart/customer/orders](http://localhost:8080/foodcart/customer/orders)).
  2. Observe the list of orders with Order ID, Restaurant name, Date, Total, Status, and Action.
  3. Click **"View"** on any order.
     * **Expected:** Opens `/customer/order-details?id=...` showing individual items, item quantity, individual prices, subtotal, and full delivery information.

---

### Test Case 8: Restaurant Partner Portal
* **Goal:** Test restaurant owner access to catalog management.
* **Steps:**
  1. Click **"Logout"** in the top navigation bar.
  2. Navigate to [http://localhost:8080/foodcart/login.jsp](http://localhost:8080/foodcart/login.jsp).
  3. Log in with:
     * **Email:** `owner@spicehub.com`
     * **Password:** `owner123`
  4. **Expected:** Redirected to [http://localhost:8080/foodcart/restaurant/dashboard.jsp](http://localhost:8080/foodcart/restaurant/dashboard.jsp).
  5. Click **"Food Items"** or navigate to [http://localhost:8080/foodcart/restaurant/food](http://localhost:8080/foodcart/restaurant/food).
     * **Expected:** Table listing all current dishes for Spice Hub with Price, Category, and Availability toggle.
  6. Click **"+ Add New Food Item"** (`/restaurant/food/add`).
     * Form allows creating a new dish with name, price, category, and nutritional profile.

---

### Test Case 9: System Admin Portal
* **Goal:** Verify administrator authorization and dashboard access.
* **Steps:**
  1. Log out, then log in with:
     * **Email:** `admin@foodcart.com`
     * **Password:** `admin123`
  2. **Expected:** Redirected to [http://localhost:8080/foodcart/admin/dashboard.jsp](http://localhost:8080/foodcart/admin/dashboard.jsp).
  3. **Expected:** Displays admin management overview.

---

### Test Case 10: Security & Access Control Verification
* **Goal:** Verify Jakarta filter restrictions (`AuthenticationFilter` and `AuthorizationFilter`).
* **Steps:**
  1. Open a new Incognito / Private browsing window (no session cookies).
  2. Attempt to directly access: [http://localhost:8080/foodcart/customer/cart](http://localhost:8080/foodcart/customer/cart).
     * **Expected:** Automatically blocked and redirected to `/login.jsp?error=Please log in to access this page.`
  3. Log in as a `CUSTOMER` (`customer@example.com`).
  4. In the address bar, attempt to navigate to: [http://localhost:8080/foodcart/admin/dashboard.jsp](http://localhost:8080/foodcart/admin/dashboard.jsp).
     * **Expected:** Access denied, redirected to `/error/403.jsp` (403 Forbidden).

---

## 🗄️ Database Table Structure & Verification

To verify the database directly via MySQL command line:
```sql
USE foodcart_db;
SHOW TABLES;
-- View sample records:
SELECT id, name, email, role FROM users;
SELECT id, restaurant_name, phone FROM restaurants;
SELECT id, name, price, available FROM food_items;
SELECT id, user_id, total_amount, status, created_at FROM orders;
SELECT * FROM order_items;
```

---

## 🛠️ Server Management Quick Reference

### If Tomcat needs to be restarted:
```powershell
# In PowerShell:
$env:CATALINA_HOME = "C:\Program Files\apache-tomcat-10.1.59"
$env:JAVA_HOME = "C:\Program Files\Java\jdk-21.0.10"
& "$env:CATALINA_HOME\bin\catalina.bat" run
```

### To rebuild the WAR file:
```powershell
cd C:\Users\mrpas\Desktop\FoodCart
mvn clean compile package
Copy-Item "target\foodcart.war" "C:\Program Files\apache-tomcat-10.1.59\webapps\foodcart.war" -Force
```
