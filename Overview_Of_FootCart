# FoodCart — Comprehensive Project Overview & Architecture Guide

Welcome to the **FoodCart** platform documentation. This document provides a complete, clear, and comprehensive overview of the entire system architecture, multi-user role portals, database schema, frontend UI/UX design system, and operational flows.

---

## 1. Executive Summary

**FoodCart** is a modern, high-performance, full-stack food delivery web application built following the industry-standard **Model-View-Controller (MVC)** architectural pattern. 

The application offers an end-to-end food ordering ecosystem connecting three distinct stakeholder groups:
1. **Hungry Customers (Clients)** who discover curated partner kitchens, browse gourmet dishes, filter by dietary preference, price range, and delivery neighborhood, place orders, and track deliveries in real time.
2. **Restaurant Kitchen Partners** who manage their live culinary menus, dish availability, nutrition details, pricing, and process incoming customer orders.
3. **Super Administrators** who monitor platform-wide transactions, manage partner kitchen approvals, track marketplace Gross Merchandise Value (GMV), and inspect database diagnostics.

---

## 2. Technology Stack & Constraints

The system is built strictly with robust, enterprise-grade core web technologies without bloated frontend frameworks:

| Layer | Technology | Description |
| :--- | :--- | :--- |
| **Backend Language** | **Java (JDK 21)** | Object-oriented core business logic, DAOs, and service implementations |
| **Servlet Engine** | **Jakarta EE / Servlets 6.0** | HTTP request/response routing, filters, authentication, and session handling |
| **View Layer** | **JSP (JavaServer Pages)** | Dynamic server-side page rendering with JSTL expressions and zero hardcoded HTML |
| **Database** | **MySQL 8.0** | Relational database (`foodcart_db`) with foreign key constraints and transactional integrity |
| **Security** | **BCrypt** | Salted cryptographic password hashing via `PasswordUtil` |
| **Frontend Styling** | **Pure Vanilla CSS3** | Custom CSS design tokens, Flexbox, Grid, micro-animations, glassmorphism |
| **Frontend Logic** | **Vanilla JavaScript (ES6+)** | Instant client-side search synchronization, multi-filter engine, and modal popups |
| **Build & Packaging** | **Apache Maven** | Dependency management and `.war` artifact packaging |
| **Application Server** | **Apache Tomcat 10.1.x** | Enterprise web server hosting the deployed servlet application |

> [!NOTE]
> **Zero Frontend Framework Overhead**: Strictly **NO** React, Angular, Vue, Tailwind CSS, or Bootstrap are used. All presentation is powered by clean, high-performance Vanilla CSS and JavaScript.

---

## 3. UI/UX & Design System

The presentation layer is designed to deliver a modern, premium food-delivery aesthetic inspired by world-class culinary platforms:

### A. Color Palette
- **Primary CTA / Accent Orange (`#FF6B2C` & `#FF7A18`)**: Main buttons, interactive hover states, active category pills, and promotional badges.
- **Dark Navy (`#111827`)**: Sticky navigation header, Map View button, and high-emphasis controls.
- **Deep Navy (`#0B1220`)**: Rich hero section background gradient.
- **Light Cream Background (`#FFF9F5`)**: Soft, culinary-grade background for restaurant and dish feeds.
- **Success Green (`#16B364`)**: Green rating badges (`4.8 ★`), pure-vegetarian indicators, and active system pills.
- **Typography**: Modern typography utilizing Google Fonts (`Poppins`, `Inter`, and cursive `Caveat`).

### B. Core Storefront Components
1. **Interactive Location Selector**: Dropdown in the header allowing delivery zone selection across Bangalore (Indiranagar, Koramangala, Whitefield, HSR Layout, MG Road) that filters both kitchens and dishes with real-time feedback.
2. **Multi-Condition Search & Filter Engine**: 
   - Instant search across dishes, descriptions, and restaurant names.
   - Dynamic category pills (*Main Course*, *Appetizers*, *Desserts*, *Biryani*, *Burgers*, *Pizzas*, *Sushi*, *Tacos*, *Beverages*).
   - Dietary toggle (*Veg Only* filter).
   - **Working Pricing Filtration**: Ranges for *Under $10*, *$10–$20*, and *Above $20*.
   - Sorting by *Recommended*, *Price: Low to High*, *Price: High to Low*, *Rating: High to Low*, and *Alphabetical: A–Z*.
3. **Interactive Map View Modal**: Visual Bangalore district map displaying all 6 partner kitchens with live delivery geofences and instant menu inspection links.
4. **Partner Restaurant Cards**: 3-column cards with image hover zoom, offer tags (*30% OFF UP TO ₹85*), delivery time chips (*🕒 20–30 mins*), heart favorite buttons, and green rating chips.

---

## 4. Multi-User Architecture (3 Roles)

FoodCart provides specialized portals tailored to each user type:

```
                          ┌──────────────────────────┐
                          │   FoodCart Entry Point   │
                          │   http://localhost:8080/ │
                          └─────────────┬────────────┘
                                        │
                         ┌──────────────┴──────────────┐
                         ▼                             ▼
                 [Public Storefront]             [Login Portal]
                 (Browse & Search)               (Role Selector)
                                                       │
         ┌─────────────────────────────┬───────────────┴─────────────────────────────┐
         ▼                             ▼                                             ▼
  👤 [Customer Hub]            🍳 [Kitchen Hub]                              🛡️ [Super Admin]
  (/customer/dashboard.jsp)    (/restaurant/dashboard.jsp)                   (/admin/dashboard.jsp)
   • Live Order Stepper         • Active Kitchen Toggle                       • Platform Metrics & GMV
   • Real Cart Subtotal         • Menu Catalog & Stock                        • Partner Kitchen Audit
   • Order History & Invoice    • Real-Time Incoming Orders                   • Global Transaction Ledger
   • FoodCoins Rewards          • Kitchen Branding Settings                   • Database Health Diagnostics
```

### 1. Client / Customer Portal
- **Dashboard URL**: `http://localhost:8080/foodcart/customer/dashboard.jsp`
- **Capabilities**:
  - Browse 6 partner kitchens and 32 gourmet dishes.
  - Add items to cart with real-time badge updates.
  - Seamless checkout with shipping address and contact verification.
  - **Live Order Tracking Stepper**: Visual 5-step delivery pipeline:
    $$\text{Placed} \longrightarrow \text{Confirmed} \longrightarrow \text{In Kitchen} \longrightarrow \text{On The Way} \longrightarrow \text{Delivered}$$
  - **Rewards**: Earn FoodCoins on every placed order.
  - **Order History**: Download and review previous orders and receipts.

### 2. Restaurant Partner Portal
- **Dashboard URL**: `http://localhost:8080/foodcart/restaurant/dashboard.jsp`
- **Capabilities**:
  - Live kitchen status monitor (`Active & Receiving Orders`).
  - **Kitchen Analytics**: View live counts of Catalog Dishes, Active Dishes, Total Orders, and Gross Culinary Sales.
  - **Menu Management**:
    - Add new food items with price, description, high-res photo, and nutrition breakdown (calories, protein, fats).
    - Toggle dishes as in-stock or sold-out with 1 click.
  - **Order Processing Queue**: Real-time table of incoming orders with customer contact numbers, delivery addresses, and status badges.
  - **Profile Management**: Update kitchen name, banner image, address, and phone.

### 3. Super Admin Command Center
- **Dashboard URL**: `http://localhost:8080/foodcart/admin/dashboard.jsp`
- **Capabilities**:
  - **Platform Governance**: Overview of all partner kitchens, global dishes, orders placed, and marketplace GMV ($).
  - **Kitchen Monitoring**: Inspect active kitchens, addresses, owner contacts, and menus.
  - **Global Orders Ledger**: Audit every customer order placed across the entire platform.
  - **System Diagnostics**: Built-in connection tester at `/test-db` checking pool health and SQL response latency.

---

## 5. Pre-Configured Demo Credentials

For rapid testing and grading, the login page ([`login.jsp`](file:///c:/Users/mrpas/Desktop/FoodCart/src/main/webapp/login.jsp)) includes **⚡ 1-Click Fast Login buttons** that automatically populate credentials for each role:

| Role | Email Address | Password | Default Landing Page |
| :--- | :--- | :--- | :--- |
| 👤 **Customer** | `customer@example.com` | `customer123` | `/customer/dashboard.jsp` |
| 🍳 **Restaurant Owner** | `owner@spicehub.com` | `owner123` | `/restaurant/dashboard.jsp` |
| 🛡️ **Super Admin** | `admin@foodcart.com` | `admin123` | `/admin/dashboard.jsp` |

*Note: All 6 seeded partner kitchens (`owner.bella@foodcart.com`, `owner.tokyo@foodcart.com`, `owner.burger@foodcart.com`, `owner.tacos@foodcart.com`, `owner.bakery@foodcart.com`) can also be accessed using password `owner123`.*

---

## 6. Database Architecture (`foodcart_db`)

The database consists of 8 interconnected tables with enforced foreign key relationships:

```mermaid
erDiagram
    USERS ||--o{ RESTAURANTS : owns
    USERS ||--o{ ORDERS : places
    USERS ||--o| CART : has
    RESTAURANTS ||--o{ FOOD_ITEMS : serves
    RESTAURANTS ||--o{ ORDERS : fulfills
    CATEGORIES ||--o{ FOOD_ITEMS : classifies
    FOOD_ITEMS ||--o| NUTRITION : specifies
    FOOD_ITEMS ||--o{ CART_ITEMS : contains
    CART ||--o{ CART_ITEMS : holds
    ORDERS ||--o{ ORDER_ITEMS : contains
    FOOD_ITEMS ||--o{ ORDER_ITEMS : ordered_in
```

### Table Breakdown:
1. `users`: Stores user credentials with BCrypt passwords, phone, and role (`CUSTOMER`, `RESTAURANT`, `ADMIN`).
2. `restaurants`: Partner kitchen profiles, user foreign key, address, cover image, and status.
3. `categories`: Culinary categories (*Main Course*, *Biryani*, *Burgers*, *Pizzas*, *Sushi*, etc.).
4. `food_items`: Dish catalog items with pricing, restaurant link, category link, image, and availability flag.
5. `nutrition`: Per-dish nutritional facts (calories, protein, carbs, fat, fiber).
6. `cart` & `cart_items`: User persistent shopping carts and item quantities.
7. `orders` & `order_items`: Order transactions, status steps, delivery destinations, and line items.

---

## 7. Project File & Directory Structure

```
FoodCart/
├── pom.xml                               # Maven project configuration & dependencies
├── src/
│   ├── main/
│   │   ├── java/com/foodcart/
│   │   │   ├── controller/               # Jakarta Servlets (Home, Login, Cart, Food, Order, etc.)
│   │   │   ├── dao/                      # Data Access Object interfaces
│   │   │   │   └── impl/                 # JDBC DAO implementations (User, Restaurant, Food, Order, Cart)
│   │   │   ├── filter/                   # Security Filters (AuthenticationFilter, AuthorizationFilter)
│   │   │   ├── model/                    # Domain POJO entities (User, Restaurant, FoodItem, Order, Cart)
│   │   │   │   └── enums/                # Enums (UserRole, OrderStatus)
│   │   │   ├── service/                  # Business Logic layer interfaces
│   │   │   │   └── impl/                 # Service implementations
│   │   │   └── util/                     # Utilities (DBConnection, PasswordUtil, DatabaseInitializer)
│   │   ├── resources/
│   │   │   ├── db.properties             # Database connection configuration
│   │   │   └── database/
│   │   │       ├── schema.sql            # Table DDL definitions
│   │   │       └── seed_expanded.sql     # Seed data for restaurants, dishes & nutrition
│   │   └── webapp/
│   │       ├── index.jsp                 # Premium Storefront with filters, map modal & search
│   │       ├── login.jsp                 # Multi-role login portal with 1-click test buttons
│   │       ├── register.jsp              # Customer & Partner onboarding registration
│   │       ├── admin/
│   │       │   └── dashboard.jsp         # Super Admin Command Center & Transaction Ledger
│   │       ├── customer/
│   │       │   ├── dashboard.jsp         # Customer Hub with live order stepper & metrics
│   │       │   ├── cart.jsp              # Shopping cart & quantity editor
│   │       │   ├── checkout.jsp          # Shipping verification & order confirmation
│   │       │   ├── orders.jsp            # Order history listing
│   │       │   └── order-details.jsp     # Invoice & detailed item breakdown
│   │       ├── restaurant/
│   │       │   ├── dashboard.jsp         # Kitchen Hub with live order queue & metrics
│   │       │   ├── profile.jsp           # Restaurant branding & address settings
│   │       │   └── food/                 # Dish management (list.jsp, add.jsp, edit.jsp)
│   │       ├── css/
│   │       │   └── foodcart.css          # Core CSS design system & responsive rules
│   │       └── js/
│   │           └── theme.js              # Theme manager & frontend helpers
```

---

## 8. Verification & How to Run

### Step 1: Database Setup
Make sure MySQL is running on port 3306. Run the database initializer to verify tables and seed initial records:
```powershell
mvn compile
java -cp "target/classes;target/dependency/*" com.foodcart.util.DatabaseInitializer
```

### Step 2: Build & Package Web Application
```powershell
mvn clean package -DskipTests
```

### Step 3: Run on Apache Tomcat
Deploy the generated `foodcart.war` or exploded folder `target/foodcart` to Tomcat's `webapps/` directory and start Tomcat:
```powershell
catalina.bat run
```

### Step 4: Access Live Endpoints
- **Public Feed**: [`http://localhost:8080/foodcart/`](http://localhost:8080/foodcart/)
- **Login Portal**: [`http://localhost:8080/foodcart/login.jsp`](http://localhost:8080/foodcart/login.jsp)
- **Customer Hub**: [`http://localhost:8080/foodcart/customer/dashboard.jsp`](http://localhost:8080/foodcart/customer/dashboard.jsp)
- **Kitchen Hub**: [`http://localhost:8080/foodcart/restaurant/dashboard.jsp`](http://localhost:8080/foodcart/restaurant/dashboard.jsp)
- **Admin Hub**: [`http://localhost:8080/foodcart/admin/dashboard.jsp`](http://localhost:8080/foodcart/admin/dashboard.jsp)
- **Database Health**: [`http://localhost:8080/foodcart/test-db`](http://localhost:8080/foodcart/test-db)

---
*Documentation compiled for the FoodCart Platform.*
