-- ============================================================
-- Retail Analytics SQL Case Study
-- Database: retail_db (PostgreSQL)
-- Author: Rawlings Muhinja
-- ============================================================
-- Run this file first to set up all tables and seed data.
-- Usage: psql -U postgres -d retail_db -f schema/setup.sql
-- ============================================================

DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS regions CASCADE;

-- Regions
CREATE TABLE regions (
    region_id   SERIAL PRIMARY KEY,
    region_name VARCHAR(50) NOT NULL,
    country     VARCHAR(50) NOT NULL DEFAULT 'Kenya'
);

INSERT INTO regions (region_name, country) VALUES
    ('Nairobi', 'Kenya'), ('Mombasa', 'Kenya'), ('Kisumu', 'Kenya'),
    ('Nakuru', 'Kenya'), ('Eldoret', 'Kenya'), ('Thika', 'Kenya');

-- Customers
CREATE TABLE customers (
    customer_id    SERIAL PRIMARY KEY,
    first_name     VARCHAR(50) NOT NULL,
    last_name      VARCHAR(50) NOT NULL,
    email          VARCHAR(100) UNIQUE NOT NULL,
    phone          VARCHAR(20),
    region_id      INT REFERENCES regions(region_id),
    customer_tier  VARCHAR(20) CHECK (customer_tier IN ('Bronze','Silver','Gold','Platinum')) DEFAULT 'Bronze',
    joined_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    is_active      BOOLEAN DEFAULT TRUE
);

INSERT INTO customers (first_name, last_name, email, phone, region_id, customer_tier, joined_date) VALUES
    ('James','Omondi','james.omondi@email.com','+254712001001',1,'Gold','2021-03-12'),
    ('Faith','Wanjiku','faith.wanjiku@email.com','+254712001002',1,'Platinum','2020-07-08'),
    ('Brian','Otieno','brian.otieno@email.com','+254712001003',2,'Silver','2022-01-15'),
    ('Grace','Muthoni','grace.muthoni@email.com','+254712001004',3,'Bronze','2023-05-20'),
    ('Kevin','Kamau','kevin.kamau@email.com','+254712001005',1,'Gold','2021-11-30'),
    ('Lilian','Achieng','lilian.achieng@email.com','+254712001006',4,'Silver','2022-08-14'),
    ('Patrick','Njoroge','patrick.njoroge@email.com','+254712001007',1,'Platinum','2019-06-01'),
    ('Mary','Chebet','mary.chebet@email.com','+254712001008',5,'Bronze','2023-09-10'),
    ('Samuel','Gitau','samuel.gitau@email.com','+254712001009',2,'Silver','2021-04-25'),
    ('Esther','Ndung\'u','esther.ndungu@email.com','+254712001010',6,'Gold','2020-12-03'),
    ('David','Mwangi','david.mwangi@email.com','+254712001011',1,'Silver','2022-03-17'),
    ('Agnes','Waweru','agnes.waweru@email.com','+254712001012',3,'Bronze','2023-02-28');

-- Categories
CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(60) NOT NULL,
    parent_id     INT REFERENCES categories(category_id)
);

INSERT INTO categories (category_name, parent_id) VALUES
    ('Electronics', NULL), ('Phones & Tablets', 1), ('Laptops & Computers', 1),
    ('Home & Kitchen', NULL), ('Appliances', 4), ('Cookware', 4),
    ('Fashion', NULL), ('Men', 7), ('Women', 7),
    ('Sports & Outdoor', NULL);

-- Products
CREATE TABLE products (
    product_id    SERIAL PRIMARY KEY,
    product_name  VARCHAR(120) NOT NULL,
    category_id   INT REFERENCES categories(category_id),
    unit_price    NUMERIC(10,2) NOT NULL,
    cost_price    NUMERIC(10,2) NOT NULL,
    stock_qty     INT NOT NULL DEFAULT 0,
    is_active     BOOLEAN DEFAULT TRUE
);

INSERT INTO products (product_name, category_id, unit_price, cost_price, stock_qty) VALUES
    ('Samsung Galaxy A54', 2, 35000, 27000, 80),
    ('iPhone 14', 2, 120000, 95000, 30),
    ('Infinix Hot 30', 2, 18000, 13000, 150),
    ('HP EliteBook 840', 3, 85000, 65000, 40),
    ('Lenovo IdeaPad 3', 3, 55000, 42000, 60),
    ('LG Washing Machine 7kg', 5, 38000, 28000, 25),
    ('Ramtons Microwave 20L', 5, 8500, 6000, 70),
    ('Non-Stick Cookware Set', 6, 3500, 2200, 200),
    ('Men\'s Running Shoes', 8, 4500, 2800, 120),
    ('Women\'s Blazer', 9, 5200, 3100, 90),
    ('Hiking Backpack 40L', 10, 6800, 4200, 55),
    ('Yoga Mat', 10, 1800, 900, 300),
    ('Wireless Earbuds', 2, 4200, 2800, 180),
    ('Blender 1.5L', 5, 3200, 1900, 110),
    ('Leather Wallet', 8, 1500, 750, 400);

-- Orders
CREATE TABLE orders (
    order_id      SERIAL PRIMARY KEY,
    customer_id   INT REFERENCES customers(customer_id),
    order_date    DATE NOT NULL,
    status        VARCHAR(20) CHECK (status IN ('Pending','Processing','Shipped','Delivered','Returned','Cancelled')) DEFAULT 'Pending',
    payment_method VARCHAR(30) CHECK (payment_method IN ('M-Pesa','Card','Cash','Bank Transfer')),
    shipping_fee  NUMERIC(8,2) DEFAULT 200.00
);

INSERT INTO orders (customer_id, order_date, status, payment_method, shipping_fee) VALUES
    (1,'2024-01-05','Delivered','M-Pesa',200),(2,'2024-01-08','Delivered','Card',0),
    (3,'2024-01-15','Delivered','M-Pesa',300),(1,'2024-02-02','Delivered','M-Pesa',200),
    (5,'2024-02-14','Delivered','Cash',200),(7,'2024-02-20','Delivered','Card',0),
    (4,'2024-03-01','Delivered','M-Pesa',300),(6,'2024-03-10','Shipped','M-Pesa',200),
    (2,'2024-03-18','Delivered','Card',0),(9,'2024-04-05','Delivered','Bank Transfer',250),
    (10,'2024-04-12','Delivered','M-Pesa',200),(11,'2024-04-22','Cancelled','M-Pesa',0),
    (1,'2024-05-03','Delivered','M-Pesa',200),(7,'2024-05-15','Delivered','Card',0),
    (3,'2024-05-28','Delivered','M-Pesa',300),(8,'2024-06-07','Returned','Cash',200),
    (5,'2024-06-19','Delivered','M-Pesa',200),(12,'2024-07-02','Processing','M-Pesa',200),
    (2,'2024-07-14','Delivered','Card',0),(6,'2024-07-25','Delivered','M-Pesa',200),
    (4,'2024-08-06','Delivered','M-Pesa',300),(10,'2024-08-18','Delivered','Bank Transfer',250),
    (1,'2024-09-01','Delivered','M-Pesa',200),(9,'2024-09-12','Shipped','M-Pesa',200),
    (7,'2024-09-30','Delivered','Card',0);

-- Order Items
CREATE TABLE order_items (
    item_id     SERIAL PRIMARY KEY,
    order_id    INT REFERENCES orders(order_id),
    product_id  INT REFERENCES products(product_id),
    quantity    INT NOT NULL CHECK (quantity > 0),
    unit_price  NUMERIC(10,2) NOT NULL
);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1,1,1,35000),(1,13,2,4200),(2,2,1,120000),(3,3,2,18000),(3,12,1,1800),
    (4,5,1,55000),(5,9,1,4500),(5,12,2,1800),(6,4,1,85000),(6,10,1,5200),
    (7,7,1,8500),(7,8,1,3500),(8,6,1,38000),(9,2,1,120000),(9,13,1,4200),
    (10,11,1,6800),(10,12,1,1800),(11,14,1,3200),(12,15,3,1500),(13,1,1,35000),
    (14,4,1,85000),(14,9,1,4500),(15,3,1,18000),(15,8,1,3500),(16,7,1,8500),
    (17,5,1,55000),(17,13,1,4200),(18,12,5,1800),(19,2,1,120000),(20,10,2,5200),
    (21,3,2,18000),(21,14,1,3200),(22,11,1,6800),(23,1,1,35000),(23,13,2,4200),
    (24,9,2,4500),(25,4,1,85000),(25,10,1,5200);
