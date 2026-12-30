-- =====================================================================
-- FoodieHub - Phase 2: Sample Data
-- Run schema.sql FIRST, then run this file once on an empty foodiehub_db.
--
-- IMPORTANT SECURITY NOTE ABOUT PASSWORDS:
-- Demo user rows below intentionally use a non-login placeholder string
-- (never plain-text passwords!). In Phase 3/5 we will run a small Java
-- BCrypt seeder (using org.mindrot.jbcrypt.BCrypt) to populate real
-- BCrypt password hashes for these demo accounts, and new registrations
-- will hash passwords automatically inside RegisterServlet.
-- =====================================================================

USE foodiehub_db;

-- ---------------------------------------------------------------------
-- 1. SAMPLE USERS (1 System Admin, 2 Restaurant Admins, 1 Customer)
-- ---------------------------------------------------------------------
INSERT INTO users (full_name, email, password_hash, phone, address, role, is_active) VALUES
('FoodieHub Admin',  'admin@foodiehub.com',    'BCRYPT_HASH_PENDING_SEED', '9000000001', 'FoodieHub HQ, Bengaluru',          'SYSTEM_ADMIN',     TRUE),
('Rajesh Sharma',    'spice@foodiehub.com',    'BCRYPT_HASH_PENDING_SEED', '9000000002', '12 MG Road, Bengaluru',            'RESTAURANT_ADMIN', TRUE),
('Ananya Verma',     'slice@foodiehub.com',    'BCRYPT_HASH_PENDING_SEED', '9000000003', '45 Indiranagar 100ft Rd, Bengaluru','RESTAURANT_ADMIN', TRUE),
('Aarav Patel',      'customer@foodiehub.com', 'BCRYPT_HASH_PENDING_SEED', '9000000004', '221B Koramangala 4th Block, Bengaluru', 'CUSTOMER',    TRUE);

-- ---------------------------------------------------------------------
-- 2. SAMPLE RESTAURANTS (Owned by the 2 Restaurant Admins above)
-- ---------------------------------------------------------------------
INSERT INTO restaurants (owner_id, name, description, cuisine_type, address, phone, image_url, rating, opening_hours, is_active) VALUES
(
    (SELECT user_id FROM users WHERE email = 'spice@foodiehub.com'),
    'Spice Garden',
    'Authentic North Indian curries, aromatic Hyderabadi biryani, and charcoal-grilled tandoori starters.',
    'North Indian, Biryani',
    '12 MG Road, Bengaluru',
    '080-41234567',
    'https://placehold.co/800x450/EA580C/FFFFFF?text=Spice+Garden',
    4.5,
    '11:00 AM - 11:00 PM',
    TRUE
),
(
    (SELECT user_id FROM users WHERE email = 'slice@foodiehub.com'),
    'Slice & Crust',
    'Wood-fired artisan pizzas, gourmet burgers, crispy fries, and rich shakes.',
    'Pizza, Burgers, Fast Food',
    '45 Indiranagar 100ft Rd, Bengaluru',
    '080-49876543',
    'https://placehold.co/800x450/1F2937/FFFFFF?text=Slice+%26+Crust',
    4.3,
    '10:30 AM - 11:30 PM',
    TRUE
);

-- ---------------------------------------------------------------------
-- 3. FOOD CATEGORIES
-- ---------------------------------------------------------------------
INSERT INTO food_categories (name, description, display_order) VALUES
('Biryani',   'Fragrant rice dishes slow-cooked with spices', 1),
('Curries',   'Rich gravies paired with naan or rice',        2),
('Starters',  'Crispy and grilled appetizers',                3),
('Pizza',     'Hand-tossed wood-fired pizzas',                4),
('Burgers',   'Juicy grilled burgers and combos',             5),
('Desserts',  'Sweet treats and refreshing beverages',        6);

-- ---------------------------------------------------------------------
-- 4. FOOD ITEMS (Spice Garden)
-- ---------------------------------------------------------------------
INSERT INTO food_items (restaurant_id, category_id, name, description, price, image_url, is_veg, is_available) VALUES
(
    (SELECT restaurant_id FROM restaurants WHERE name = 'Spice Garden'),
    (SELECT category_id FROM food_categories WHERE name = 'Biryani'),
    'Hyderabadi Chicken Biryani',
    'Slow-cooked basmati rice layered with spiced chicken, saffron, and caramelized onions.',
    320.00,
    'https://placehold.co/600x400/EA580C/FFFFFF?text=Chicken+Biryani',
    FALSE,
    TRUE
),
(
    (SELECT restaurant_id FROM restaurants WHERE name = 'Spice Garden'),
    (SELECT category_id FROM food_categories WHERE name = 'Biryani'),
    'Subz Dum Biryani',
    'Aromatic vegetable biryani served with chilled mint raita.',
    250.00,
    'https://placehold.co/600x400/16A34A/FFFFFF?text=Veg+Biryani',
    TRUE,
    TRUE
),
(
    (SELECT restaurant_id FROM restaurants WHERE name = 'Spice Garden'),
    (SELECT category_id FROM food_categories WHERE name = 'Curries'),
    'Paneer Butter Masala',
    'Soft cottage cheese cubes simmered in a creamy tomato-cashew gravy.',
    280.00,
    'https://placehold.co/600x400/EA580C/FFFFFF?text=Paneer+Butter+Masala',
    TRUE,
    TRUE
),
(
    (SELECT restaurant_id FROM restaurants WHERE name = 'Spice Garden'),
    (SELECT category_id FROM food_categories WHERE name = 'Curries'),
    'Butter Chicken',
    'Tandoor-roasted chicken in rich buttery makhani sauce.',
    340.00,
    'https://placehold.co/600x400/DC2626/FFFFFF?text=Butter+Chicken',
    FALSE,
    TRUE
),
(
    (SELECT restaurant_id FROM restaurants WHERE name = 'Spice Garden'),
    (SELECT category_id FROM food_categories WHERE name = 'Starters'),
    'Paneer Tikka',
    'Char-grilled marinated paneer cubes with bell peppers and mint chutney.',
    240.00,
    'https://placehold.co/600x400/16A34A/FFFFFF?text=Paneer+Tikka',
    TRUE,
    TRUE
),
(
    (SELECT restaurant_id FROM restaurants WHERE name = 'Spice Garden'),
    (SELECT category_id FROM food_categories WHERE name = 'Desserts'),
    'Gulab Jamun (2 pcs)',
    'Warm milk dumplings soaked in cardamom and rose syrup.',
    95.00,
    'https://placehold.co/600x400/B45309/FFFFFF?text=Gulab+Jamun',
    TRUE,
    TRUE
);

-- ---------------------------------------------------------------------
-- 5. FOOD ITEMS (Slice & Crust)
-- ---------------------------------------------------------------------
INSERT INTO food_items (restaurant_id, category_id, name, description, price, image_url, is_veg, is_available) VALUES
(
    (SELECT restaurant_id FROM restaurants WHERE name = 'Slice & Crust'),
    (SELECT category_id FROM food_categories WHERE name = 'Pizza'),
    'Margherita Pizza',
    'Classic San Marzano tomato sauce, fresh mozzarella, and sweet basil.',
    299.00,
    'https://placehold.co/600x400/16A34A/FFFFFF?text=Margherita+Pizza',
    TRUE,
    TRUE
),
(
    (SELECT restaurant_id FROM restaurants WHERE name = 'Slice & Crust'),
    (SELECT category_id FROM food_categories WHERE name = 'Pizza'),
    'Pepperoni Feast Pizza',
    'Loaded with smoky chicken pepperoni and bubbling mozzarella cheese.',
    429.00,
    'https://placehold.co/600x400/DC2626/FFFFFF?text=Pepperoni+Pizza',
    FALSE,
    TRUE
),
(
    (SELECT restaurant_id FROM restaurants WHERE name = 'Slice & Crust'),
    (SELECT category_id FROM food_categories WHERE name = 'Pizza'),
    'Farmhouse Veggie Pizza',
    'Bell peppers, mushrooms, olives, sweet corn, and onions on thin crust.',
    349.00,
    'https://placehold.co/600x400/16A34A/FFFFFF?text=Farmhouse+Pizza',
    TRUE,
    TRUE
),
(
    (SELECT restaurant_id FROM restaurants WHERE name = 'Slice & Crust'),
    (SELECT category_id FROM food_categories WHERE name = 'Burgers'),
    'Crispy Veg Burger',
    'Golden herb patty with lettuce, tomatoes, cheese, and house mayo.',
    169.00,
    'https://placehold.co/600x400/16A34A/FFFFFF?text=Crispy+Veg+Burger',
    TRUE,
    TRUE
),
(
    (SELECT restaurant_id FROM restaurants WHERE name = 'Slice & Crust'),
    (SELECT category_id FROM food_categories WHERE name = 'Burgers'),
    'Classic Chicken Smash Burger',
    'Juicy smashed chicken patty, cheddar cheese, pickles, and chipotle sauce.',
    229.00,
    'https://placehold.co/600x400/DC2626/FFFFFF?text=Chicken+Burger',
    FALSE,
    TRUE
),
(
    (SELECT restaurant_id FROM restaurants WHERE name = 'Slice & Crust'),
    (SELECT category_id FROM food_categories WHERE name = 'Starters'),
    'Peri-Peri Masala Fries',
    'Crispy skin-on fries tossed in tangy peri-peri spice blend.',
    129.00,
    'https://placehold.co/600x400/EA580C/FFFFFF?text=Peri+Peri+Fries',
    TRUE,
    TRUE
),
(
    (SELECT restaurant_id FROM restaurants WHERE name = 'Slice & Crust'),
    (SELECT category_id FROM food_categories WHERE name = 'Desserts'),
    'Belgian Chocolate Brownie',
    'Fudgy dark chocolate brownie served warm.',
    149.00,
    'https://placehold.co/600x400/1F2937/FFFFFF?text=Choco+Brownie',
    TRUE,
    TRUE
);

-- ---------------------------------------------------------------------
-- 6. SAMPLE ORDERS (So dashboards have initial history right away)
-- ---------------------------------------------------------------------
INSERT INTO orders (user_id, restaurant_id, subtotal, delivery_fee, total_amount, delivery_address, payment_method, payment_status, status, special_instructions)
VALUES (
    (SELECT user_id FROM users WHERE email = 'customer@foodiehub.com'),
    (SELECT restaurant_id FROM restaurants WHERE name = 'Spice Garden'),
    600.00,
    40.00,
    640.00,
    '221B Koramangala 4th Block, Bengaluru',
    'UPI',
    'PAID',
    'DELIVERED',
    'Less spicy please'
);

SET @sample_order_1 = LAST_INSERT_ID();

INSERT INTO order_items (order_id, food_id, item_name, unit_price, quantity, line_total) VALUES
(@sample_order_1, (SELECT food_id FROM food_items WHERE name = 'Hyderabadi Chicken Biryani'), 'Hyderabadi Chicken Biryani', 320.00, 1, 320.00),
(@sample_order_1, (SELECT food_id FROM food_items WHERE name = 'Paneer Butter Masala'),       'Paneer Butter Masala',       280.00, 1, 280.00);

INSERT INTO orders (user_id, restaurant_id, subtotal, delivery_fee, total_amount, delivery_address, payment_method, payment_status, status, special_instructions)
VALUES (
    (SELECT user_id FROM users WHERE email = 'customer@foodiehub.com'),
    (SELECT restaurant_id FROM restaurants WHERE name = 'Slice & Crust'),
    428.00,
    40.00,
    468.00,
    '221B Koramangala 4th Block, Bengaluru',
    'COD',
    'PENDING',
    'PREPARING',
    'Ring the bell twice'
);

SET @sample_order_2 = LAST_INSERT_ID();

INSERT INTO order_items (order_id, food_id, item_name, unit_price, quantity, line_total) VALUES
(@sample_order_2, (SELECT food_id FROM food_items WHERE name = 'Margherita Pizza'),      'Margherita Pizza',      299.00, 1, 299.00),
(@sample_order_2, (SELECT food_id FROM food_items WHERE name = 'Peri-Peri Masala Fries'), 'Peri-Peri Masala Fries', 129.00, 1, 129.00);
