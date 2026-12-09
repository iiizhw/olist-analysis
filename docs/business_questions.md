# Business Questions & Key Findings

All metrics follow the definitions in metrics.md and are scoped to delivered orders
(`order_status = 'delivered'`) unless otherwise noted.

## 1. How do monthly order volume and GMV trend over time?
- **Finding**: Delivered GMV grew steadily across the full operating period (`2017-01`
to `2018-08`), surging **+53.55% MoM** in **Nov 2017** (Black Friday peak: 7,289 orders
/ 1.15M BRL) before pulling back **-26.90%** in Dec 2017. Boundary months
(`2016-09`–`2016-12` and `2018-09`) contain incomplete data and are excluded from trend
interpretation.
- **Analysis**: [02_mart_analysis.ipynb](../notebooks/02_mart_analysis.ipynb)

## 2. What is the true customer repeat purchase rate, and why is it so low?
- **Finding**: Across 93,358 unique delivered customers (`customer_unique_id`), only
2,801 placed 2+ orders (**3.00%** repeat rate; 97.00% one-time buyers).
- **Root Cause (Hypothesis Tested)**: Category breakdown disproved the initial "durable
goods / smartphones" hypothesis—top categories are actually repeat-friendly segments
like `health_beauty` and `bed_bath_table`, while `telephony` ranks #14 (2.46%). The
structural low repeat rate stems from Olist's **multi-marketplace aggregator** business
model, where end buyers shop on major third-party marketplaces without brand awareness
of Olist.
- **Analysis**: [02_mart_analysis.ipynb](../notebooks/02_mart_analysis.ipynb) |
[09_sql_category_analysis.sql](../sql/09_sql_category_analysis.sql)

## 3. How strongly do delivery delays impact customer satisfaction?
- **Finding**: Late deliveries account for only **7.99%** (7,661) of reviewed delivered
orders, with an average delivery time of **31.38 days** (vs. **10.88 days** on-time).
However, late arrivals drop average review scores from **4.29 to 2.57** and spike the
1-star review rate nearly **7x** (from **6.55%** to **46.12%**).
- **Analysis**: [02_mart_analysis.ipynb](../notebooks/02_mart_analysis.ipynb)

## 4. Which product categories drive the majority of platform GMV?
- **Finding**: Revenue follows a clear 80/20 long-tail distribution. The top 5
categories—`health_beauty` (9.16%), `watches_gifts` (8.20%), `bed_bath_table` (7.95%),
`sports_leisure` (7.25%), and `computers_accessories` (6.70%)—lead sales; the top 15
categories account for **76.47%** of GMV, and the **top 18 categories cross 80%
(81.32%)**.
- **Analysis**: [09_sql_category_analysis.sql](../sql/09_sql_category_analysis.sql) |
[03_deep_dive_analysis.ipynb](../notebooks/03_deep_dive_analysis.ipynb)

## 5. Which customer segments and regions offer the highest-ROI operational levers?
- **Customer Value (RFM)**: **50.36%** of customers (`Recent High-Value`, `At-Risk
High-Value`, and `Repeat Customer`) generate **80.94%** of total GMV. Repeat customers
achieve the highest lifetime spend (**308.53 BRL**), while **21,739 `At-Risk
High-Value` customers** (37.27% of GMV) represent the largest win-back pool.
- **Regional Logistics**: Remote North/Northeast states (`MA`, `CE`, `BA`, `PA`) suffer
19–24 day delivery times, 12%–19% late rates, and 16.5%–20.8% freight ratios. Most
notably, **RJ** (the #2 largest market at 12,211 orders) has a **13.29%** late rate,
**14.71%** 1-star rate, and **3.97** avg score—far worse than neighboring Southeast
states `SP` (5.83%) and `MG` (5.51%), making RJ the highest-ROI fulfillment and ETA
optimization target.
- **Analysis**:
[10_sql_rfm_and_geo_analysis.sql](../sql/10_sql_rfm_and_geo_analysis.sql) |
[03_deep_dive_analysis.ipynb](../notebooks/03_deep_dive_analysis.ipynb)