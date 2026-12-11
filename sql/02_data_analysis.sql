USE ecommerce_bi;

-- 1. Overall Business Performance

SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS total_customers,
    COUNT(DISTINCT oi.product_id) AS unique_products_sold,
    COUNT(DISTINCT oi.seller_id) AS active_sellers,
    ROUND(SUM(oi.price), 2) AS total_product_revenue,
    ROUND(SUM(oi.freight_value), 2) AS total_freight_value,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_sales_value,
    ROUND(
        SUM(oi.price + oi.freight_value)
        / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id;
    
-- 2. Monthly Sales Trends

SELECT
    DATE_FORMAT(
        o.order_purchase_timestamp,
        '%Y-%m'
    ) AS order_month,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(SUM(oi.price), 2) AS product_revenue,

    ROUND(SUM(oi.freight_value), 2) AS freight_value,

    ROUND(
        SUM(oi.price + oi.freight_value),
        2
    ) AS total_sales

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_purchase_timestamp IS NOT NULL

GROUP BY
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')

ORDER BY order_month;

-- 3. Order Status Analysis

SELECT
    order_status,
    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM orders),
        2
    ) AS percentage_of_orders

FROM orders

GROUP BY order_status

ORDER BY total_orders DESC;

-- 4. Customer Purchase Frequency

SELECT
    customer_order_count,
    COUNT(*) AS total_customers
FROM (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS customer_order_count
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
) AS customer_activity
GROUP BY customer_order_count
ORDER BY customer_order_count;

-- 5. Product Category Revenue Analysis

SELECT
    COALESCE(
        ct.product_category_name_english,
        'uncategorized'
    ) AS product_category,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    COUNT(*) AS total_items_sold,

    ROUND(SUM(oi.price), 2) AS product_revenue,

    ROUND(
        SUM(oi.price + oi.freight_value),
        2
    ) AS total_sales

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

GROUP BY
    COALESCE(
        ct.product_category_name_english,
        'uncategorized'
    )

ORDER BY product_revenue DESC

LIMIT 15;

-- 6. Seller Performance Analysis

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    COUNT(*) AS total_items_sold,

    ROUND(SUM(oi.price), 2) AS product_revenue,

    ROUND(SUM(oi.freight_value), 2) AS freight_value,

    ROUND(
        SUM(oi.price + oi.freight_value),
        2
    ) AS total_sales

FROM sellers s

JOIN order_items oi
    ON s.seller_id = oi.seller_id

GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state

ORDER BY product_revenue DESC

LIMIT 10;

-- 7. Payment Method Analysis

SELECT
    payment_type,

    COUNT(*) AS payment_records,

    COUNT(DISTINCT order_id) AS total_orders,

    ROUND(SUM(payment_value), 2) AS total_payment_value,

    ROUND(AVG(payment_value), 2) AS average_payment_value,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM payments),
        2
    ) AS percentage_of_payment_records

FROM payments

GROUP BY payment_type

ORDER BY total_payment_value DESC;

-- 8. Customer Review Analysis

SELECT
    review_score,

    COUNT(*) AS total_reviews,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM reviews),
        2
    ) AS review_percentage,

    COUNT(DISTINCT order_id) AS reviewed_orders

FROM reviews

GROUP BY review_score

ORDER BY review_score;

-- 9. Delivery Performance Analysis

SELECT
    COUNT(*) AS delivered_orders,

    ROUND(
        AVG(
            TIMESTAMPDIFF(
                HOUR,
                order_purchase_timestamp,
                order_delivered_customer_date
            ) / 24.0
        ),
        2
    ) AS avg_delivery_days,

    ROUND(
        MIN(
            TIMESTAMPDIFF(
                HOUR,
                order_purchase_timestamp,
                order_delivered_customer_date
            ) / 24.0
        ),
        2
    ) AS min_delivery_days,

    ROUND(
        MAX(
            TIMESTAMPDIFF(
                HOUR,
                order_purchase_timestamp,
                order_delivered_customer_date
            ) / 24.0
        ),
        2
    ) AS max_delivery_days,

    ROUND(
        AVG(
            TIMESTAMPDIFF(
                HOUR,
                order_purchase_timestamp,
                order_estimated_delivery_date
            ) / 24.0
        ),
        2
    ) AS avg_estimated_delivery_days

FROM orders

WHERE order_status = 'delivered'
  AND order_purchase_timestamp IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL;
 
 -- 10. On-Time vs Delayed Delivery Analysis

SELECT
    CASE
        WHEN order_delivered_customer_date
             <= order_estimated_delivery_date
        THEN 'On Time or Early'
        ELSE 'Delayed'
    END AS delivery_status,

    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM orders
         WHERE order_status = 'delivered'
           AND order_delivered_customer_date IS NOT NULL
           AND order_estimated_delivery_date IS NOT NULL),
        2
    ) AS percentage

FROM orders

WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL

GROUP BY delivery_status

ORDER BY total_orders DESC;

-- 11. State-wise Sales Analysis

SELECT
    c.customer_state AS customer_state,

    COUNT(DISTINCT o.order_id) AS total_orders,

    COUNT(DISTINCT o.customer_id) AS total_customers,

    ROUND(SUM(oi.price), 2) AS product_revenue,

    ROUND(SUM(oi.freight_value), 2) AS freight_value,

    ROUND(
        SUM(oi.price + oi.freight_value),
        2
    ) AS total_sales

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

GROUP BY c.customer_state

ORDER BY total_sales DESC;

-- 12. Monthly Average Order Value

SELECT
    DATE_FORMAT(
        o.order_purchase_timestamp,
        '%Y-%m'
    ) AS order_month,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        SUM(oi.price + oi.freight_value),
        2
    ) AS total_sales,

    ROUND(
        SUM(oi.price + oi.freight_value)
        / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_purchase_timestamp IS NOT NULL

GROUP BY
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')

ORDER BY order_month;

-- 13. Top-Selling Products

SELECT
    oi.product_id,

    COALESCE(
        ct.product_category_name_english,
        'uncategorized'
    ) AS product_category,

    COUNT(*) AS total_items_sold,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    ROUND(SUM(oi.price), 2) AS product_revenue

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

GROUP BY
    oi.product_id,
    ct.product_category_name_english

ORDER BY total_items_sold DESC

LIMIT 10;

-- 14. Freight Cost Analysis by Product Category

SELECT
    COALESCE(
        ct.product_category_name_english,
        'uncategorized'
    ) AS product_category,

    COUNT(*) AS total_items,

    ROUND(SUM(oi.price), 2) AS product_revenue,

    ROUND(SUM(oi.freight_value), 2) AS total_freight,

    ROUND(
        SUM(oi.freight_value) / NULLIF(SUM(oi.price), 0) * 100,
        2
    ) AS freight_percentage

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name

GROUP BY
    ct.product_category_name_english

ORDER BY freight_percentage DESC;

-- 15. Revenue Analysis: Repeat vs One-Time Customers

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),

customer_revenue AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price + oi.freight_value) AS total_revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
)

SELECT
    CASE
        WHEN co.total_orders = 1 THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,

    COUNT(*) AS total_customers,

    ROUND(SUM(cr.total_revenue), 2) AS total_revenue,

    ROUND(AVG(cr.total_revenue), 2) AS avg_revenue_per_customer,

    ROUND(
        SUM(cr.total_revenue) /
        (SELECT SUM(total_revenue) FROM customer_revenue) * 100,
        2
    ) AS revenue_percentage

FROM customer_orders co

JOIN customer_revenue cr
    ON co.customer_unique_id = cr.customer_unique_id

GROUP BY customer_type

ORDER BY total_revenue DESC;
  