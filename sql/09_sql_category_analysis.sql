-- Category Pareto analysis (window function) and repurchase hypothesis verification

-- Query 1: Top 20 category GMV ranking and Pareto cumulative proportion (80-20 rule)
WITH category_agg AS (
    SELECT
        category_name_en,
        COUNT(DISTINCT order_id) AS order_count,
        COUNT(*) AS item_count,
        SUM(item_total) AS category_gmv
    FROM mart.order_items_enriched
    WHERE order_status = 'delivered'
    GROUP BY category_name_en
)
SELECT
    RANK() OVER (ORDER BY category_gmv DESC) AS gmv_rank,
    category_name_en,
    order_count,
    item_count,
    ROUND(category_gmv::numeric, 2) AS category_gmv,
    ROUND((category_gmv / SUM(category_gmv) OVER () * 100)::numeric, 2) AS gmv_share_pct,
    ROUND((SUM(category_gmv) OVER (ORDER BY category_gmv DESC) / SUM(category_gmv) OVER () * 100)::numeric, 2) AS cum_gmv_share_pct
FROM category_agg
ORDER BY gmv_rank ASC
LIMIT 20;

-- Query 2: Comparison of per capita repurchase frequency of mainstream categories 
-- (total orders >= 500)
SELECT
    category_name_en,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND((COUNT(DISTINCT order_id)::numeric / COUNT(DISTINCT customer_unique_id)), 3) AS orders_per_customer
FROM mart.order_items_enriched
WHERE order_status = 'delivered'
GROUP BY category_name_en
HAVING COUNT(DISTINCT order_id) >= 500
ORDER BY orders_per_customer DESC;