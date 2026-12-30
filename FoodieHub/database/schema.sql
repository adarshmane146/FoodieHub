-- =====================================================================
-- FoodieHub - Phase 2: MySQL 8 Database Schema
-- Database Name: foodiehub_db
-- Engine: InnoDB (required for Foreign Keys and Transactions)
-- Charset: utf8mb4 (supports full Unicode including rupee symbol / emoji)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS foodiehub_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE foodiehub_db;

-- ---------------------------------------------------------------------
-- 1. USERS TABLE
-- Stores Customers, Restaurant Admins, and System Admins
-- Passwords MUST be stored as BCrypt hashes (never plain text).
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    user_id        INT AUTO_INCREMENT PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    email          VARCHAR(150) NOT NULL,
    password_hash  VARCHAR(255) NOT NULL,
    phone          VARCHAR(20),
    address        TEXT,
    role           ENUM('CUSTOMER', 'RESTAURANT_ADMIN', 'SYSTEM_ADMIN') NOT NULL DEFAULT 'CUSTOMER',
    is_active      BOOLEAN NOT NULL DEFAULT TRUE,
    created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uq_users_email UNIQUE (email),
    INDEX idx_users_role (role)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. RESTAURANTS TABLE
-- Each restaurant is linked to its owner (a RESTAURANT_ADMIN user).
-- This enforces ownership so admins can only manage their own restaurant.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS restaurants (
    restaurant_id  INT AUTO_INCREMENT PRIMARY KEY,
    owner_id       INT NOT NULL,
    name           VARCHAR(150) NOT NULL,
    description    TEXT,
    cuisine_type   VARCHAR(100),
    address        TEXT NOT NULL,
    phone          VARCHAR(20),
    image_url      VARCHAR(500),
    rating         DECIMAL(2,1) NOT NULL DEFAULT 4.0,
    opening_hours  VARCHAR(100) NOT NULL DEFAULT '09:00 AM - 11:00 PM',
    is_active      BOOLEAN NOT NULL DEFAULT TRUE,
    created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT chk_restaurants_rating CHECK (rating >= 0.0 AND rating <= 5.0),
    CONSTRAINT fk_restaurants_owner
        FOREIGN KEY (owner_id) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_restaurants_owner (owner_id),
    INDEX idx_restaurants_active (is_active)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. FOOD CATEGORIES TABLE
-- Reusable menu categories (e.g., Biryani, Pizza, Burgers, Desserts).
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS food_categories (
    category_id    INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(80) NOT NULL,
    description    VARCHAR(255),
    display_order  INT NOT NULL DEFAULT 0,

    CONSTRAINT uq_food_categories_name UNIQUE (name)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. FOOD ITEMS TABLE
-- Menu dishes belonging to a restaurant and category.
-- Prices are ALWAYS fetched from this table on the server.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS food_items (
    food_id        INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_id  INT NOT NULL,
    category_id    INT NOT NULL,
    name           VARCHAR(150) NOT NULL,
    description    TEXT,
    price          DECIMAL(10,2) NOT NULL,
    image_url      VARCHAR(500),
    is_veg         BOOLEAN NOT NULL DEFAULT TRUE,
    is_available   BOOLEAN NOT NULL DEFAULT TRUE,
    created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT chk_food_items_price CHECK (price >= 0.00),
    CONSTRAINT fk_food_items_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_food_items_category
        FOREIGN KEY (category_id) REFERENCES food_categories(category_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_food_items_restaurant (restaurant_id),
    INDEX idx_food_items_category (category_id),
    INDEX idx_food_items_available (is_available),
    INDEX idx_food_items_name (name)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 5. CART TABLE
-- One active shopping cart per customer (enforced by UNIQUE user_id).
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS cart (
    cart_id        INT AUTO_INCREMENT PRIMARY KEY,
    user_id        INT NOT NULL,
    restaurant_id  INT NULL,
    created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uq_cart_user UNIQUE (user_id),
    CONSTRAINT fk_cart_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_cart_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 6. CART ITEMS TABLE
-- No price column here intentionally! Subtotal is always calculated on
-- the server by joining food_items.price to prevent browser tampering.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS cart_items (
    cart_item_id   INT AUTO_INCREMENT PRIMARY KEY,
    cart_id        INT NOT NULL,
    food_id        INT NOT NULL,
    quantity       INT NOT NULL DEFAULT 1,
    added_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_cart_items_qty CHECK (quantity > 0),
    CONSTRAINT uq_cart_food UNIQUE (cart_id, food_id),
    CONSTRAINT fk_cart_items_cart
        FOREIGN KEY (cart_id) REFERENCES cart(cart_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_cart_items_food
        FOREIGN KEY (food_id) REFERENCES food_items(food_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 7. ORDERS TABLE
-- Customer orders with full status tracking matching project requirements.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS orders (
    order_id              INT AUTO_INCREMENT PRIMARY KEY,
    user_id               INT NOT NULL,
    restaurant_id         INT NOT NULL,
    subtotal              DECIMAL(10,2) NOT NULL,
    delivery_fee          DECIMAL(10,2) NOT NULL DEFAULT 40.00,
    total_amount          DECIMAL(10,2) NOT NULL,
    delivery_address      TEXT NOT NULL,
    payment_method        ENUM('COD', 'UPI', 'CARD') NOT NULL DEFAULT 'COD',
    payment_status        ENUM('PENDING', 'PAID', 'REFUNDED') NOT NULL DEFAULT 'PENDING',
    status                ENUM(
                              'PENDING',
                              'CONFIRMED',
                              'PREPARING',
                              'READY_FOR_PICKUP',
                              'OUT_FOR_DELIVERY',
                              'DELIVERED',
                              'CANCELLED'
                          ) NOT NULL DEFAULT 'PENDING',
    special_instructions  TEXT,
    ordered_at            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT chk_orders_amounts CHECK (
        subtotal >= 0.00 AND delivery_fee >= 0.00 AND total_amount >= 0.00
    ),
    CONSTRAINT fk_orders_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_orders_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_orders_user (user_id),
    INDEX idx_orders_restaurant (restaurant_id),
    INDEX idx_orders_status (status),
    INDEX idx_orders_ordered_at (ordered_at)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 8. ORDER ITEMS TABLE
-- Stores a snapshot of item_name and unit_price at the time of ordering
-- so past receipts never change if menu prices are later updated.
-- food_id uses ON DELETE SET NULL so deleting a dish preserves history.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS order_items (
    order_item_id  INT AUTO_INCREMENT PRIMARY KEY,
    order_id       INT NOT NULL,
    food_id        INT NULL,
    item_name      VARCHAR(150) NOT NULL,
    unit_price     DECIMAL(10,2) NOT NULL,
    quantity       INT NOT NULL,
    line_total     DECIMAL(10,2) NOT NULL,

    CONSTRAINT chk_order_items_values CHECK (
        unit_price >= 0.00 AND quantity > 0 AND line_total >= 0.00
    ),
    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_order_items_food
        FOREIGN KEY (food_id) REFERENCES food_items(food_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_order_items_order (order_id)
) ENGINE=InnoDB;
