SELECT VERSION();
SHOW DATABASES;

CREATE DATABASE ecommerce_bi
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
    
USE ecommerce_bi;
SELECT DATABASE();

CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50) NOT NULL,
    customer_zip_code_prefix CHAR(5) NOT NULL,
    customer_city VARCHAR(100) NOT NULL,
    customer_state CHAR(2) NOT NULL
) ENGINE=InnoDB;

DESCRIBE customers;

CREATE TABLE geolocation (
    geolocation_zip_code_prefix CHAR(5) NOT NULL,
    geolocation_lat DECIMAL(10, 7) NOT NULL,
    geolocation_lng DECIMAL(10, 7) NOT NULL,
    geolocation_city VARCHAR(100) NOT NULL,
    geolocation_state CHAR(2) NOT NULL,
    coordinate_anomaly BOOLEAN NOT NULL
) ENGINE=InnoDB;

DESCRIBE geolocation;

CREATE TABLE geolocation_zip_lookup (
    geolocation_zip_code_prefix CHAR(5) PRIMARY KEY,
    geolocation_lat DECIMAL(10, 7) NOT NULL,
    geolocation_lng DECIMAL(10, 7) NOT NULL
) ENGINE=InnoDB;

DESCRIBE geolocation_zip_lookup;

CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL,
    order_status VARCHAR(30) NOT NULL,
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,
    delivered_missing_timestamp BOOLEAN NOT NULL,
    canceled_with_delivery_timestamp BOOLEAN NOT NULL,

    CONSTRAINT fk_orders_customers
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

DESCRIBE orders;

CREATE TABLE order_items (
    order_id VARCHAR(50) NOT NULL,
    order_item_id INT NOT NULL,
    product_id VARCHAR(50) NOT NULL,
    seller_id VARCHAR(50) NOT NULL,
    shipping_limit_date DATETIME NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    freight_value DECIMAL(10, 2) NOT NULL,
    order_purchase_timestamp DATETIME NOT NULL,
    shipping_limit_window_days DECIMAL(10, 2) NOT NULL,
    shipping_deadline_anomaly BOOLEAN NOT NULL,

    PRIMARY KEY (order_id, order_item_id),

    CONSTRAINT fk_order_items_orders
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
) ENGINE=InnoDB;

ALTER TABLE order_items
ADD CONSTRAINT fk_order_items_products
    FOREIGN KEY (product_id)
    REFERENCES products(product_id),
ADD CONSTRAINT fk_order_items_sellers
    FOREIGN KEY (seller_id)
    REFERENCES sellers(seller_id);

DESCRIBE order_items;

CREATE TABLE payments (
    order_id VARCHAR(50) NOT NULL,
    payment_sequential INT NOT NULL,
    payment_type VARCHAR(30) NOT NULL,
    payment_installments INT NOT NULL,
    payment_value DECIMAL(10, 2) NOT NULL,
    zero_payment_flag BOOLEAN NOT NULL,
    zero_installments_flag BOOLEAN NOT NULL,
    undefined_payment_type_flag BOOLEAN NOT NULL,

    PRIMARY KEY (order_id, payment_sequential),

    CONSTRAINT fk_payments_orders
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
) ENGINE=InnoDB;

DESCRIBE payments;

CREATE TABLE payment_summary (
    order_id VARCHAR(50) PRIMARY KEY,
    total_payment_value DECIMAL(10, 2) NOT NULL,
    payment_record_count INT NOT NULL,

    CONSTRAINT fk_payment_summary_orders
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
) ENGINE=InnoDB;

DESCRIBE payment_summary;

CREATE TABLE reviews (
    review_id VARCHAR(50) NOT NULL,
    order_id VARCHAR(50) NOT NULL,
    review_score INT NOT NULL,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME,

    PRIMARY KEY (review_id, order_id),

    CONSTRAINT fk_reviews_orders
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
) ENGINE=InnoDB;

DESCRIBE reviews;

CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT,
    product_category_name_english VARCHAR(150),
    missing_product_attributes_flag BOOLEAN NOT NULL,
    missing_physical_measurements_flag BOOLEAN NOT NULL,
    zero_weight_flag BOOLEAN NOT NULL
) ENGINE=InnoDB;

DESCRIBE products;

CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix CHAR(5) NOT NULL,
    seller_city VARCHAR(100) NOT NULL,
    seller_state CHAR(2) NOT NULL
) ENGINE=InnoDB;

DESCRIBE sellers;

CREATE TABLE category_translation (
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(150) NOT NULL
) ENGINE=InnoDB;

DESCRIBE category_translation;

SHOW TABLES;

SELECT COUNT(*) AS total_customers
FROM customers;

SELECT customer_id, COUNT(*) AS occurrences
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'geolocation_zip_lookup', COUNT(*) FROM geolocation_zip_lookup
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'payment_summary', COUNT(*) FROM payment_summary
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews;

SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT order_id) AS unique_orders
FROM orders;

SELECT
    CONSTRAINT_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'ecommerce_bi'
  AND TABLE_NAME = 'order_items'
  AND REFERENCED_TABLE_NAME IS NOT NULL;