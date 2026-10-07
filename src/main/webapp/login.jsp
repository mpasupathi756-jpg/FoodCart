<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Log In — FoodCart</title>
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
                <a href="${pageContext.request.contextPath}/register.jsp" class="fc-btn fc-btn-primary">
                    Create Account
                </a>
            </div>
        </div>
    </header>

    <!-- AUTH CARD CONTAINER -->
    <div class="fc-auth-wrapper">
        <div class="fc-auth-card">
            <div class="fc-auth-header">
                <div class="fc-logo-badge" style="margin: 0 auto 16px; width: 44px; height: 44px; font-size: 20px;">
                    <i class="fa-solid fa-fire-burner"></i>
                </div>
                <h2>Welcome Back</h2>
                <p class="fc-auth-subtitle">Log in to FoodCart to order your favorite dishes</p>
            </div>

            <% if (request.getAttribute("error") != null) { %>
                <div class="fc-alert fc-alert-danger">
                    <i class="fa-solid fa-circle-exclamation"></i> <%= request.getAttribute("error") %>
                </div>
            <% } %>
            <% if (request.getParameter("error") != null) { %>
                <div class="fc-alert fc-alert-danger">
                    <i class="fa-solid fa-circle-exclamation"></i> <%= request.getParameter("error") %>
                </div>
            <% } %>
            <% if (request.getParameter("success") != null) { %>
                <div class="fc-alert fc-alert-success">
                    <i class="fa-solid fa-circle-check"></i> <%= request.getParameter("success") %>
                </div>
            <% } %>

            <!-- MULTI-USER ROLE TABS -->
            <div class="fc-role-tabs">
                <button type="button" class="fc-role-tab active" id="tabCustomer" onclick="selectRole('CUSTOMER')">
                    <i class="fa-solid fa-user"></i> Customer
                </button>
                <button type="button" class="fc-role-tab" id="tabRestaurant" onclick="selectRole('RESTAURANT')">
                    <i class="fa-solid fa-utensils"></i> Restaurant
                </button>
                <button type="button" class="fc-role-tab" id="tabAdmin" onclick="selectRole('ADMIN')">
                    <i class="fa-solid fa-shield-halved"></i> Admin
                </button>
            </div>

            <!-- Pre-filled Fast Login 1-Click Buttons -->
            <div style="margin-bottom: 20px;">
                <span style="font-size: 11.5px; font-weight: 700; color: var(--muted); text-transform: uppercase; letter-spacing: 0.5px; display: block; margin-bottom: 8px;">
                    ⚡ 1-Click Fast Login (Instant Demo):
                </span>
                <div style="display: flex; flex-direction: column; gap: 8px;">
                    <button type="button" class="fc-quick-btn" onclick="quickFill('customer@example.com', 'customer123', 'CUSTOMER')">
                        <span><strong>👤 Demo Customer</strong> <small style="color: var(--muted);">(Browse & Order)</small></span>
                        <span style="color: var(--primary); font-weight: 700;">Fill →</span>
                    </button>
                    <button type="button" class="fc-quick-btn" onclick="quickFill('owner@spicehub.com', 'owner123', 'RESTAURANT')">
                        <span><strong>🍳 Demo Restaurant</strong> <small style="color: var(--muted);">(Kitchen Hub)</small></span>
                        <span style="color: var(--primary); font-weight: 700;">Fill →</span>
                    </button>
                    <button type="button" class="fc-quick-btn" onclick="quickFill('admin@foodcart.com', 'admin123', 'ADMIN')">
                        <span><strong>🛡️ System Admin</strong> <small style="color: var(--muted);">(Command Center)</small></span>
                        <span style="color: var(--primary); font-weight: 700;">Fill →</span>
                    </button>
                </div>
            </div>

            <form action="${pageContext.request.contextPath}/login" method="POST" id="loginForm">
                <div class="fc-form-group">
                    <label class="fc-form-label">Email Address</label>
                    <input type="email" name="email" id="emailInput" class="fc-form-control" placeholder="name@example.com" value="customer@example.com" required autofocus>
                </div>

                <div class="fc-form-group">
                    <label class="fc-form-label" style="display: flex; justify-content: space-between;">
                        <span>Password</span>
                        <span id="togglePwBtn" style="color: var(--primary); font-size: 12px; cursor: pointer; font-weight: 600;">Show</span>
                    </label>
                    <input type="password" name="password" id="passwordInput" class="fc-form-control" placeholder="Enter your password" value="customer123" required>
                </div>

                <button type="submit" class="fc-btn-submit" style="margin-top: 10px;">
                    Continue to Account <i class="fa-solid fa-arrow-right"></i>
                </button>
            </form>

            <p style="text-align: center; font-size: 13px; color: var(--slate-500); margin-top: 22px;">
                Don't have an account? <a href="${pageContext.request.contextPath}/register.jsp" style="color: var(--brand-primary); font-weight: 700;">Sign up</a>
            </p>
        </div>
    </div>

    <script>
        function selectRole(role) {
            document.querySelectorAll('.fc-role-tab').forEach(t => t.classList.remove('active'));
            if (role === 'CUSTOMER') {
                document.getElementById('tabCustomer').classList.add('active');
                document.getElementById('emailInput').value = 'customer@example.com';
                document.getElementById('passwordInput').value = 'customer123';
            } else if (role === 'RESTAURANT') {
                document.getElementById('tabRestaurant').classList.add('active');
                document.getElementById('emailInput').value = 'owner@spicehub.com';
                document.getElementById('passwordInput').value = 'owner123';
            } else if (role === 'ADMIN') {
                document.getElementById('tabAdmin').classList.add('active');
                document.getElementById('emailInput').value = 'admin@foodcart.com';
                document.getElementById('passwordInput').value = 'admin123';
            }
        }

        function quickFill(email, pw, role) {
            document.getElementById('emailInput').value = email;
            document.getElementById('passwordInput').value = pw;
            document.querySelectorAll('.fc-role-tab').forEach(t => t.classList.remove('active'));
            if (role === 'CUSTOMER') document.getElementById('tabCustomer').classList.add('active');
            if (role === 'RESTAURANT') document.getElementById('tabRestaurant').classList.add('active');
            if (role === 'ADMIN') document.getElementById('tabAdmin').classList.add('active');
        }

        const togglePwBtn = document.getElementById('togglePwBtn');
        const pwInput = document.getElementById('passwordInput');
        if (togglePwBtn && pwInput) {
            togglePwBtn.addEventListener('click', function() {
                if (pwInput.type === 'password') {
                    pwInput.type = 'text';
                    togglePwBtn.innerText = 'Hide';
                } else {
                    pwInput.type = 'password';
                    togglePwBtn.innerText = 'Show';
                }
            });
        }
    </script>

    <script src="${pageContext.request.contextPath}/js/theme.js"></script>
</body>
</html>
