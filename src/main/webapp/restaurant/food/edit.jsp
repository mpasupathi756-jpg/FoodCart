<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.foodcart.model.Category" %>
<%@ page import="com.foodcart.model.FoodItem" %>
<%@ page import="com.foodcart.model.Nutrition" %>
<%
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    FoodItem food = (FoodItem) request.getAttribute("food");
    Nutrition nutrition = (Nutrition) request.getAttribute("nutrition");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Food - FoodCart</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f4f4f4; margin: 0; padding: 0; }
        .navbar { background: #dc3545; color: white; padding: 15px; display: flex; justify-content: space-between; align-items: center; }
        .navbar a { color: white; text-decoration: none; margin-left: 15px; font-weight: bold; }
        .container { max-width: 600px; margin: 30px auto; background: white; padding: 30px; border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
        input[type="text"], input[type="number"], select, textarea { width: 100%; padding: 10px; margin: 10px 0; border: 1px solid #ccc; border-radius: 5px; box-sizing: border-box; }
        .btn { width: 100%; padding: 10px; background-color: #ffc107; color: black; border: none; border-radius: 5px; cursor: pointer; font-weight: bold; }
        .btn:hover { background-color: #e0a800; }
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
        <h2>Edit Food Item</h2>
        
        <form action="${pageContext.request.contextPath}/restaurant/food/edit" method="POST">
            <input type="hidden" name="id" value="<%= food.getId() %>">
            
            <label>Food Name *</label>
            <input type="text" name="name" value="<%= food.getName() %>" required>

            <label>Description</label>
            <textarea name="description" rows="3"><%= food.getDescription() != null ? food.getDescription() : "" %></textarea>
            
            <label>Price (₹) *</label>
            <input type="number" step="0.01" min="0.01" name="price" value="<%= food.getPrice() %>" required>
            
            <label>Category *</label>
            <select name="categoryId" required>
                <% if(categories != null) {
                    for(Category c : categories) { %>
                    <option value="<%= c.getId() %>" <%= c.getId().equals(food.getCategoryId()) ? "selected" : "" %>><%= c.getName() %></option>
                <%  } } %>
            </select>
            
            <label>Image URL (Optional)</label>
            <input type="text" name="image" value="<%= food.getImage() != null ? food.getImage() : "" %>">
            
            <label>
                <input type="checkbox" name="available" <%= food.getAvailable() ? "checked" : "" %>> Available
            </label>
            
            <hr>
            <h3>Nutrition Facts (Optional)</h3>
            <label>Calories</label>
            <input type="number" name="calories" value="<%= nutrition != null && nutrition.getCalories() != null ? nutrition.getCalories() : "" %>">
            
            <label>Protein (g)</label>
            <input type="number" step="0.1" name="protein" value="<%= nutrition != null && nutrition.getProtein() != null ? nutrition.getProtein() : "" %>">
            
            <label>Carbohydrates (g)</label>
            <input type="number" step="0.1" name="carbohydrates" value="<%= nutrition != null && nutrition.getCarbohydrates() != null ? nutrition.getCarbohydrates() : "" %>">
            
            <label>Fat (g)</label>
            <input type="number" step="0.1" name="fat" value="<%= nutrition != null && nutrition.getFat() != null ? nutrition.getFat() : "" %>">
            
            <label>Fiber (g)</label>
            <input type="number" step="0.1" name="fiber" value="<%= nutrition != null && nutrition.getFiber() != null ? nutrition.getFiber() : "" %>">
            
            <label>Serving Size</label>
            <input type="text" name="servingSize" value="<%= nutrition != null && nutrition.getServingSize() != null ? nutrition.getServingSize() : "" %>">
            
            <br><br>
            <button type="submit" class="btn">Update Food</button>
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
