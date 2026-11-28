
-- self check: mart.order_summary 
-- check 1&2: rows equal to raw.orders, and order_id is still unique
SELECT 
    (SELECT COUNT(*) FROM raw.orders) AS raw_orders_cnt,
    COUNT(*) AS mart_rows_cnt,
    COUNT(DISTINCT order_id) AS mart_distinct_orderid_cnt
FROM mart.order_summary;

-- check 3: 
SELECT
    (SELECT SUM(price) FROM raw.order_items) AS raw_sum_price,
    (SELECT SUM(item_value) FROM mart.order_summary) AS mart_sum_price,
    (SELECT SUM(payment_value) FROM raw.order_payments) AS raw_sum_payment_value,
    (SELECT SUM(payment_value) FROM mart.order_summary) AS mart_sum_payment_value;

-- SELECT first 5 rows for check
SELECT *
FROM mart.order_summary
LIMIT 5;

-- self check:mart.order_items_enriched
SELECT 
    (SELECT COUNT(*) FROM raw.order_items) AS raw_order_items_cnt,
    COUNT(*) AS mart_items_cnt,
    COUNT(DISTINCT (order_id, order_item_id)) AS mart_distinct_pk_cnt,
    COUNT(*) FILTER (WHERE category_name_en IS NULL) AS null_category_cnt
FROM mart.order_items_enriched;

SELECT
    COUNT(*) FILTER (WHERE mi.product_category_name IS NULL) AS fallback_unknown_cnt,
    COUNT(*) FILTER (
        WHERE mi.product_category_name IS NOT NULL
        AND NOT EXISTS (
            SELECT 1 
            FROM raw.product_category_name_translation AS t
            WHERE t.product_category_name = mi.product_category_name
        )
    ) AS fallback_pt_cnt
FROM mart.order_items_enriched AS mi;