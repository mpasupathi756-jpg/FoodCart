<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.foodcart.model.FoodItem" %>
<%
    List<FoodItem> foods = (List<FoodItem>) request.getAttribute("foods");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Food Items - FoodCart</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f4f4f4; margin: 0; padding: 0; }
        .navbar { background: #dc3545; color: white; padding: 15px; display: flex; justify-content: space-between; align-items: center; }
        .navbar a { color: white; text-decoration: none; margin-left: 15px; font-weight: bold; }
        .container { max-width: 1000px; margin: 30px auto; background: white; padding: 20px; border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        table, th, td { border: 1px solid #ddd; }
        th, td { padding: 12px; text-align: left; }
        th { background-color: #f8f9fa; }
        .btn { padding: 8px 12px; text-decoration: none; border-radius: 4px; color: white; font-size: 0.9em; display: inline-block; border: none; cursor: pointer; }
        .btn-add { background-color: #28a745; margin-bottom: 15px; }
        .btn-edit { background-color: #ffc107; color: black; }
        .btn-delete { background-color: #dc3545; }
        .btn-toggle { background-color: #17a2b8; }
        .error { color: red; }
        .success { color: green; }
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
        <h2>Manage Food Items</h2>
        <% if(request.getParameter("error") != null) { %> <p class="error"><%= request.getParameter("error") %></p> <% } %>
        <% if(request.getParameter("success") != null) { %> <p class="success"><%= request.getParameter("success") %></p> <% } %>

        <a href="${pageContext.request.contextPath}/restaurant/food/add" class="btn btn-add">+ Add New Food Item</a>
        
        <table>
            <thead>
                <tr>
                    <th>Name</th>
                    <th>Price</th>
                    <th>Available</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <% if(foods != null && !foods.isEmpty()) { 
                    for(FoodItem f : foods) { %>
                    <tr>
                        <td><%= f.getName() %></td>
                        <td>$<%= f.getPrice() %></td>
                        <td><%= f.getAvailable() ? "Yes" : "No" %></td>
                        <td>
                            <a href="${pageContext.request.contextPath}/restaurant/food/edit?id=<%= f.getId() %>" class="btn btn-edit">Edit</a>
                            
                            <form action="${pageContext.request.contextPath}/restaurant/food/toggle-availability" method="POST" style="display:inline;">
                                <input type="hidden" name="id" value="<%= f.getId() %>">
                                <input type="hidden" name="available" value="<%= !f.getAvailable() %>">
                                <button type="submit" class="btn btn-toggle"><%= f.getAvailable() ? "Disable" : "Enable" %></button>
                            </form>

                            <form action="${pageContext.request.contextPath}/restaurant/food/delete" method="POST" style="display:inline;" onsubmit="return confirm('Are you sure you want to delete this food item?');">
                                <input type="hidden" name="id" value="<%= f.getId() %>">
                                <button type="submit" class="btn btn-delete">Delete</button>
                            </form>
                        </td>
                    </tr>
                <%  } 
                   } else { %>
                    <tr>
                        <td colspan="4" style="text-align:center;">No food items found. Start adding some!</td>
                    </tr>
                <% } %>
            </tbody>
        </table>
    </div>
</body>
</html>
