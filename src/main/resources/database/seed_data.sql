-- =====================================================
-- FoodCart Seed Data for Cloud Deployment
-- Run this AFTER schema.sql
-- =====================================================

-- Admin User (password: admin123)
INSERT IGNORE INTO users (name, email, password, phone, role) VALUES
('Admin', 'admin@foodcart.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh.2', '9999999999', 'ADMIN');

-- Restaurant Users (password: restaurant123)
INSERT IGNORE INTO users (name, email, password, phone, role) VALUES
('Spice Garden Owner', 'spice@foodcart.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh.2', '9876543210', 'RESTAURANT'),
('Pizza Palace Owner', 'pizza@foodcart.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh.2', '9876543211', 'RESTAURANT'),
('Burger Barn Owner', 'burger@foodcart.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh.2', '9876543212', 'RESTAURANT'),
('Sushi World Owner', 'sushi@foodcart.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh.2', '9876543213', 'RESTAURANT'),
('Wok Express Owner', 'wok@foodcart.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh.2', '9876543214', 'RESTAURANT');

-- Sample Customer (password: customer123)
INSERT IGNORE INTO users (name, email, password, phone, role) VALUES
('John Customer', 'john@example.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh.2', '9123456789', 'CUSTOMER'),
('Jane Doe', 'jane@example.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh.2', '9123456788', 'CUSTOMER');

-- Restaurants
INSERT IGNORE INTO restaurants (user_id, restaurant_name, description, address, phone, status) 
SELECT id, 'Spice Garden', 'Authentic Indian cuisine with rich flavors and spices', 'MG Road, Bangalore - 560001', '9876543210', 'ACTIVE'
FROM users WHERE email = 'spice@foodcart.com' LIMIT 1;

INSERT IGNORE INTO restaurants (user_id, restaurant_name, description, address, phone, status) 
SELECT id, 'Pizza Palace', 'Wood-fired Italian pizzas and pastas', 'Koramangala, Bangalore - 560034', '9876543211', 'ACTIVE'
FROM users WHERE email = 'pizza@foodcart.com' LIMIT 1;

INSERT IGNORE INTO restaurants (user_id, restaurant_name, description, address, phone, status) 
SELECT id, 'Burger Barn', 'Gourmet burgers with premium ingredients', 'Indiranagar, Bangalore - 560038', '9876543212', 'ACTIVE'
FROM users WHERE email = 'burger@foodcart.com' LIMIT 1;

INSERT IGNORE INTO restaurants (user_id, restaurant_name, description, address, phone, status) 
SELECT id, 'Sushi World', 'Fresh Japanese sushi and sashimi', 'UB City, Bangalore - 560001', '9876543213', 'ACTIVE'
FROM users WHERE email = 'sushi@foodcart.com' LIMIT 1;

INSERT IGNORE INTO restaurants (user_id, restaurant_name, description, address, phone, status) 
SELECT id, 'Wok Express', 'Fast Chinese street food and noodles', 'HSR Layout, Bangalore - 560102', '9876543214', 'ACTIVE'
FROM users WHERE email = 'wok@foodcart.com' LIMIT 1;

-- Food Categories
INSERT IGNORE INTO categories (name, description) VALUES
('Indian', 'Traditional Indian dishes'),
('Pizza', 'Italian pizza varieties'),
('Burgers', 'American style burgers'),
('Japanese', 'Sushi and Japanese cuisine'),
('Chinese', 'Chinese and Asian dishes'),
('Beverages', 'Drinks and juices'),
('Desserts', 'Sweet endings'),
('Starters', 'Appetizers and starters');

-- Food Items for Spice Garden (restaurant_id = 1)
INSERT IGNORE INTO food_items (restaurant_id, category_id, name, description, price, available) VALUES
(1, 1, 'Butter Chicken', 'Creamy tomato-based chicken curry', 320.00, TRUE),
(1, 1, 'Paneer Tikka Masala', 'Grilled cottage cheese in spiced gravy', 280.00, TRUE),
(1, 1, 'Dal Makhani', 'Slow-cooked black lentils in butter', 220.00, TRUE),
(1, 8, 'Samosa Chaat', 'Crispy samosas with chutneys', 120.00, TRUE),
(1, 6, 'Mango Lassi', 'Sweet yogurt drink with mango', 80.00, TRUE),
(1, 7, 'Gulab Jamun', 'Soft milk dumplings in sugar syrup', 90.00, TRUE),
(1, 1, 'Chicken Biryani', 'Fragrant basmati rice with spiced chicken', 380.00, TRUE),
(1, 1, 'Palak Paneer', 'Cottage cheese in spinach gravy', 260.00, TRUE);

-- Food Items for Pizza Palace (restaurant_id = 2)
INSERT IGNORE INTO food_items (restaurant_id, category_id, name, description, price, available) VALUES
(2, 2, 'Margherita Pizza', 'Classic tomato, mozzarella and basil', 350.00, TRUE),
(2, 2, 'Pepperoni Pizza', 'Loaded with premium pepperoni slices', 450.00, TRUE),
(2, 2, 'BBQ Chicken Pizza', 'Smoky BBQ sauce with grilled chicken', 480.00, TRUE),
(2, 2, 'Veggie Supreme Pizza', 'Garden fresh vegetables on herb crust', 380.00, TRUE),
(2, 8, 'Bruschetta', 'Toasted bread with tomatoes and herbs', 180.00, TRUE),
(2, 6, 'Lemonade', 'Fresh squeezed lemonade', 80.00, TRUE),
(2, 7, 'Tiramisu', 'Italian coffee dessert', 220.00, TRUE);

-- Food Items for Burger Barn (restaurant_id = 3)
INSERT IGNORE INTO food_items (restaurant_id, category_id, name, description, price, available) VALUES
(3, 3, 'Classic Beef Burger', 'Juicy beef patty with lettuce and tomato', 350.00, TRUE),
(3, 3, 'Chicken Crunch Burger', 'Crispy fried chicken with coleslaw', 320.00, TRUE),
(3, 3, 'Veggie Delight Burger', 'Plant-based patty with avocado', 290.00, TRUE),
(3, 3, 'Double Smash Burger', 'Double patty smash burger', 450.00, TRUE),
(3, 8, 'Loaded Fries', 'Crispy fries with cheese and jalapeños', 180.00, TRUE),
(3, 6, 'Chocolate Milkshake', 'Thick creamy chocolate milkshake', 150.00, TRUE),
(3, 7, 'Oreo Cheesecake', 'Baked Oreo cheesecake slice', 200.00, TRUE);

-- Food Items for Sushi World (restaurant_id = 4)
INSERT IGNORE INTO food_items (restaurant_id, category_id, name, description, price, available) VALUES
(4, 4, 'Salmon Nigiri (2pc)', 'Fresh salmon over seasoned rice', 280.00, TRUE),
(4, 4, 'California Roll (8pc)', 'Crab, avocado and cucumber roll', 320.00, TRUE),
(4, 4, 'Dragon Roll (8pc)', 'Shrimp tempura topped with avocado', 450.00, TRUE),
(4, 4, 'Vegetable Maki (6pc)', 'Cucumber and avocado roll', 220.00, TRUE),
(4, 8, 'Edamame', 'Steamed salted soybeans', 150.00, TRUE),
(4, 6, 'Green Tea', 'Traditional Japanese green tea', 80.00, TRUE),
(4, 7, 'Mochi Ice Cream', 'Japanese rice cake with ice cream', 180.00, TRUE);

-- Food Items for Wok Express (restaurant_id = 5)
INSERT IGNORE INTO food_items (restaurant_id, category_id, name, description, price, available) VALUES
(5, 5, 'Hakka Noodles', 'Stir-fried noodles with vegetables', 200.00, TRUE),
(5, 5, 'Chicken Fried Rice', 'Wok-tossed rice with chicken and eggs', 250.00, TRUE),
(5, 5, 'Kung Pao Chicken', 'Spicy chicken with peanuts and chilies', 320.00, TRUE),
(5, 5, 'Dim Sum Basket (4pc)', 'Steamed dumplings with dipping sauce', 280.00, TRUE),
(5, 8, 'Spring Rolls (3pc)', 'Crispy vegetable spring rolls', 150.00, TRUE),
(5, 6, 'Bubble Tea', 'Tapioca pearl milk tea', 150.00, TRUE),
(5, 7, 'Mango Pudding', 'Silky smooth mango dessert', 120.00, TRUE);
