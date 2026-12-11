<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.foodcart.model.Order" %>
<%@ page import="com.foodcart.model.OrderItem" %>
<% 
    Order order = (Order) request.getAttribute("order"); 
    List<OrderItem> items = (List<OrderItem>) request.getAttribute("orderItems");
    if (order == null) {
        response.sendRedirect(request.getContextPath() + "/customer/orders");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order #<%= order.getId() %> Receipt — FoodCart</title>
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
                <a href="${pageContext.request.contextPath}/customer/orders" class="fc-btn fc-btn-ghost">
                    <i class="fa-solid fa-arrow-left"></i> Back to Orders
                </a>
            </div>
        </div>
    </header>

    <div class="fc-main-container" style="max-width: 860px;">
        <div style="background: #FFFFFF; border-radius: var(--radius-xl); border: 1px solid var(--border-color); box-shadow: var(--shadow-sm); padding: 36px; margin-bottom: 30px;">
            <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid var(--border-color); padding-bottom: 20px; margin-bottom: 24px;">
                <div>
                    <h1 style="font-size: 24px; font-weight: 800; color: var(--slate-900); margin-bottom: 4px;">Order #<%= order.getId() %></h1>
                    <div style="font-size: 13px; color: var(--slate-500);">Placed on <%= order.getCreatedAt() %></div>
                </div>
                <span style="background: #ECFDF5; color: #065F46; padding: 6px 14px; border-radius: var(--radius-full); font-weight: 700; font-size: 13px;">
                    <%= order.getStatus() %>
                </span>
            </div>

            <!-- Details Grid -->
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 24px; background: #F8FAFC; border-radius: var(--radius-md); padding: 20px; margin-bottom: 30px; border: 1px solid var(--border-color);">
                <div>
                    <h4 style="font-size: 13px; font-weight: 700; color: var(--slate-500); text-transform: uppercase; margin-bottom: 8px;">Delivery Details</h4>
                    <p style="font-size: 14px; color: var(--slate-800); margin-bottom: 4px;"><strong>Address:</strong> <%= order.getDeliveryAddress() %></p>
                    <p style="font-size: 14px; color: var(--slate-800);"><strong>Phone:</strong> <%= order.getPhone() %></p>
                </div>
                <div>
                    <h4 style="font-size: 13px; font-weight: 700; color: var(--slate-500); text-transform: uppercase; margin-bottom: 8px;">Kitchen</h4>
                    <p style="font-size: 14px; color: var(--slate-800); margin-bottom: 4px;"><strong>Restaurant:</strong> <%= order.getRestaurantName() != null ? order.getRestaurantName() : "Spice Hub" %></p>
                    <p style="font-size: 14px; color: var(--slate-800);"><strong>Payment:</strong> Cash on Delivery / UPI</p>
                </div>
            </div>

            <!-- Items Table -->
            <h3 style="font-size: 18px; font-weight: 800; color: var(--slate-900); margin-bottom: 16px;">Ordered Items</h3>
            <div style="border: 1px solid var(--border-color); border-radius: var(--radius-md); overflow: hidden; margin-bottom: 24px;">
                <table style="width: 100%; border-collapse: collapse; text-align: left; font-size: 14px;">
                    <thead>
                        <tr style="background: #F8FAFC; border-bottom: 1px solid var(--border-color); color: var(--slate-500); font-size: 12px; font-weight: 700; text-transform: uppercase;">
                            <th style="padding: 14px 18px;">Dish</th>
                            <th style="padding: 14px 18px;">Price</th>
                            <th style="padding: 14px 18px; text-align: center;">Quantity</th>
                            <th style="padding: 14px 18px; text-align: right;">Subtotal</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (items != null) { for (OrderItem item : items) { %>
                            <tr style="border-bottom: 1px solid var(--slate-100);">
                                <td style="padding: 16px 18px; font-weight: 700; color: var(--slate-900);">
                                    <%= item.getFoodName() %>
                                </td>
                                <td style="padding: 16px 18px; color: var(--slate-600);">₹<%= item.getPrice() %></td>
                                <td style="padding: 16px 18px; text-align: center; font-weight: 600;"><%= item.getQuantity() %></td>
                                <td style="padding: 16px 18px; text-align: right; font-weight: 800; color: var(--slate-900);">₹<%= item.getSubtotal() %></td>
                            </tr>
                        <% } } %>
                    </tbody>
                </table>
            </div>

            <div style="display: flex; justify-content: flex-end; align-items: center; gap: 18px; font-size: 18px; font-weight: 800;">
                <span style="color: var(--slate-600);">Total Amount:</span>
                <span style="color: var(--brand-primary); font-size: 24px;">₹<%= order.getTotalAmount() %></span>
            </div>
        </div>
    </div>

    <script src="${pageContext.request.contextPath}/js/theme.js"></script>
</body>
</html>
