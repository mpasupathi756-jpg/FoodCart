<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.foodcart.dao.impl.OrderDAOImpl" %>
<%@ page import="com.foodcart.dao.impl.RestaurantDAOImpl" %>
<%@ page import="com.foodcart.service.impl.CartServiceImpl" %>
<%@ page import="com.foodcart.model.Order" %>
<%@ page import="com.foodcart.model.Restaurant" %>
<%@ page import="com.foodcart.model.CartItem" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.math.BigDecimal" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");

    if (userId == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    OrderDAOImpl orderDAO = new OrderDAOImpl();
    RestaurantDAOImpl restaurantDAO = new RestaurantDAOImpl();
    CartServiceImpl cartService = new CartServiceImpl();

    List<Order> orders = orderDAO.findByUserId(userId);
    List<Restaurant> allRestaurants = restaurantDAO.findAll();
    Map<Integer, String> restNameMap = new HashMap<>();
    if (allRestaurants != null) {
        for (Restaurant r : allRestaurants) {
            restNameMap.put(r.getId(), r.getRestaurantName());
        }
    }

    List<CartItem> cartItems = null;
    int cartCount = 0;
    BigDecimal cartSubtotal = BigDecimal.ZERO;
    try {
        cartItems = cartService.getCartItems(userId);
        if (cartItems != null) {
            cartCount = cartItems.stream().mapToInt(CartItem::getQuantity).sum();
            cartSubtotal = cartItems.stream()
                .map(it -> it.getPrice().multiply(BigDecimal.valueOf(it.getQuantity())))
                .reduce(BigDecimal.ZERO, BigDecimal::add);
        }
    } catch (Exception ignored) {}

    Order latestOrder = (orders != null && !orders.isEmpty()) ? orders.get(0) : null;
    int totalOrdersCount = orders != null ? orders.size() : 0;
    int foodCoins = totalOrdersCount * 120 + 80;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customer Hub — FoodCart</title>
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
                    <i class="fa-solid fa-utensils"></i>
                </div>
                <span>Food<span class="fc-logo-text">Cart</span></span>
            </a>

            <div class="fc-nav-actions">
                <a href="${pageContext.request.contextPath}/" class="fc-btn fc-btn-ghost">
                    <i class="fa-solid fa-house"></i> Home
                </a>
                <a href="${pageContext.request.contextPath}/customer/cart" class="fc-btn fc-btn-cart">
                    <i class="fa-solid fa-cart-shopping"></i>
                    <span>Cart</span>
                    <span class="fc-cart-badge"><%= cartCount %></span>
                </a>
                <a href="${pageContext.request.contextPath}/customer/orders" class="fc-btn fc-btn-ghost">
                    <i class="fa-solid fa-clock-rotate-left"></i> My Orders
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
        
        <!-- WELCOME USER BANNER CARD -->
        <div style="background: var(--white); border-radius: var(--radius-xl); padding: 32px; box-shadow: var(--shadow-sm); border: 1px solid var(--border); display: flex; align-items: center; justify-content: space-between; margin-bottom: 28px; flex-wrap: wrap; gap: 20px;">
            <div style="display: flex; align-items: center; gap: 20px;">
                <div style="width: 72px; height: 72px; border-radius: 50%; background: var(--primary-light); color: var(--primary); display: flex; align-items: center; justify-content: center; font-size: 30px; font-weight: 700; box-shadow: 0 4px 14px var(--brand-glow);">
                    <i class="fa-solid fa-user"></i>
                </div>
                <div>
                    <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 4px;">
                        <h1 style="font-size: 26px; font-weight: 800; color: var(--text); letter-spacing: -0.5px; margin: 0;">
                            Welcome back, <%= userName != null ? userName : "Food Lover" %>!
                        </h1>
                        <span style="background: #FEF3C7; color: #92400E; font-size: 11.5px; font-weight: 800; padding: 3px 10px; border-radius: var(--radius-full); display: inline-flex; align-items: center; gap: 5px;">
                            <i class="fa-solid fa-crown" style="color: #F59E0B;"></i> Gold Member
                        </span>
                    </div>
                    <p style="font-size: 14px; color: var(--muted); margin: 0;">
                        <%= userEmail != null ? userEmail : "" %> • Bangalore Central Delivery Zone
                    </p>
                </div>
            </div>

            <div style="display: flex; gap: 12px;">
                <a href="${pageContext.request.contextPath}/" class="fc-btn fc-btn-primary">
                    <i class="fa-solid fa-utensils"></i> Browse Dishes
                </a>
            </div>
        </div>

        <!-- REAL METRICS GRID -->
        <div class="fc-metrics-grid">
            <div class="fc-metric-card">
                <div class="fc-metric-icon" style="background: #FFF0E8; color: var(--primary);">
                    <i class="fa-solid fa-receipt"></i>
                </div>
                <div class="fc-metric-content">
                    <h4><%= totalOrdersCount %></h4>
                    <p>Total Orders Placed</p>
                </div>
            </div>

            <div class="fc-metric-card">
                <div class="fc-metric-icon" style="background: #EFF6FF; color: #2563EB;">
                    <i class="fa-solid fa-cart-shopping"></i>
                </div>
                <div class="fc-metric-content">
                    <h4><%= cartCount %> items</h4>
                    <p>Active Cart ($<%= cartSubtotal %>)</p>
                </div>
            </div>

            <div class="fc-metric-card">
                <div class="fc-metric-icon" style="background: #FEF3C7; color: #D97706;">
                    <i class="fa-solid fa-coins"></i>
                </div>
                <div class="fc-metric-content">
                    <h4><%= foodCoins %></h4>
                    <p>FoodCoins Rewards</p>
                </div>
            </div>

            <div class="fc-metric-card">
                <div class="fc-metric-icon" style="background: #ECFDF5; color: #059669;">
                    <i class="fa-solid fa-shield-heart"></i>
                </div>
                <div class="fc-metric-content">
                    <h4>100%</h4>
                    <p>Hygiene Assured</p>
                </div>
            </div>
        </div>

        <!-- LATEST LIVE ORDER TRACKING WIDGET -->
        <% if (latestOrder != null) { 
            String st = latestOrder.getStatus() != null ? latestOrder.getStatus() : "PLACED";
            int stepIndex = 1;
            if ("CONFIRMED".equalsIgnoreCase(st)) stepIndex = 2;
            else if ("PREPARING".equalsIgnoreCase(st)) stepIndex = 3;
            else if ("OUT_FOR_DELIVERY".equalsIgnoreCase(st)) stepIndex = 4;
            else if ("DELIVERED".equalsIgnoreCase(st)) stepIndex = 5;

            String restName = restNameMap.getOrDefault(latestOrder.getRestaurantId(), "Partner Kitchen");
        %>
            <div style="background: var(--white); border-radius: var(--radius-lg); border: 1px solid var(--border); padding: 26px; box-shadow: var(--shadow-sm); margin-bottom: 32px;">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px; flex-wrap: wrap; gap: 10px;">
                    <div>
                        <span style="font-size: 11.5px; font-weight: 700; text-transform: uppercase; color: var(--primary); letter-spacing: 0.5px;">Live Order Status</span>
                        <h3 style="font-size: 18px; font-weight: 800; color: var(--text); margin-top: 2px;">
                            Order #FC-<%= latestOrder.getId() %> • <%= restName %>
                        </h3>
                    </div>
                    <span class="fc-status-pill status-<%= st.toLowerCase() %>">
                        ● <%= st.replace("_", " ") %>
                    </span>
                </div>

                <!-- Visual 5-Step Order Stepper Tracker -->
                <div class="fc-stepper">
                    <div class="fc-step <%= stepIndex >= 1 ? (stepIndex > 1 ? "completed" : "active") : "" %>">
                        <div class="fc-step-circle"><i class="fa-solid fa-file-invoice"></i></div>
                        <span class="fc-step-label">Placed</span>
                    </div>
                    <div class="fc-step <%= stepIndex >= 2 ? (stepIndex > 2 ? "completed" : "active") : "" %>">
                        <div class="fc-step-circle"><i class="fa-solid fa-thumbs-up"></i></div>
                        <span class="fc-step-label">Confirmed</span>
                    </div>
                    <div class="fc-step <%= stepIndex >= 3 ? (stepIndex > 3 ? "completed" : "active") : "" %>">
                        <div class="fc-step-circle"><i class="fa-solid fa-fire-burner"></i></div>
                        <span class="fc-step-label">In Kitchen</span>
                    </div>
                    <div class="fc-step <%= stepIndex >= 4 ? (stepIndex > 4 ? "completed" : "active") : "" %>">
                        <div class="fc-step-circle"><i class="fa-solid fa-motorcycle"></i></div>
                        <span class="fc-step-label">On The Way</span>
                    </div>
                    <div class="fc-step <%= stepIndex >= 5 ? "completed" : "" %>">
                        <div class="fc-step-circle"><i class="fa-solid fa-house-chimney"></i></div>
                        <span class="fc-step-label">Delivered</span>
                    </div>
                </div>

                <div style="display: flex; justify-content: space-between; align-items: center; font-size: 13px; color: var(--muted); border-top: 1px solid var(--border-light); padding-top: 14px; margin-top: 12px; flex-wrap: wrap; gap: 8px;">
                    <span>📍 Delivered to: <strong><%= latestOrder.getDeliveryAddress() %></strong></span>
                    <span>Total Paid: <strong style="color: var(--primary); font-size: 15px;">$<%= latestOrder.getTotalAmount() %></strong></span>
                    <a href="${pageContext.request.contextPath}/customer/order-details?id=<%= latestOrder.getId() %>" style="color: var(--primary); font-weight: 700;">
                        View Receipt & Invoice →
                    </a>
                </div>
            </div>
        <% } %>

        <!-- RECENT ORDERS TABLE -->
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px;">
            <h3 class="fc-section-title" style="font-size: 20px;">Recent Activity & Orders</h3>
            <a href="${pageContext.request.contextPath}/customer/orders" class="fc-btn-link" style="color: var(--primary); font-weight: 700; font-size: 13.5px;">
                View All Orders →
            </a>
        </div>

        <div class="fc-table-wrap">
            <table class="fc-table">
                <thead>
                    <tr>
                        <th>Order ID</th>
                        <th>Restaurant</th>
                        <th>Delivery Address</th>
                        <th>Amount</th>
                        <th>Status</th>
                        <th style="text-align: right;">Action</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (orders != null && !orders.isEmpty()) { 
                        for (int i = 0; i < Math.min(5, orders.size()); i++) {
                            Order o = orders.get(i);
                            String rName = restNameMap.getOrDefault(o.getRestaurantId(), "Partner Kitchen");
                            String statusStr = o.getStatus() != null ? o.getStatus() : "PLACED";
                    %>
                        <tr>
                            <td><strong>#FC-<%= o.getId() %></strong></td>
                            <td><%= rName %></td>
                            <td><span style="color: var(--muted);"><%= o.getDeliveryAddress() %></span></td>
                            <td><strong style="color: var(--primary);">$<%= o.getTotalAmount() %></strong></td>
                            <td>
                                <span class="fc-status-pill status-<%= statusStr.toLowerCase() %>">
                                    <%= statusStr.replace("_", " ") %>
                                </span>
                            </td>
                            <td style="text-align: right;">
                                <a href="${pageContext.request.contextPath}/customer/order-details?id=<%= o.getId() %>" class="fc-btn fc-btn-ghost" style="padding: 5px 12px; font-size: 12px; border: 1px solid var(--border);">
                                    Details
                                </a>
                            </td>
                        </tr>
                    <%  }
                       } else { %>
                        <tr>
                            <td colspan="6" style="text-align: center; padding: 40px; color: var(--muted);">
                                <i class="fa-solid fa-receipt" style="font-size: 32px; color: #D1D5DB; margin-bottom: 8px; display: block;"></i>
                                No orders yet. Your favorite cuisines are just a few clicks away!
                                <div style="margin-top: 14px;">
                                    <a href="${pageContext.request.contextPath}/" class="fc-btn fc-btn-primary" style="padding: 8px 20px;">
                                        Explore Dishes Now
                                    </a>
                                </div>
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
