<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Account — FoodCart</title>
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
                <a href="${pageContext.request.contextPath}/login.jsp" class="fc-btn fc-btn-ghost">
                    Log In
                </a>
            </div>
        </div>
    </header>

    <!-- AUTH CARD CONTAINER -->
    <div class="fc-auth-wrapper">
        <div class="fc-auth-card" style="max-width: 480px;">
            <div class="fc-auth-header">
                <div class="fc-logo-badge" style="margin: 0 auto 16px; width: 44px; height: 44px; font-size: 20px;">
                    <i class="fa-solid fa-fire-burner"></i>
                </div>
                <h2>Create Your Account</h2>
                <p class="fc-auth-subtitle">Join FoodCart to discover delicious gourmet meals</p>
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

            <form action="${pageContext.request.contextPath}/register" method="POST">
                <div class="fc-form-group">
                    <label class="fc-form-label">Full Name</label>
                    <input type="text" name="name" class="fc-form-control" placeholder="e.g. John Doe" required autofocus>
                </div>

                <div class="fc-form-group">
                    <label class="fc-form-label">Email Address</label>
                    <input type="email" name="email" class="fc-form-control" placeholder="name@example.com" required>
                </div>

                <div class="fc-form-group">
                    <label class="fc-form-label">Phone Number</label>
                    <input type="tel" name="phone" pattern="[0-9]{10}" class="fc-form-control" placeholder="10-digit mobile number" required>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 14px;">
                    <div class="fc-form-group">
                        <label class="fc-form-label">Password</label>
                        <input type="password" name="password" class="fc-form-control" placeholder="Min 6 chars" required>
                    </div>
                    <div class="fc-form-group">
                        <label class="fc-form-label">Confirm Password</label>
                        <input type="password" name="confirmPassword" class="fc-form-control" placeholder="Re-enter password" required>
                    </div>
                </div>

                <div class="fc-form-group">
                    <label class="fc-form-label">I Want To Join As</label>
                    <select name="role" class="fc-form-control" style="cursor: pointer;" required>
                        <option value="CUSTOMER" <%= "CUSTOMER".equals(request.getParameter("role")) ? "selected" : "" %>>Food Customer</option>
                        <option value="RESTAURANT" <%= "RESTAURANT".equals(request.getParameter("role")) ? "selected" : "" %>>Restaurant Partner</option>
                    </select>
                </div>

                <button type="submit" class="fc-btn-submit" style="margin-top: 10px;">
                    Create Account <i class="fa-solid fa-arrow-right"></i>
                </button>
            </form>

            <p style="text-align: center; font-size: 13px; color: var(--slate-500); margin-top: 20px;">
                Already have an account? <a href="${pageContext.request.contextPath}/login.jsp" style="color: var(--brand-primary); font-weight: 700;">Log in</a>
            </p>
        </div>
    </div>

    <script src="${pageContext.request.contextPath}/js/theme.js"></script>
</body>
</html>
