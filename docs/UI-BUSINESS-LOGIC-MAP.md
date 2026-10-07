# UI Business Logic Map

- **Authentication**: `LoginServlet` handles session creation and validation.
- **Cart**: `CartServlet` handles adding items, managed by `CartService` ensuring items belong to only one restaurant.
- **Checkout**: `CheckoutServlet` handles transactional order placement (`OrderService`).
- **Dashboard**: Handled by conditional JSP routing based on session role.
