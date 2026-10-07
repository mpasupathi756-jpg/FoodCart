USE foodcart_db;

-- Admin user (Development only credentials)
INSERT INTO users (name, email, password, phone, role) VALUES 
('System Admin', 'admin@foodcart.com', 'admin123_DEV_TEST_ONLY', '1234567890', 'ADMIN');

-- Restaurant Owner user (Development only credentials)
INSERT INTO users (name, email, password, phone, role) VALUES 
('Restaurant Owner', 'owner@spicehub.com', 'owner123_DEV_TEST_ONLY', '0987654321', 'RESTAURANT');

-- Insert Restaurant
INSERT INTO restaurants (user_id, restaurant_name, description, address, phone) VALUES 
(2, 'Spice Hub', 'Authentic Indian Cuisine', '123 Curry Ave', '0987654321');

-- Categories
INSERT INTO categories (name, description) VALUES 
('Main Course', 'Hearty main dishes'),
('Appetizers', 'Starters and snacks');

-- Food Items
INSERT INTO food_items (restaurant_id, category_id, name, description, price) VALUES 
(1, 1, 'Chicken Tikka Masala', 'Creamy and spicy chicken curry', 12.99),
(1, 2, 'Vegetable Samosa', 'Crispy pastry filled with spiced potatoes', 4.99);

-- Nutrition
INSERT INTO nutrition (food_id, calories, protein, carbohydrates, fat, fiber, serving_size) VALUES 
(1, 550, 30.5, 20.0, 35.0, 2.0, '350g'),
(2, 250, 4.0, 30.0, 12.0, 3.0, '150g (2 pieces)');
