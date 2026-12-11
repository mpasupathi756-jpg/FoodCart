<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.foodcart.model.CartItem" %>
<%@ page import="java.math.BigDecimal" %>
<%
    List<CartItem> cartItems = (List<CartItem>) request.getAttribute("cartItems");
    BigDecimal deliveryFee = (BigDecimal) request.getAttribute("deliveryFee");
    BigDecimal tax = (BigDecimal) request.getAttribute("tax");
    BigDecimal discount = (BigDecimal) request.getAttribute("discount");
    BigDecimal total = (BigDecimal) request.getAttribute("total");
    if (deliveryFee == null) deliveryFee = BigDecimal.ZERO;
    if (tax == null) tax = BigDecimal.ZERO;
    if (discount == null) discount = BigDecimal.ZERO;
    String name = (String) session.getAttribute("userName");
    String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Secure Checkout — FoodCart</title>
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
                <a href="${pageContext.request.contextPath}/customer/cart" class="fc-btn fc-btn-ghost">
                    <i class="fa-solid fa-arrow-left"></i> Back to Cart
                </a>
            </div>
        </div>
    </header>

    <div class="fc-main-container" style="max-width: 1040px;">
        <h1 class="fc-section-title" style="font-size: 28px; margin-bottom: 24px;">Complete Your Order</h1>

        <% if (error != null) { %>
            <div style="background: #FEF2F2; color: #991B1B; border: 1px solid #F87171; padding: 12px 18px; border-radius: var(--radius-md); font-size: 14px; font-weight: 600; margin-bottom: 24px; display: flex; align-items: center; gap: 10px;">
                <i class="fa-solid fa-triangle-exclamation"></i> <%= error %>
            </div>
        <% } %>

        <div style="display: grid; grid-template-columns: 1.6fr 1.1fr; gap: 32px; align-items: start;">
            
            <!-- DELIVERY FORM CARD -->
            <div style="background: #FFFFFF; border-radius: var(--radius-lg); border: 1px solid var(--border-color); box-shadow: var(--shadow-sm); padding: 32px;">
                <h2 style="font-size: 18px; font-weight: 800; color: var(--slate-900); margin-bottom: 20px; display: flex; align-items: center; gap: 10px;">
                    <i class="fa-solid fa-location-dot" style="color: var(--brand-primary);"></i> Delivery Address
                </h2>

                <form id="checkoutForm" action="${pageContext.request.contextPath}/customer/checkout" method="POST">
                    <div class="fc-form-group">
                        <label class="fc-form-label">Full Name</label>
                        <input type="text" name="fullName" class="fc-form-control" value="<%= name != null ? name : "" %>" placeholder="Your full name" required>
                    </div>

                    <div class="fc-form-group">
                        <label class="fc-form-label">Contact Phone Number</label>
                        <input type="tel" name="phone" pattern="[0-9]{10}" class="fc-form-control" placeholder="10-digit mobile number (e.g. 9876543210)" required>
                    </div>

                    <div class="fc-form-group">
                        <label class="fc-form-label">Street Address / Apartment</label>
                        <input type="text" name="deliveryAddress" class="fc-form-control" placeholder="Flat No., Building name, Street" required>
                    </div>

                    <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 14px;">
                        <div class="fc-form-group">
                            <label class="fc-form-label">City</label>
                            <input type="text" name="city" class="fc-form-control" placeholder="New Delhi" required>
                        </div>
                        <div class="fc-form-group">
                            <label class="fc-form-label">State</label>
                            <input type="text" name="state" class="fc-form-control" placeholder="Delhi" required>
                        </div>
                        <div class="fc-form-group">
                            <label class="fc-form-label">Pincode</label>
                            <input type="text" name="pincode" pattern="[0-9]{6}" class="fc-form-control" placeholder="110001" required>
                        </div>
                    </div>

                    <div style="margin: 20px 0; background: #F8FAFC; border: 1px solid var(--border-color); border-radius: var(--radius-md); padding: 16px; display: flex; align-items: center; gap: 12px;">
                        <i class="fa-solid fa-money-bill-wave" style="color: var(--veg-color); font-size: 22px;"></i>
                        <div>
                            <strong style="color: var(--slate-900); font-size: 14px;">Cash on Delivery / UPI on Delivery</strong>
                            <div style="font-size: 12px; color: var(--slate-500);">Pay conveniently with cash or card upon arrival</div>
                        </div>
                    </div>

                    <button type="submit" id="placeOrderBtn" class="fc-btn-submit" style="font-size: 16px; padding: 14px;">
                        <i class="fa-solid fa-lock"></i> Place Order (₹<%= total != null ? total : "0.00" %>)
                    </button>
                </form>
            </div>

            <!-- ORDER SUMMARY -->
            <div style="background: #FFFFFF; border-radius: var(--radius-lg); border: 1px solid var(--border-color); box-shadow: var(--shadow-sm); padding: 28px;">
                <h2 style="font-size: 18px; font-weight: 800; color: var(--slate-900); margin-bottom: 18px;">Order Details</h2>

                <% if (cartItems != null) { for (CartItem item : cartItems) { %>
                    <div style="display: flex; justify-content: space-between; align-items: center; padding: 12px 0; border-bottom: 1px solid var(--slate-100); font-size: 14px;">
                        <div>
                            <strong style="color: var(--slate-800);"><%= item.getFoodName() %></strong>
                            <div style="color: var(--slate-500); font-size: 12px;">Qty: <%= item.getQuantity() %> x ₹<%= item.getPrice() %></div>
                        </div>
                        <div style="font-weight: 700; color: var(--slate-900);">₹<%= item.getItemSubtotal() %></div>
                    </div>
                <% } } %>

                <div style="display: flex; justify-content: space-between; margin-top: 18px; margin-bottom: 8px; font-size: 14px; color: var(--slate-600);">
                    <span>Delivery Fee</span>
                    <span style="font-weight: 700; color: var(--slate-900);">₹<%= deliveryFee %></span>
                </div>

                <div style="display: flex; justify-content: space-between; margin-bottom: 8px; font-size: 14px; color: var(--slate-600);">
                    <span>Platform & Taxes (5%)</span>
                    <span style="font-weight: 700; color: var(--slate-900);">₹<%= tax %></span>
                </div>

                <% if (discount.compareTo(BigDecimal.ZERO) > 0) { %>
                <div style="display: flex; justify-content: space-between; margin-bottom: 8px; font-size: 14px; color: var(--veg-color);">
                    <span>Festival Discount</span>
                    <span style="font-weight: 700;">-₹<%= discount %></span>
                </div>
                <% } %>

                <div style="height: 1px; background: var(--border-color); margin: 16px 0;"></div>

                <div style="display: flex; justify-content: space-between; font-size: 18px; font-weight: 800; color: var(--slate-900);">
                    <span>Total Amount</span>
                    <span style="color: var(--brand-primary); font-size: 22px;">₹<%= total != null ? total : "0.00" %></span>
                </div>
            </div>

        </div>
    </div>

    <script src="${pageContext.request.contextPath}/js/theme.js"></script>
    <script>
        document.getElementById('checkoutForm').addEventListener('submit', function() {
            var btn = document.getElementById('placeOrderBtn');
            btn.disabled = true;
            btn.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Processing Order...';
        });
    </script>
</body>
</html>
