<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.foodcart.model.Order" %>
<% 
    Order order = (Order) session.getAttribute("lastOrder"); 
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
    <title>Order Placed Successfully 🎉 — FoodCart</title>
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
                <a href="${pageContext.request.contextPath}/customer/orders" class="fc-btn fc-btn-ghost">
                    <i class="fa-solid fa-clock-rotate-left"></i> My Orders
                </a>
            </div>
        </div>
    </header>

    <div class="fc-main-container" style="max-width: 680px; text-align: center; margin-top: 40px;">
        <div style="background: #FFFFFF; border-radius: var(--radius-xl); border: 1px solid var(--border-color); box-shadow: var(--shadow-md); padding: 48px 36px;">
            <div style="width: 80px; height: 80px; border-radius: 50%; background: #ECFDF5; color: var(--veg-color); font-size: 36px; display: flex; align-items: center; justify-content: center; margin: 0 auto 20px;">
                <i class="fa-solid fa-check"></i>
            </div>

            <h1 style="font-size: 28px; font-weight: 800; color: var(--slate-900); margin-bottom: 8px;">Order Placed Successfully! 🎉</h1>
            <p style="color: var(--slate-500); font-size: 15px; margin-bottom: 28px;">The kitchen has received your order and started preparation.</p>

            <div style="background: #F8FAFC; border: 1px solid var(--border-color); border-radius: var(--radius-lg); padding: 24px; text-align: left; margin-bottom: 30px;">
                <div style="display: flex; justify-content: space-between; margin-bottom: 12px; font-size: 14px;">
                    <span style="color: var(--slate-500);">Order ID:</span>
                    <strong style="color: var(--slate-900);">#<%= order.getId() %></strong>
                </div>
                <div style="display: flex; justify-content: space-between; margin-bottom: 12px; font-size: 14px;">
                    <span style="color: var(--slate-500);">Amount Paid / COD:</span>
                    <strong style="color: var(--brand-primary); font-size: 16px;">₹<%= order.getTotalAmount() %></strong>
                </div>
                <div style="display: flex; justify-content: space-between; margin-bottom: 12px; font-size: 14px;">
                    <span style="color: var(--slate-500);">Status:</span>
                    <span style="background: #ECFDF5; color: #065F46; padding: 2px 10px; border-radius: var(--radius-full); font-weight: 700; font-size: 12px;"><%= order.getStatus() %></span>
                </div>
                <div style="display: flex; justify-content: space-between; margin-bottom: 12px; font-size: 14px;">
                    <span style="color: var(--slate-500);">Delivery Address:</span>
                    <span style="color: var(--slate-800); text-align: right; max-width: 280px;"><%= order.getDeliveryAddress() %></span>
                </div>
                <div style="display: flex; justify-content: space-between; font-size: 14px;">
                    <span style="color: var(--slate-500);">Contact Phone:</span>
                    <span style="color: var(--slate-800);"><%= order.getPhone() %></span>
                </div>
            </div>

            <div style="display: flex; gap: 14px; justify-content: center; flex-wrap: wrap;">
                <a href="${pageContext.request.contextPath}/customer/order-details?id=<%= order.getId() %>" class="fc-btn fc-btn-primary" style="padding: 12px 24px;">
                    <i class="fa-solid fa-receipt"></i> View Order Details
                </a>
                <a href="${pageContext.request.contextPath}/" class="fc-btn fc-btn-ghost" style="padding: 12px 24px; border: 1px solid var(--border-color);">
                    <i class="fa-solid fa-house"></i> Continue Browsing
                </a>
            </div>
        </div>
    </div>

</body>
</html>
