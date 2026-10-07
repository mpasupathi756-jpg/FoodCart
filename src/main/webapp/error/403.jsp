<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>403 Forbidden</title>
    <style>
        body { font-family: Arial, sans-serif; text-align: center; padding: 50px; background-color: #f8f9fa;}
        h1 { color: #dc3545; }
        a { color: #007bff; text-decoration: none; }
    </style>
</head>
<body>
    <h1>403 Forbidden</h1>
    <p>You do not have permission to access this page.</p>
    <a href="${pageContext.request.contextPath}/login">Go to Login</a>
</body>
</html>
