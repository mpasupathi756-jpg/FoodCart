# Cart Rules

## Restaurant Constraint
**Rule Selected:** Single-Restaurant Cart

**Description:**
To simplify order processing and delivery logistics, a customer's cart can only contain food items from a single restaurant at a time. 

**Behavior:**
When a customer attempts to add a food item from Restaurant B while their cart already contains items from Restaurant A, the system will reject the action and display the following message:
"Your cart contains items from another restaurant. Clear the cart before adding this item."

This prevents silently deleting the user's selected items and gives them explicit control over their cart state.
