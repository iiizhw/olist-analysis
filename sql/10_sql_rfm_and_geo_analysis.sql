-- RFM user stratification & Brazilian state logistics and negative review attribution
-- Data source: mart.order_summary (only statistics order_status = 'delivered')

-- Query 1: User RFM hierarchical statistics
WITH snapshot_date AS (
    SELECT MAX(order_purchase_timestamp) AS ref_date
    FROM mart.order_summary
    WHERE order_status = 'delivered'
),
user_rfm AS (
    SELECT  
        o.customer_unique_id,
        ROUND(
            (EXTRACT(EPOCH FROM (s.ref_date - MAX(o.order_purchase_timestamp))) / 86400.0)::numeric,
            2
        ) AS recency_days,
        COUNT(o.order_id) AS frequency,
        SUM(o.order_item_total) AS monetary
    FROM mart.order_summary AS o
    CROSS JOIN snapshot_date AS s
    WHERE o.order_status = 'delivered'
    GROUP BY o.customer_unique_id, s.ref_date
),
rfm_scored AS (
    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary,
        NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(4) OVER (ORDER BY monetary ASC) AS m_score
    FROM user_rfm
),
rfm_segmented AS (
    SELECT
        customer_unique_id,
        frequency,
        monetary,
        CASE
            WHEN frequency >= 2 THEN 'Repeat Customer'
            WHEN frequency = 1 AND r_score >= 3 AND m_score >=3 THEN 'Recent High-Value'
            WHEN frequency = 1 AND r_score <= 2 AND m_score >= 3 THEN 'At-Risk High-Value'
            ELSE 'Regular / Low-Value'
        END AS rfm_segment
    FROM rfm_scored
),
segment_agg AS (
    SELECT
        rfm_segment,
        COUNT(*) AS user_count,
        SUM(frequency) AS total_orders,
        SUM(monetary) AS total_gmv,
        AVG(monetary) AS avg_customer_spend
    FROM rfm_segmented
    GROUP BY rfm_segment
)
SELECT
    rfm_segment,
    user_count,
    ROUND((user_count::numeric / SUM(user_count) OVER () * 100), 2) AS user_share_pct,
    ROUND(total_gmv::numeric, 2) AS total_gmv,
    ROUND((total_gmv / SUM(total_gmv) OVER () * 100)::numeric, 2) AS gmv_share_pct,
    ROUND((total_gmv / NULLIF(total_orders, 0))::numeric, 2) AS avg_order_value,
    ROUND(avg_customer_spend::numeric, 2) AS avg_customer_spend
FROM segment_agg
ORDER BY total_gmv DESC;

-- Query 2: Brazilian states (customer_state) logistics timeliness and negative review attribution
SELECT 
    customer_state,
    COUNT(*) AS order_count,
    ROUND(AVG(delivery_days)::numeric, 2) AS avg_delivery_days,
    ROUND((COUNT(*) FILTER (WHERE is_late_delivery)::numeric / COUNT(*) * 100),2) AS late_rate_pct,
    ROUND(AVG(avg_review_score)::numeric, 2) AS avg_review_score,
    ROUND((COUNT(*) FILTER (WHERE avg_review_score = 1)::numeric / COUNT(*) * 100), 2) AS one_star_rate_pct,
    ROUND((SUM(freight_value) / NULLIF(SUM(order_item_total), 0) * 100)::numeric, 2) AS freight_ratio_pct
FROM mart.order_summary
WHERE order_status = 'delivered'
    AND avg_review_score IS NOT NULL
    AND is_late_delivery IS NOT NULL
GROUP BY customer_state
HAVING COUNT(*) >= 500
ORDER BY late_rate_pct DESC;