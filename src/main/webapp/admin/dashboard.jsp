<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.foodcart.dao.impl.UserDAOImpl" %>
<%@ page import="com.foodcart.dao.impl.RestaurantDAOImpl" %>
<%@ page import="com.foodcart.dao.impl.FoodItemDAOImpl" %>
<%@ page import="com.foodcart.dao.impl.OrderDAOImpl" %>
<%@ page import="com.foodcart.model.User" %>
<%@ page import="com.foodcart.model.Restaurant" %>
<%@ page import="com.foodcart.model.FoodItem" %>
<%@ page import="com.foodcart.model.Order" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.math.BigDecimal" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String role = (String) session.getAttribute("role");

    if (userId == null || !"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    UserDAOImpl userDAO = new UserDAOImpl();
    RestaurantDAOImpl restaurantDAO = new RestaurantDAOImpl();
    FoodItemDAOImpl foodItemDAO = new FoodItemDAOImpl();
    OrderDAOImpl orderDAO = new OrderDAOImpl();

    List<Restaurant> restaurants = restaurantDAO.findAll();
    List<FoodItem> foodItems = foodItemDAO.findAll();

    Map<Integer, String> restNameMap = new HashMap<>();
    if (restaurants != null) {
        for (Restaurant r : restaurants) {
            restNameMap.put(r.getId(), r.getRestaurantName());
        }
    }

    // Platform-wide order statistics
    // Find all orders by querying orderDAO
    // Let's accumulate totals
    int totalKitchens = restaurants != null ? restaurants.size() : 0;
    int totalCatalogDishes = foodItems != null ? foodItems.size() : 0;
    
    // Collect all orders across restaurants
    List<Order> allOrders = new java.util.ArrayList<>();
    BigDecimal totalPlatformGMV = BigDecimal.ZERO;
    if (restaurants != null) {
        for (Restaurant r : restaurants) {
            List<Order> rOrders = orderDAO.findByRestaurantId(r.getId());
            if (rOrders != null) {
                for (Order o : rOrders) {
                    allOrders.add(o);
                    if (o.getTotalAmount() != null && !"CANCELLED".equalsIgnoreCase(o.getStatus())) {
                        totalPlatformGMV = totalPlatformGMV.add(o.getTotalAmount());
                    }
                }
            }
        }
    }
    allOrders.sort((a, b) -> Integer.compare(b.getId(), a.getId()));
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Super Admin Control Center — FoodCart</title>
    <!-- Immediate theme setter -->
    <script>
        (function() {
            var theme = localStorage.getItem('foodcart_theme') || 'light';
            if (theme === 'dark') {
                document.documentElement.setAttribute('data-theme', 'dark');
            }
        })();
    </script>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/foodcart.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
</head>
<body>

    <!-- TOP FLOATING NAVBAR -->
    <header class="fc-header">
        <div class="fc-header-inner">
            <a href="${pageContext.request.contextPath}/" class="fc-logo">
                <div class="fc-logo-badge">
                    <i class="fa-solid fa-shield-halved"></i>
                </div>
                <span>Food<span class="fc-logo-text">Cart</span> <small style="font-size: 13px; color: #9CA3AF; font-weight: 500;">Command Center</small></span>
            </a>

            <div class="fc-nav-actions">
                <a href="${pageContext.request.contextPath}/" class="fc-btn fc-btn-ghost">
                    <i class="fa-solid fa-store"></i> Live Store
                </a>
                <a href="${pageContext.request.contextPath}/test-db" class="fc-btn fc-btn-ghost">
                    <i class="fa-solid fa-database"></i> DB Health
                </a>
                <form action="${pageContext.request.contextPath}/logout" method="POST" style="margin:0;">
                    <button type="submit" class="fc-btn fc-btn-ghost" style="cursor: pointer;" title="Log out">
                        <i class="fa-solid fa-arrow-right-from-bracket"></i> Logout
                    </button>
                </form>
            </div>
        </div>
    </header>

    <div class="fc-main-container" style="max-width: 1200px; padding-top: 24px;">
        
        <!-- ADMIN OVERVIEW HEADER -->
        <div style="background: var(--white); border-radius: var(--radius-xl); padding: 32px; box-shadow: var(--shadow-sm); border: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; margin-bottom: 28px; flex-wrap: wrap; gap: 20px;">
            <div style="display: flex; align-items: center; gap: 20px;">
                <div style="width: 72px; height: 72px; border-radius: var(--radius-lg); background: linear-gradient(135deg, #111827 0%, #1F2937 100%); color: var(--primary); display: flex; align-items: center; justify-content: center; font-size: 30px; box-shadow: 0 4px 14px rgba(0,0,0,0.15);">
                    <i class="fa-solid fa-sliders"></i>
                </div>
                <div>
                    <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 4px;">
                        <h1 style="font-size: 26px; font-weight: 800; color: var(--text); letter-spacing: -0.5px; margin: 0;">
                            Platform Executive Administration
                        </h1>
                        <span style="background: #EFF6FF; color: #1E40AF; font-size: 11.5px; font-weight: 800; padding: 3px 10px; border-radius: var(--radius-full); display: inline-flex; align-items: center; gap: 5px;">
                            <span style="width: 7px; height: 7px; border-radius: 50%; background: #3B82F6;"></span> Super Admin Access
                        </span>
                    </div>
                    <p style="font-size: 14px; color: var(--muted); margin: 0;">
                        Logged in as: <strong><%= userName %></strong> • Full Platform Governance, Analytics & Partner Monitoring
                    </p>
                </div>
            </div>

            <div style="display: flex; gap: 12px;">
                <span style="background: #ECFDF5; color: #065F46; padding: 8px 16px; border-radius: var(--radius-full); font-size: 13px; font-weight: 700; display: inline-flex; align-items: center; gap: 8px;">
                    <i class="fa-solid fa-circle-check"></i> System All Operational
                </span>
            </div>
        </div>

        <!-- PLATFORM CORE METRICS -->
        <div class="fc-metrics-grid">
            <div class="fc-metric-card">
                <div class="fc-metric-icon" style="background: #FFF0E8; color: var(--primary);">
                    <i class="fa-solid fa-store"></i>
                </div>
                <div class="fc-metric-content">
                    <h4><%= totalKitchens %></h4>
                    <p>Partner Kitchens</p>
                </div>
            </div>

            <div class="fc-metric-card">
                <div class="fc-metric-icon" style="background: #EFF6FF; color: #2563EB;">
                    <i class="fa-solid fa-utensils"></i>
                </div>
                <div class="fc-metric-content">
                    <h4><%= totalCatalogDishes %></h4>
                    <p>Global Menu Items</p>
                </div>
            </div>

            <div class="fc-metric-card">
                <div class="fc-metric-icon" style="background: #FEF3C7; color: #D97706;">
                    <i class="fa-solid fa-receipt"></i>
                </div>
                <div class="fc-metric-content">
                    <h4><%= allOrders.size() %></h4>
                    <p>Platform Orders Placed</p>
                </div>
            </div>

            <div class="fc-metric-card">
                <div class="fc-metric-icon" style="background: #ECFDF5; color: #059669;">
                    <i class="fa-solid fa-chart-line"></i>
                </div>
                <div class="fc-metric-content">
                    <h4>₹<%= totalPlatformGMV %></h4>
                    <p>Gross Marketplace GMV</p>
                </div>
            </div>
        </div>

        <!-- PARTNER RESTAURANTS MONITORING -->
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px;">
            <h3 class="fc-section-title" style="font-size: 20px;">Registered Partner Kitchens</h3>
            <span style="font-size: 13px; color: var(--muted);"><%= totalKitchens %> Active Kitchens</span>
        </div>

        <div class="fc-table-wrap" style="margin-bottom: 36px;">
            <table class="fc-table">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Restaurant Name</th>
                        <th>Delivery Zone / Address</th>
                        <th>Contact Phone</th>
                        <th>Kitchen Status</th>
                        <th style="text-align: right;">Action</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (restaurants != null && !restaurants.isEmpty()) { 
                        for (Restaurant r : restaurants) {
                    %>
                        <tr>
                            <td><strong>#<%= r.getId() %></strong></td>
                            <td>
                                <strong style="color: var(--text);"><%= r.getRestaurantName() %></strong>
                            </td>
                            <td><span style="color: var(--muted);"><%= r.getAddress() != null ? r.getAddress() : "Bangalore Central" %></span></td>
                            <td><%= r.getPhone() != null ? r.getPhone() : "N/A" %></td>
                            <td>
                                <span class="fc-status-pill status-delivered">
                                    ● ACTIVE
                                </span>
                            </td>
                            <td style="text-align: right;">
                                <a href="${pageContext.request.contextPath}/?search=<%= java.net.URLEncoder.encode(r.getRestaurantName(), "UTF-8") %>" class="fc-btn fc-btn-ghost" style="padding: 5px 12px; font-size: 12px; border: 1px solid var(--border);">
                                    Inspect Menu
                                </a>
                            </td>
                        </tr>
                    <%  }
                       } %>
                </tbody>
            </table>
        </div>

        <!-- RECENT PLATFORM-WIDE ORDERS AUDIT LOG -->
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px;">
            <h3 class="fc-section-title" style="font-size: 20px;">Global Orders & Transaction Log</h3>
            <span style="font-size: 13px; color: var(--muted);">Real-time platform ledger</span>
        </div>

        <div class="fc-table-wrap">
            <table class="fc-table">
                <thead>
                    <tr>
                        <th>Order ID</th>
                        <th>Kitchen Destination</th>
                        <th>Customer Phone</th>
                        <th>Delivery Address</th>
                        <th>Amount</th>
                        <th>Status</th>
                        <th>Timestamp</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (!allOrders.isEmpty()) { 
                        for (Order o : allOrders) {
                            String rName = restNameMap.getOrDefault(o.getRestaurantId(), "Partner Kitchen");
                            String st = o.getStatus() != null ? o.getStatus() : "PLACED";
                    %>
                        <tr>
                            <td><strong>#FC-<%= o.getId() %></strong></td>
                            <td><strong><%= rName %></strong></td>
                            <td><%= o.getPhone() %></td>
                            <td><span style="color: var(--muted);"><%= o.getDeliveryAddress() %></span></td>
                            <td><strong style="color: var(--primary);">₹<%= o.getTotalAmount() %></strong></td>
                            <td>
                                <span class="fc-status-pill status-<%= st.toLowerCase() %>">
                                    <%= st.replace("_", " ") %>
                                </span>
                            </td>
                            <td style="color: var(--muted); font-size: 12.5px;">
                                <%= o.getCreatedAt() != null ? o.getCreatedAt().toString().substring(0, 16) : "Recent" %>
                            </td>
                        </tr>
                    <%  }
                       } else { %>
                        <tr>
                            <td colspan="7" style="text-align: center; padding: 40px; color: var(--muted);">
                                No platform orders recorded yet.
                            </td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
        </div>

    </div>

    <script src="${pageContext.request.contextPath}/js/theme.js"></script>
</body>
</html>
