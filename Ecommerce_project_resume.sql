CREATE DATABASE ecommerce_analytics;
USE ecommerce_analytics;
CREATE TABLE orders (
    order_id VARCHAR(40) PRIMARY KEY,
    customer_id VARCHAR(40),
    order_status VARCHAR(20),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME
);

CREATE TABLE customers (
    customer_id VARCHAR(40) PRIMARY KEY,
    customer_unique_id VARCHAR(40),
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(60),
    customer_state CHAR(2)
);

CREATE TABLE order_items (
    order_id VARCHAR(40),
    order_item_id INT,
    product_id VARCHAR(40),
    seller_id VARCHAR(40),
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2)
);

CREATE TABLE payments (
    order_id VARCHAR(40),
    payment_sequential INT,
    payment_type VARCHAR(20),
    payment_installments INT,
    payment_value DECIMAL(10,2)
);

TRUNCATE TABLE customers;
SET GLOBAL local_infile = 1;
LOAD DATA LOCAL INFILE 'C:/Users/Sri Gowrav Srinivas/OneDrive/Desktop/Project/data/raw/w_customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/Sri Gowrav Srinivas/OneDrive/Desktop/Project/data/raw/w_orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(order_id, customer_id, order_status, order_purchase_timestamp,
 @approved, @carrier, @delivered, @estimated)
SET order_approved_at = NULLIF(@approved, ''),
    order_delivered_carrier_date = NULLIF(@carrier, ''),
    order_delivered_customer_date = NULLIF(@delivered, ''),
    order_estimated_delivery_date = NULLIF(@estimated, '');
    
LOAD DATA LOCAL INFILE 'C:/Users/Sri Gowrav Srinivas/OneDrive/Desktop/Project/data/raw/w_order_items.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/Sri Gowrav Srinivas/OneDrive/Desktop/Project/data/raw/w_payments.csv'
INTO TABLE payments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments;

CREATE TABLE state_region (
    customer_state CHAR(2) PRIMARY KEY,
    region VARCHAR(20)
);

INSERT INTO state_region VALUES
('AC','North'),('AP','North'),('AM','North'),('PA','North'),('RO','North'),('RR','North'),('TO','North'),
('AL','Northeast'),('BA','Northeast'),('CE','Northeast'),('MA','Northeast'),('PB','Northeast'),
('PE','Northeast'),('PI','Northeast'),('RN','Northeast'),('SE','Northeast'),
('DF','Central-West'),('GO','Central-West'),('MT','Central-West'),('MS','Central-West'),
('ES','Southeast'),('MG','Southeast'),('RJ','Southeast'),('SP','Southeast'),
('PR','South'),('RS','South'),('SC','South');

CREATE OR REPLACE VIEW order_summary AS
SELECT
    o.order_id,
    c.customer_unique_id,
    r.region,
    c.customer_state,
    DATE(o.order_purchase_timestamp) AS order_date,
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    i.items_value,
    i.freight_value,
    p.payment_value
FROM orders o
JOIN customers c    ON o.customer_id = c.customer_id
JOIN state_region r ON c.customer_state = r.customer_state
LEFT JOIN (SELECT order_id, SUM(price) AS items_value, SUM(freight_value) AS freight_value
           FROM order_items GROUP BY order_id) i ON o.order_id = i.order_id
LEFT JOIN (SELECT order_id, SUM(payment_value) AS payment_value
           FROM payments GROUP BY order_id) p ON o.order_id = p.order_id;
           
SELECT COUNT(*) FROM order_summary;
SELECT region,
       COUNT(*) AS orders,
       COUNT(DISTINCT customer_unique_id) AS customers,
       ROUND(SUM(payment_value), 2) AS revenue,
       ROUND(AVG(payment_value), 2) AS avg_order_value
FROM order_summary
GROUP BY region
ORDER BY revenue DESC;
