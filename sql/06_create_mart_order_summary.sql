-- Purpose: Build order-level mart view (1 row per order_id), pre-aggregating items/payments/reviews to prevent join fan-out.

-- 1. create mart schema 
CREATE SCHEMA IF NOT EXISTS mart;
-- 2. create or replace order_summary VIEW
CREATE OR REPLACE VIEW mart.order_summary AS
WITH items_agg AS(
    SELECT
        order_id,
        COUNT(*) AS item_count,
        SUM(price) AS item_value,
        SUM(freight_value) AS freight_value,
        SUM(price + freight_value) AS order_item_total
    FROM raw.order_items
    GROUP BY order_id
),
payments_agg AS(
    SELECT
        order_id,
        COUNT(*) AS payment_count,
        SUM(payment_value) AS payment_value
    FROM raw.order_payments
    GROUP BY order_id
),
reviews_agg AS(
    SELECT
        order_id,
        COUNT(*) AS review_count,
        ROUND(AVG(review_score)::numeric, 2) AS avg_review_score
    FROM raw.order_reviews
    GROUP BY order_id
)
SELECT
    -- raw.orders
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    
    -- raw.customers
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,

    -- raw.order_items
    COALESCE(i.item_count, 0) AS item_count,
    COALESCE(i.item_value, 0) AS item_value,
    COALESCE(i.freight_value, 0) AS freight_value,
    COALESCE(i.order_item_total, 0) AS order_item_total,

    -- raw.order_payments
    COALESCE(p.payment_count, 0) AS payment_count,
    COALESCE(p.payment_value, 0) AS payment_value,

    -- raw.order_reviews
    COALESCE(r.review_count, 0) AS review_count,
    r.avg_review_score,

    -- delivery 
    CASE
        WHEN o.order_delivered_customer_date IS NOT NULL
        THEN ROUND(
             (EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400.0)::numeric,
             2
        )
        ELSE NULL
    END AS delivery_days,

    CASE
        WHEN o.order_delivered_customer_date IS NOT NULL
        THEN (o.order_delivered_customer_date > o.order_estimated_delivery_date)
        ELSE NULL
    END AS is_late_delivery

FROM raw.orders AS o
LEFT JOIN raw.customers AS c
    ON o.customer_id = c.customer_id
LEFT JOIN items_agg AS i
    ON o.order_id = i.order_id
LEFT JOIN payments_agg AS p
    ON o.order_id = p.order_id
LEFT JOIN reviews_agg AS r
    ON o.order_id = r.order_id;
