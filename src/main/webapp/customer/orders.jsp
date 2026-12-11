<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.foodcart.model.Order" %>
<% 
    List<Order> orders = (List<Order>) request.getAttribute("orders");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Order History — FoodCart</title>
    <!-- Immediate theme setter to prevent flashing -->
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
                    <i class="fa-solid fa-fire-burner"></i>
                </div>
                <span>Food<span class="fc-logo-text">Cart</span></span>
            </a>

            <div class="fc-nav-actions">
                <button type="button" id="themeToggleBtn" class="fc-theme-toggle" title="Switch Theme (Dark / Light)">
                    <i class="fa-solid fa-moon" id="themeToggleIcon"></i>
                </button>
                <a href="${pageContext.request.contextPath}/" class="fc-btn fc-btn-ghost">
                    <i class="fa-solid fa-house"></i> Home
                </a>
                <a href="${pageContext.request.contextPath}/customer/cart" class="fc-btn fc-btn-cart">
                    <i class="fa-solid fa-bag-shopping" style="color: var(--brand-primary);"></i> Cart
                </a>
                <a href="${pageContext.request.contextPath}/customer/dashboard.jsp" class="fc-btn fc-btn-ghost">
                    <i class="fa-regular fa-user"></i> Profile
                </a>
                <form action="${pageContext.request.contextPath}/logout" method="POST" style="margin: 0;">
                    <button type="submit" class="fc-btn fc-btn-ghost" style="cursor: pointer;">
                        <i class="fa-solid fa-arrow-right-from-bracket"></i>
                    </button>
                </form>
            </div>
        </div>
    </header>

    <div class="fc-main-container" style="max-width: 1040px;">
        <div style="margin-bottom: 28px;">
            <h1 class="fc-section-title" style="font-size: 28px;">My Orders</h1>
            <p class="fc-section-desc">Track status and review your past meals</p>
        </div>

        <% if (orders == null || orders.isEmpty()) { %>
            <div class="fc-empty-state" style="padding: 70px 20px;">
                <div class="fc-empty-icon" style="font-size: 56px; color: var(--slate-300);">
                    <i class="fa-solid fa-receipt"></i>
                </div>
                <h2 style="font-size: 22px; font-weight: 800; color: var(--slate-900); margin-bottom: 8px;">No orders found</h2>
                <p style="color: var(--slate-500); margin-bottom: 20px;">You haven't placed any orders yet. Discover our delicious meals!</p>
                <a href="${pageContext.request.contextPath}/" class="fc-btn fc-btn-primary">Browse Dishes</a>
            </div>
        <% } else { %>
            <div style="background: #FFFFFF; border-radius: var(--radius-lg); border: 1px solid var(--border-color); box-shadow: var(--shadow-sm); overflow: hidden;">
                <table style="width: 100%; border-collapse: collapse; text-align: left; font-size: 14px;">
                    <thead>
                        <tr style="background: #F8FAFC; border-bottom: 1px solid var(--border-color); color: var(--slate-500); font-size: 12px; font-weight: 700; text-transform: uppercase;">
                            <th style="padding: 16px 20px;">Order ID</th>
                            <th style="padding: 16px 20px;">Restaurant</th>
                            <th style="padding: 16px 20px;">Date & Time</th>
                            <th style="padding: 16px 20px;">Total</th>
                            <th style="padding: 16px 20px;">Status</th>
                            <th style="padding: 16px 20px; text-align: right;">Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Order o : orders) { %>
                            <tr style="border-bottom: 1px solid var(--slate-100);">
                                <td style="padding: 18px 20px; font-weight: 800; color: var(--slate-900);">#<%= o.getId() %></td>
                                <td style="padding: 18px 20px; color: var(--slate-700); font-weight: 600;"><%= o.getRestaurantName() != null ? o.getRestaurantName() : "Spice Hub" %></td>
                                <td style="padding: 18px 20px; color: var(--slate-500);"><%= o.getCreatedAt() %></td>
                                <td style="padding: 18px 20px; font-weight: 800; color: var(--brand-primary);">₹<%= o.getTotalAmount() %></td>
                                <td style="padding: 18px 20px;">
                                    <span style="background: #ECFDF5; color: #065F46; padding: 4px 10px; border-radius: var(--radius-full); font-weight: 700; font-size: 11px;">
                                        <%= o.getStatus() %>
                                    </span>
                                </td>
                                <td style="padding: 18px 20px; text-align: right;">
                                    <a href="${pageContext.request.contextPath}/customer/order-details?id=<%= o.getId() %>" class="fc-btn fc-btn-ghost" style="border: 1px solid var(--border-color); font-size: 12px; padding: 6px 14px;">
                                        View Details
                                    </a>
                                    <% if ("PLACED".equals(o.getStatus()) || "CONFIRMED".equals(o.getStatus())) { %>
                                    <form action="${pageContext.request.contextPath}/customer/order-cancel" method="POST" style="display:inline;" onsubmit="return confirm('Cancel this order?');">
                                        <input type="hidden" name="orderId" value="<%= o.getId() %>">
                                        <button type="submit" class="fc-btn fc-btn-ghost" style="border: 1px solid #FCA5A5; color: #B91C1C; font-size: 12px; padding: 6px 14px;">Cancel</button>
                                    </form>
                                    <% } %>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        <% } %>
    </div>

    <script src="${pageContext.request.contextPath}/js/theme.js"></script>
</body>
</html>
