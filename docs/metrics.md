# Metrics Definitions

All business analysis metrics are computed from the PostgreSQL `mart` layer (`mart.order_summary` and `mart.order_items_enriched`).

## 1. Core Metrics
| Metric | Business Definition | Formula / SQL Logic | Filter Scope | Source | 
| :--- | :--- | :--- | :--- | :--- |
| **Delivered GMV** | Total gross value of delivered orders (item price + freight) | `SUM(order_item_total)` | `order_status = 'delivered'` | `mart.order_summary` / `mart.order_items_enriched` |
| **MoM Growth (%)** | Month-over-month percentage change in orders or GMV | `(current_month - prev_month) / prev_month * 100` | Delivered orders; exclude incomplete boundary months (`2016-09`-`2016-12`, `2018-09`) for trend interpretation | `mart.order_summary` |
| **Repeat Purchase Rate (%)** | Share of unique customers with 2 or more delivered orders | `COUNT(DISTINCT customer_unique_id WHERE orders >= 2) / COUNT(DISTINCT customer_unique_id) * 100` | `order_status = 'delivered'` | `mart.order_summary` |
| **Delivery Days** | Actual days from purchase to customer delivery | `EXTRACT(EPOCH FROM (order_delivered_customer_date - order_purchase_timestamp)) / 86400.0` | `order_delivered_customer_date IS NOT NULL` | `mart.order_summary` | 
| **Late Delivery Rate (%)** | Share of delivered orders arriving past the estimated delivery date | `COUNT(*) FILTER (WHERE is_late_delivery) / COUNT(*) * 100` | `order_status = 'delivered'` AND `is_late_delivery IS NOT NULL` | `mart.order_summary` |
| **1-Star Review Rate (%)** | Share of reviewed delivered orders with an average review score of 1 | `COUNT(*) FILTER (WHERE avg_review_score = 1) / COUNT(*) * 100` | `order_status = 'delivered'` AND `avg_review_score IS NOT NULL` | `mart.order_summary` |
| **Freight Ratio (%)** | Share of shipping cost in total order value | `SUM(freight_value) / NULLIF(SUM(order_item_total), 0) * 100` | `order_status = 'delivered'` | `mart.order_summary` |

## 2. RFM Segmentation Rules
- **Snapshot Date (`ref_date`)**: `MAX(order_purchase_timestamp)` among delivered orders (historical dataset benchmark instead of `CURRENT_DATE`).
- **Scoring**: `R` (`recency_days` descending) and `M` (`monetary` ascending) scored with `NTILE(4)`.
- **Why `F` uses a business rule instead of `NTILE(4)`**: Because 97% of customers only placed 1 order, quantile bucketing on `frequency` would split identical `F = 1` users arbitrarily.
- **Segments**:
    - `Repeat Customer`: `frequency >= 2`
    - `Recent High-Value`: `frequency = 1 AND r_score >= 3 AND m_score >= 3`
    - `At-Risk High-Value`: `frequency = 1 AND r_score <= 2 AND m_score >= 3`
    - `Regular / Low-Value`: all remaining delivered customers

## 3. Key Guardrails & Caveats
- Always use **`customer_unique_id`** (not `customer_id`, which is 1:1 with `order_id`) for user-level metrics.
- Keep `avg_review_score`, `delivery_days`, and `is_late_delivery` as **`NULL`** when missing (never fill with `0` or `FALSE`) to avoid distorting averages and rates.