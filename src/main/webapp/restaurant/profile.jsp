<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.foodcart.model.Restaurant" %>
<%
    Restaurant r = (Restaurant) request.getAttribute("restaurant");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Restaurant Profile - FoodCart</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f4f4f4; margin: 0; padding: 0; }
        .navbar { background: #dc3545; color: white; padding: 15px; display: flex; justify-content: space-between; align-items: center; }
        .navbar a { color: white; text-decoration: none; margin-left: 15px; font-weight: bold; }
        .container { max-width: 600px; margin: 30px auto; background: white; padding: 30px; border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
        input, textarea, select { width: 100%; padding: 10px; margin: 10px 0; border: 1px solid #ccc; border-radius: 5px; box-sizing: border-box; }
        .btn { width: 100%; padding: 10px; background-color: #28a745; color: white; border: none; border-radius: 5px; cursor: pointer; font-weight: bold; }
        .btn:hover { background-color: #1e7e34; }
        .error { color: red; text-align: center; }
        .success { color: green; text-align: center; }
        .logout-btn { background: #343a40; padding: 8px 12px; border: none; color: white; cursor: pointer; border-radius: 5px; }
    </style>
</head>
<body>
    <div class="navbar">
        <h2>🍕 FoodCart - Restaurant Portal</h2>
        <div>
            <a href="${pageContext.request.contextPath}/restaurant/dashboard.jsp">Dashboard</a>
            <a href="${pageContext.request.contextPath}/restaurant/profile">Profile</a>
            <a href="${pageContext.request.contextPath}/restaurant/food">Food Items</a>
            <form action="${pageContext.request.contextPath}/logout" method="POST" style="display:inline;">
                <button type="submit" class="logout-btn" style="margin-left: 15px;">Logout</button>
            </form>
        </div>
    </div>

    <div class="container">
        <h2>Restaurant Profile</h2>
        <% if(request.getAttribute("error") != null) { %> <div class="error"><%= request.getAttribute("error") %></div> <% } %>
        <% if(request.getParameter("error") != null) { %> <div class="error"><%= request.getParameter("error") %></div> <% } %>
        <% if(request.getParameter("success") != null) { %> <div class="success"><%= request.getParameter("success") %></div> <% } %>

        <form action="${pageContext.request.contextPath}/restaurant/profile" method="POST">
            <label>Restaurant Name</label>
            <input type="text" name="restaurantName" value="<%= r != null ? r.getRestaurantName() : "" %>" required>

            <label>Description</label>
            <textarea name="description" rows="3"><%= r != null && r.getDescription() != null ? r.getDescription() : "" %></textarea>

            <label>Address</label>
            <input type="text" name="address" value="<%= r != null ? r.getAddress() : "" %>" required>

            <label>Phone Number</label>
            <input type="text" name="phone" value="<%= r != null ? r.getPhone() : "" %>" required>

            <label>Image URL (Optional)</label>
            <input type="text" name="image" value="<%= r != null && r.getImage() != null ? r.getImage() : "" %>">

            <label>Status</label>
            <select name="status">
                <option value="ACTIVE" <%= r != null && "ACTIVE".equals(r.getStatus()) ? "selected" : "" %>>Active</option>
                <option value="INACTIVE" <%= r != null && "INACTIVE".equals(r.getStatus()) ? "selected" : "" %>>Inactive</option>
            </select>

            <button type="submit" class="btn">Save Profile</button>
        </form>
    </div>
</body>
</html>
