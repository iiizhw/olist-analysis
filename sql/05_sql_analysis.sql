-- Q1: How many orders are there in each order status?
-- Output grain: one row per order status

SELECT
    order_status,
    COUNT(*) AS order_count
FROM raw.orders
GROUP BY order_status
ORDER BY order_count DESC;

-- Q2: How many orders were purchased each month?
-- Output grain: one row per purchase month

SELECT
    DATE_TRUNC('month', order_purchase_timestamp) AS purchase_month,
    COUNT(*) AS order_count
FROM raw.orders
GROUP BY purchase_month
ORDER BY purchase_month;

-- Q3: What is the item-level summary for each order?
-- Output grain: one row per order

SELECT
    order_id,
    COUNT(*) AS item_count,
    SUM(price) AS item_value,
    SUM(freight_value) AS freight_value,
    SUM(price + freight_value) AS order_item_total
FROM raw.order_items
GROUP BY order_id
ORDER BY order_item_total DESC
LIMIT 20;

-- Q4: Combine order information with item-level order totals.
-- Output grain: one row per order

WITH item_summary AS (
    SELECT
        order_id,
        COUNT(*) AS item_count,
        SUM(price) AS item_value,
        SUM(freight_value) AS freight_value,
        SUM(price + freight_value) AS order_item_total
    FROM raw.order_items
    GROUP BY order_id
)

SELECT
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    i.item_count,
    i.item_value,
    i.freight_value,
    i.order_item_total
FROM raw.orders AS o
LEFT JOIN item_summary AS i
    ON o.order_id = i.order_id
ORDER BY o.order_purchase_timestamp
LIMIT 50;