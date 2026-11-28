-- Purpose: Build VIEW mart.order_items_enriched (1 row per (order_id, order_item_id))

CREATE SCHEMA IF NOT EXISTS mart;

CREATE OR REPLACE VIEW mart.order_items_enriched AS
SELECT
    -- raw.order_items
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    oi.shipping_limit_date,
    oi.price,
    oi.freight_value,
    (oi.price + oi.freight_value) AS item_total,

    -- raw.orders
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,

    -- raw.customers
    c.customer_unique_id,
    c.customer_state,

    -- raw.products
    p.product_category_name,
    COALESCE(
        pcnt.product_category_name_english,
        p.product_category_name,
        'unknown'
    ) AS category_name_en

FROM raw.order_items AS oi
    LEFT JOIN raw.orders AS o ON oi.order_id = o.order_id
    LEFT JOIN raw.customers AS c ON o.customer_id = c.customer_id
    LEFT JOIN raw.products AS p ON oi.product_id = p.product_id
    LEFT JOIN raw.product_category_name_translation AS pcnt ON p.product_category_name = pcnt.product_category_name;