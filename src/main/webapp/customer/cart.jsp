<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.foodcart.model.CartItem" %>
<%@ page import="java.math.BigDecimal" %>
<%
    List<CartItem> cartItems = (List<CartItem>) request.getAttribute("cartItems");
    BigDecimal subtotal = (BigDecimal) request.getAttribute("subtotal");
    BigDecimal deliveryFee = (BigDecimal) request.getAttribute("deliveryFee");
    BigDecimal tax = (BigDecimal) request.getAttribute("tax");
    BigDecimal discount = (BigDecimal) request.getAttribute("discount");
    BigDecimal total = (BigDecimal) request.getAttribute("total");
    if (subtotal == null) subtotal = BigDecimal.ZERO;
    if (deliveryFee == null) deliveryFee = BigDecimal.ZERO;
    if (tax == null) tax = BigDecimal.ZERO;
    if (discount == null) discount = BigDecimal.ZERO;
    if (total == null) total = BigDecimal.ZERO;
    int cartCount = cartItems != null ? cartItems.stream().mapToInt(CartItem::getQuantity).sum() : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Your FoodCart — Review Order</title>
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
                <a href="${pageContext.request.contextPath}/customer/orders" class="fc-btn fc-btn-ghost">
                    <i class="fa-solid fa-clock-rotate-left"></i> Orders
                </a>
                <a href="${pageContext.request.contextPath}/customer/dashboard.jsp" class="fc-btn fc-btn-ghost">
                    <i class="fa-regular fa-user"></i> Account
                </a>
                <form action="${pageContext.request.contextPath}/logout" method="POST" style="margin: 0;">
                    <button type="submit" class="fc-btn fc-btn-ghost" style="cursor: pointer;">
                        <i class="fa-solid fa-arrow-right-from-bracket"></i>
                    </button>
                </form>
            </div>
        </div>
    </header>

    <div class="fc-main-container">
        <!-- NOTICES -->
        <% if (request.getParameter("error") != null) { %>
            <div style="background: #FEF2F2; color: #991B1B; border: 1px solid #F87171; padding: 12px 18px; border-radius: var(--radius-md); font-size: 14px; font-weight: 600; margin-bottom: 24px; display: flex; align-items: center; gap: 10px;">
                <i class="fa-solid fa-triangle-exclamation"></i> <%= request.getParameter("error") %>
            </div>
        <% } %>
        <% if (request.getParameter("success") != null) { %>
            <div style="background: #ECFDF5; color: #065F46; border: 1px solid #34D399; padding: 12px 18px; border-radius: var(--radius-md); font-size: 14px; font-weight: 600; margin-bottom: 24px; display: flex; align-items: center; gap: 10px;">
                <i class="fa-solid fa-circle-check"></i> <%= request.getParameter("success") %>
            </div>
        <% } %>

        <div style="display: flex; justify-content: space-between; align-items: flex-end; margin-bottom: 24px;">
            <div>
                <h1 class="fc-section-title" style="font-size: 28px;">Your Shopping Cart</h1>
                <p class="fc-section-desc">Review selected dishes and customize quantities</p>
            </div>
            <% if (cartItems != null && !cartItems.isEmpty()) { %>
                <form action="${pageContext.request.contextPath}/customer/cart/clear" method="POST" onsubmit="return confirm('Clear all items from your cart?');">
                    <button type="submit" class="fc-btn fc-btn-ghost" style="color: var(--nonveg-color); font-size: 13px;">
                        <i class="fa-regular fa-trash-can"></i> Clear Cart
                    </button>
                </form>
            <% } %>
        </div>

        <% if (cartItems == null || cartItems.isEmpty()) { %>
            <div class="fc-empty-state" style="padding: 80px 20px;">
                <div class="fc-empty-icon" style="font-size: 56px; color: var(--slate-300);">
                    <i class="fa-solid fa-basket-shopping"></i>
                </div>
                <h2 style="font-size: 22px; font-weight: 800; color: var(--slate-900); margin-bottom: 8px;">Your cart is empty</h2>
                <p style="color: var(--slate-500); margin-bottom: 24px;">Looks like you haven't added any delicious food yet!</p>
                <a href="${pageContext.request.contextPath}/" class="fc-btn fc-btn-primary" style="padding: 12px 28px; font-size: 15px;">
                    <i class="fa-solid fa-utensils"></i> Explore Menu Now
                </a>
            </div>
        <% } else { %>
            <div style="display: grid; grid-template-columns: 1.8fr 1.2fr; gap: 32px; align-items: start;">
                
                <!-- CART ITEMS LIST -->
                <div style="background: #FFFFFF; border-radius: var(--radius-lg); border: 1px solid var(--border-color); box-shadow: var(--shadow-sm); padding: 24px;">
                    <% for (CartItem item : cartItems) { 
                        String imgUrl = item.getFoodImage() != null ? item.getFoodImage() : "https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=160";
                    %>
                        <div style="display: flex; align-items: center; justify-content: space-between; padding: 20px 0; border-bottom: 1px solid var(--slate-100); gap: 16px;">
                            <img src="<%= imgUrl %>" style="width: 72px; height: 72px; border-radius: var(--radius-md); object-fit: cover;" alt="<%= item.getFoodName() %>">
                            
                            <div style="flex: 1;">
                                <h3 style="font-size: 16px; font-weight: 700; color: var(--slate-900); margin-bottom: 4px;"><%= item.getFoodName() %></h3>
                                <div style="font-size: 13px; color: var(--slate-500); margin-bottom: 4px;">From: <%= item.getRestaurantName() != null ? item.getRestaurantName() : "Spice Hub" %></div>
                                <div style="font-size: 14px; font-weight: 700; color: var(--brand-primary);">₹<%= item.getPrice() %> each</div>
                            </div>

                            <!-- Quantity Adjuster Controls -->
                            <div style="display: flex; align-items: center; gap: 8px;">
                                <form action="${pageContext.request.contextPath}/customer/cart/decrease" method="POST" style="margin: 0;">
                                    <input type="hidden" name="cartItemId" value="<%= item.getId() %>">
                                    <button type="submit" style="width: 32px; height: 32px; border-radius: 50%; border: 1px solid var(--border-color); background: white; font-weight: 700; cursor: pointer; display: flex; align-items: center; justify-content: center;" title="Decrease quantity">−</button>
                                </form>

                                <span style="font-weight: 700; font-size: 15px; min-width: 24px; text-align: center;"><%= item.getQuantity() %></span>

                                <form action="${pageContext.request.contextPath}/customer/cart/increase" method="POST" style="margin: 0;">
                                    <input type="hidden" name="cartItemId" value="<%= item.getId() %>">
                                    <button type="submit" style="width: 32px; height: 32px; border-radius: 50%; border: 1px solid var(--brand-primary); background: #FFF1EE; color: var(--brand-primary); font-weight: 700; cursor: pointer; display: flex; align-items: center; justify-content: center;" title="Increase quantity">+</button>
                                </form>
                            </div>

                            <div style="font-size: 16px; font-weight: 800; color: var(--slate-900); min-width: 70px; text-align: right;">
                                ₹<%= item.getItemSubtotal() %>
                            </div>

                            <form action="${pageContext.request.contextPath}/customer/cart/remove" method="POST" style="margin: 0;">
                                <input type="hidden" name="cartItemId" value="<%= item.getId() %>">
                                <button type="submit" style="background: none; border: none; color: var(--slate-400); cursor: pointer; font-size: 16px; padding: 4px;" title="Remove dish">
                                    <i class="fa-regular fa-trash-can"></i>
                                </button>
                            </form>
                        </div>
                    <% } %>
                </div>

                <!-- ORDER SUMMARY SIDEBAR -->
                <div style="background: #FFFFFF; border-radius: var(--radius-lg); border: 1px solid var(--border-color); box-shadow: var(--shadow-sm); padding: 28px;">
                    <h2 style="font-size: 18px; font-weight: 800; color: var(--slate-900); margin-bottom: 20px;">Bill Summary</h2>
                    
                    <div style="display: flex; justify-content: space-between; margin-bottom: 12px; font-size: 14px; color: var(--slate-600);">
                        <span>Item Subtotal</span>
                        <span style="font-weight: 700; color: var(--slate-900);">₹<%= subtotal %></span>
                    </div>
                    
                    <div style="display: flex; justify-content: space-between; margin-bottom: 12px; font-size: 14px; color: var(--slate-600);">
                        <span>Delivery Fee</span>
                        <span style="font-weight: 700; color: var(--slate-900);">₹<%= deliveryFee %></span>
                    </div>

                    <div style="display: flex; justify-content: space-between; margin-bottom: 18px; font-size: 14px; color: var(--slate-600);">
                        <span>Platform & Taxes (5%)</span>
                        <span style="font-weight: 700; color: var(--slate-900);">₹<%= tax %></span>
                    </div>

                    <% if (discount.compareTo(BigDecimal.ZERO) > 0) { %>
                    <div style="display: flex; justify-content: space-between; margin-bottom: 18px; font-size: 14px; color: var(--veg-color);">
                        <span>Festival Discount</span>
                        <span style="font-weight: 700;">-₹<%= discount %></span>
                    </div>
                    <% } %>

                    <div style="height: 1px; background: var(--border-color); margin: 18px 0;"></div>

                    <div style="display: flex; justify-content: space-between; margin-bottom: 24px; font-size: 18px; font-weight: 800; color: var(--slate-900);">
                        <span>To Pay</span>
                        <span style="color: var(--brand-primary); font-size: 22px;">₹<%= total %></span>
                    </div>

                    <a href="${pageContext.request.contextPath}/customer/checkout" class="fc-btn fc-btn-primary" style="width: 100%; justify-content: center; padding: 14px; font-size: 16px; margin-bottom: 12px;">
                        Proceed to Checkout <i class="fa-solid fa-arrow-right"></i>
                    </a>

                    <a href="${pageContext.request.contextPath}/" class="fc-btn fc-btn-ghost" style="width: 100%; justify-content: center; font-size: 14px;">
                        <i class="fa-solid fa-plus"></i> Add More Items
                    </a>
                </div>

            </div>
        <% } %>
    </div>

    <script src="${pageContext.request.contextPath}/js/theme.js"></script>
</body>
</html>
