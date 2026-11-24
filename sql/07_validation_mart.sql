
-- self check 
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