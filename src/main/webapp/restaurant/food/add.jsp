<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.foodcart.model.Category" %>
<%
    List<Category> categories = (List<Category>) request.getAttribute("categories");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add Food - FoodCart</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f4f4f4; margin: 0; padding: 0; }
        .navbar { background: #dc3545; color: white; padding: 15px; display: flex; justify-content: space-between; align-items: center; }
        .navbar a { color: white; text-decoration: none; margin-left: 15px; font-weight: bold; }
        .container { max-width: 600px; margin: 30px auto; background: white; padding: 30px; border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
        input[type="text"], input[type="number"], select, textarea { width: 100%; padding: 10px; margin: 10px 0; border: 1px solid #ccc; border-radius: 5px; box-sizing: border-box; }
        .btn { width: 100%; padding: 10px; background-color: #28a745; color: white; border: none; border-radius: 5px; cursor: pointer; font-weight: bold; }
        .btn:hover { background-color: #1e7e34; }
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
        <h2>Add New Food Item</h2>
        
        <form action="${pageContext.request.contextPath}/restaurant/food/add" method="POST">
            <label>Food Name *</label>
            <input type="text" name="name" required>

            <label>Description</label>
            <textarea name="description" rows="3"></textarea>
            
            <label>Price ($) *</label>
            <input type="number" step="0.01" min="0.01" name="price" required>
            
            <label>Category *</label>
            <select name="categoryId" required>
                <option value="">-- Select Category --</option>
                <% if(categories != null) {
                    for(Category c : categories) { %>
                    <option value="<%= c.getId() %>"><%= c.getName() %></option>
                <%  } } %>
            </select>
            
            <label>Image URL (Optional)</label>
            <input type="text" name="image">
            
            <label>
                <input type="checkbox" name="available" checked> Available
            </label>
            
            <hr>
            <h3>Nutrition Facts (Optional)</h3>
            <label>Calories</label>
            <input type="number" name="calories">
            
            <label>Protein (g)</label>
            <input type="number" step="0.1" name="protein">
            
            <label>Carbohydrates (g)</label>
            <input type="number" step="0.1" name="carbohydrates">
            
            <label>Fat (g)</label>
            <input type="number" step="0.1" name="fat">
            
            <label>Fiber (g)</label>
            <input type="number" step="0.1" name="fiber">
            
            <label>Serving Size</label>
            <input type="text" name="servingSize" placeholder="e.g. 100g, 1 slice">
            
            <br><br>
            <button type="submit" class="btn">Add Food</button>
        </form>
    </div>
    
    <script>
        document.querySelector("form").addEventListener("submit", function(e) {
            let price = parseFloat(document.querySelector("input[name='price']").value);
            if (price <= 0) {
                alert("Price must be greater than zero.");
                e.preventDefault();
            }
            
            let calories = document.querySelector("input[name='calories']").value;
            if (calories !== "" && parseInt(calories) < 0) {
                alert("Calories cannot be negative.");
                e.preventDefault();
            }
        });
    </script>
</body>
</html>
