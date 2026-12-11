<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.foodcart.dao.impl.RestaurantDAOImpl" %>
<%@ page import="com.foodcart.dao.impl.FoodItemDAOImpl" %>
<%@ page import="com.foodcart.dao.impl.OrderDAOImpl" %>
<%@ page import="com.foodcart.model.Restaurant" %>
<%@ page import="com.foodcart.model.FoodItem" %>
<%@ page import="com.foodcart.model.Order" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Optional" %>
<%@ page import="java.math.BigDecimal" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");

    if (userId == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    RestaurantDAOImpl restaurantDAO = new RestaurantDAOImpl();
    FoodItemDAOImpl foodItemDAO = new FoodItemDAOImpl();
    OrderDAOImpl orderDAO = new OrderDAOImpl();

    Optional<Restaurant> restOpt = restaurantDAO.findByUserId(userId);
    Restaurant restaurant = restOpt.orElse(null);

    List<FoodItem> foodList = null;
    int totalFoods = 0;
    int availableFoods = 0;

    List<Order> orders = null;
    int totalOrders = 0;
    BigDecimal totalRevenue = BigDecimal.ZERO;

    if (restaurant != null) {
        foodList = foodItemDAO.findByRestaurantId(restaurant.getId());
        if (foodList != null) {
            totalFoods = foodList.size();
            availableFoods = (int) foodList.stream().filter(f -> Boolean.TRUE.equals(f.getAvailable())).count();
        }

        orders = orderDAO.findByRestaurantId(restaurant.getId());
        if (orders != null) {
            totalOrders = orders.size();
            totalRevenue = orders.stream()
                .map(Order::getTotalAmount)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Restaurant Partner Portal — FoodCart</title>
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
                    <i class="fa-solid fa-store"></i>
                </div>
                <span>Food<span class="fc-logo-text">Cart</span> <small style="font-size: 13px; color: #9CA3AF; font-weight: 500;">Kitchen Hub</small></span>
            </a>

            <div class="fc-nav-actions">
                <a href="${pageContext.request.contextPath}/" class="fc-btn fc-btn-ghost">
                    <i class="fa-solid fa-house"></i> Home
                </a>
                <a href="${pageContext.request.contextPath}/restaurant/food" class="fc-btn fc-btn-ghost">
                    <i class="fa-solid fa-utensils"></i> Food Catalog
                </a>
                <a href="${pageContext.request.contextPath}/restaurant/profile" class="fc-btn fc-btn-ghost">
                    <i class="fa-regular fa-id-card"></i> Profile
                </a>
                <form action="${pageContext.request.contextPath}/logout" method="POST" style="margin:0;">
                    <button type="submit" class="fc-btn fc-btn-ghost" style="cursor: pointer;" title="Log out">
                        <i class="fa-solid fa-arrow-right-from-bracket"></i> Logout
                    </button>
                </form>
            </div>
        </div>
    </header>

    <div class="fc-main-container" style="max-width: 1100px; padding-top: 24px;">
        
        <!-- RESTAURANT STATUS BANNER -->
        <div style="background: var(--white); border-radius: var(--radius-xl); padding: 32px; box-shadow: var(--shadow-sm); border: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; margin-bottom: 28px; flex-wrap: wrap; gap: 20px;">
            <div style="display: flex; align-items: center; gap: 20px;">
                <div style="width: 72px; height: 72px; border-radius: var(--radius-lg); overflow: hidden; background: #E5E7EB; flex-shrink: 0;">
                    <% if (restaurant != null && restaurant.getImage() != null) { %>
                        <img src="<%= restaurant.getImage() %>" style="width: 100%; height: 100%; object-fit: cover;" alt="<%= restaurant.getRestaurantName() %>">
                    <% } else { %>
                        <div style="width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; background: var(--primary-light); color: var(--primary); font-size: 28px;">
                            <i class="fa-solid fa-kitchen-set"></i>
                        </div>
                    <% } %>
                </div>
                <div>
                    <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 4px;">
                        <h1 style="font-size: 26px; font-weight: 800; color: var(--text); letter-spacing: -0.5px; margin: 0;">
                            <%= restaurant != null ? restaurant.getRestaurantName() : "Partner Kitchen" %>
                        </h1>
                        <span style="background: #ECFDF5; color: #065F46; font-size: 11.5px; font-weight: 800; padding: 3px 10px; border-radius: var(--radius-full); display: inline-flex; align-items: center; gap: 5px;">
                            <span style="width: 7px; height: 7px; border-radius: 50%; background: #10B981;"></span> Active & Receiving Orders
                        </span>
                    </div>
                    <p style="font-size: 14px; color: var(--muted); margin: 0;">
                        <%= restaurant != null && restaurant.getAddress() != null ? restaurant.getAddress() : "Bangalore Delivery Zone" %> • Partner Manager: <%= userName %>
                    </p>
                </div>
            </div>

            <div style="display: flex; gap: 12px;">
                <a href="${pageContext.request.contextPath}/restaurant/food/add" class="fc-btn fc-btn-primary">
                    <i class="fa-solid fa-plus"></i> Add New Dish
                </a>
                <a href="${pageContext.request.contextPath}/restaurant/profile" class="fc-btn fc-btn-ghost" style="border: 1px solid var(--border);">
                    <i class="fa-solid fa-gear"></i> Settings
                </a>
            </div>
        </div>

        <!-- REAL-TIME PERFORMANCE METRICS -->
        <div class="fc-metrics-grid">
            <div class="fc-metric-card">
                <div class="fc-metric-icon" style="background: #EFF6FF; color: #2563EB;">
                    <i class="fa-solid fa-bowl-food"></i>
                </div>
                <div class="fc-metric-content">
                    <h4><%= totalFoods %></h4>
                    <p>Catalog Dishes (<%= availableFoods %> Active)</p>
                </div>
            </div>

            <div class="fc-metric-card">
                <div class="fc-metric-icon" style="background: #FFF0E8; color: var(--primary);">
                    <i class="fa-solid fa-receipt"></i>
                </div>
                <div class="fc-metric-content">
                    <h4><%= totalOrders %></h4>
                    <p>Total Kitchen Orders</p>
                </div>
            </div>

            <div class="fc-metric-card">
                <div class="fc-metric-icon" style="background: #ECFDF5; color: #059669;">
                    <i class="fa-solid fa-money-bill-trend-up"></i>
                </div>
                <div class="fc-metric-content">
                    <h4>₹<%= totalRevenue %></h4>
                    <p>Gross Culinary Sales</p>
                </div>
            </div>

            <div class="fc-metric-card">
                <div class="fc-metric-icon" style="background: #FEF3C7; color: #D97706;">
                    <i class="fa-solid fa-star"></i>
                </div>
                <div class="fc-metric-content">
                    <h4>4.8 ★</h4>
                    <p>Culinary Rating</p>
                </div>
            </div>
        </div>

        <!-- QUICK MANAGEMENT ACTIONS -->
        <h3 class="fc-section-title" style="font-size: 20px; margin-bottom: 16px;">Kitchen Operations</h3>
        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 20px; margin-bottom: 32px;">
            <div style="background: var(--white); border-radius: var(--radius-lg); padding: 22px; border: 1px solid var(--border); box-shadow: var(--shadow-xs);">
                <div style="width: 42px; height: 42px; border-radius: var(--radius-md); background: #FFF0E8; color: var(--primary); display: flex; align-items: center; justify-content: center; font-size: 18px; margin-bottom: 14px;">
                    <i class="fa-solid fa-circle-plus"></i>
                </div>
                <h4 style="font-size: 16px; font-weight: 800; color: var(--text); margin-bottom: 4px;">New Dish Creation</h4>
                <p style="font-size: 13px; color: var(--muted); margin-bottom: 16px;">Add dishes with calories, protein, price, and category tags.</p>
                <a href="${pageContext.request.contextPath}/restaurant/food/add" class="fc-btn fc-btn-primary" style="width: 100%; justify-content: center;">
                    + Add New Food Item
                </a>
            </div>

            <div style="background: var(--white); border-radius: var(--radius-lg); padding: 22px; border: 1px solid var(--border); box-shadow: var(--shadow-xs);">
                <div style="width: 42px; height: 42px; border-radius: var(--radius-md); background: #EFF6FF; color: #2563EB; display: flex; align-items: center; justify-content: center; font-size: 18px; margin-bottom: 14px;">
                    <i class="fa-solid fa-bars-progress"></i>
                </div>
                <h4 style="font-size: 16px; font-weight: 800; color: var(--text); margin-bottom: 4px;">Menu & Availability</h4>
                <p style="font-size: 13px; color: var(--muted); margin-bottom: 16px;">Toggle in-stock or sold-out status, modify pricing, edit items.</p>
                <a href="${pageContext.request.contextPath}/restaurant/food" class="fc-btn fc-btn-ghost" style="width: 100%; justify-content: center; border: 1px solid var(--border);">
                    Manage Menu Catalog
                </a>
            </div>

            <div style="background: var(--white); border-radius: var(--radius-lg); padding: 22px; border: 1px solid var(--border); box-shadow: var(--shadow-xs);">
                <div style="width: 42px; height: 42px; border-radius: var(--radius-md); background: #FDF2F8; color: #DB2777; display: flex; align-items: center; justify-content: center; font-size: 18px; margin-bottom: 14px;">
                    <i class="fa-solid fa-id-badge"></i>
                </div>
                <h4 style="font-size: 16px; font-weight: 800; color: var(--text); margin-bottom: 4px;">Kitchen Branding</h4>
                <p style="font-size: 13px; color: var(--muted); margin-bottom: 16px;">Update address, banner image, contact number, and description.</p>
                <a href="${pageContext.request.contextPath}/restaurant/profile" class="fc-btn fc-btn-ghost" style="width: 100%; justify-content: center; border: 1px solid var(--border);">
                    Edit Kitchen Profile
                </a>
            </div>
        </div>

        <!-- RECENT KITCHEN ORDERS QUEUE -->
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px;">
            <h3 class="fc-section-title" style="font-size: 20px;">Incoming & Fulfilled Orders</h3>
            <span style="font-size: 13px; color: var(--muted);">Real-time database sync</span>
        </div>

        <div class="fc-table-wrap">
            <table class="fc-table">
                <thead>
                    <tr>
                        <th>Order ID</th>
                        <th>Customer Phone</th>
                        <th>Delivery Destination</th>
                        <th>Total Amount</th>
                        <th>Order Status</th>
                        <th>Created At</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (orders != null && !orders.isEmpty()) { 
                        for (Order o : orders) {
                            String st = o.getStatus() != null ? o.getStatus() : "PLACED";
                    %>
                        <tr>
                            <td><strong>#FC-<%= o.getId() %></strong></td>
                            <td><i class="fa-solid fa-phone" style="font-size: 11px; color: var(--muted);"></i> <%= o.getPhone() %></td>
                            <td><span style="color: var(--muted);"><%= o.getDeliveryAddress() %></span></td>
                            <td><strong style="color: var(--primary);">₹<%= o.getTotalAmount() %></strong></td>
                            <td>
                                <span class="fc-status-pill status-<%= st.toLowerCase() %>">
                                    <%= st.replace("_", " ") %>
                                </span>
                                <form action="${pageContext.request.contextPath}/restaurant/order-status" method="POST" style="margin-top: 8px; display: flex; gap: 6px;">
                                    <input type="hidden" name="orderId" value="<%= o.getId() %>">
                                    <select name="status" aria-label="Update order status" style="font-size: 11px; padding: 4px;">
                                        <option value="CONFIRMED" <%= "CONFIRMED".equals(st) ? "selected" : "" %>>Confirm</option>
                                        <option value="PREPARING" <%= "PREPARING".equals(st) ? "selected" : "" %>>Preparing</option>
                                        <option value="OUT_FOR_DELIVERY" <%= "OUT_FOR_DELIVERY".equals(st) ? "selected" : "" %>>Out for delivery</option>
                                        <option value="DELIVERED" <%= "DELIVERED".equals(st) ? "selected" : "" %>>Delivered</option>
                                        <option value="CANCELLED" <%= "CANCELLED".equals(st) ? "selected" : "" %>>Cancel</option>
                                    </select>
                                    <button type="submit" class="fc-btn fc-btn-ghost" style="font-size: 11px; padding: 4px 7px;">Save</button>
                                </form>
                            </td>
                            <td style="color: var(--muted); font-size: 12.5px;">
                                <%= o.getCreatedAt() != null ? o.getCreatedAt().toString().substring(0, 16) : "Just now" %>
                            </td>
                        </tr>
                    <%  }
                       } else { %>
                        <tr>
                            <td colspan="6" style="text-align: center; padding: 40px; color: var(--muted);">
                                <i class="fa-solid fa-bell-concierge" style="font-size: 32px; color: #D1D5DB; margin-bottom: 8px; display: block;"></i>
                                No incoming orders yet for this kitchen. Ensure your menu items are set to "Available".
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
