
# Olist E-Commerce Data Modeling & Analytics Platform

An end-to-end **PostgreSQL + Python** data engineering and analytics project built on
the Brazilian Olist E-Commerce Public Dataset (9 tables, 99,441 orders).

## Architecture

```text
Raw Kaggle CSVs (9 tables)
    └──▶ PostgreSQL `raw` schema (sql/01–04: DDL, Load & Validation)
            └──▶ PostgreSQL `mart` views (sql/06, 08: Pre-aggregated & Cleaned)
                ├──▶ Automated Pipeline & Data Quality Gate (src/run_mart_pipeline.py)
                └──▶ Advanced SQL & Python Analysis (sql/09–10 + notebooks/02–03)
```

## Data Engineering & Quality Highlights

- **Relational Profiling & Grain Validation**: Audited table grains, candidate keys
(identified composite key `(order_id, review_id)` for reviews), and cardinality across
all 9 tables （see [data_model.md](docs/data_model.md)）.
- **Fan-out Prevention**: Built `mart.order_summary` (1 row per `order_id`) by
pre-aggregating `order_items`, `order_payments`, and `order_reviews` in CTEs prior to
joining.
- **Data Cleaning**: Built `mart.order_items_enriched` with a 3-tier `COALESCE`
fallback to resolve 610 products with missing categories (`'unknown'`) and 13 products
across 2 categories missing English translations.
- **Automated Pipeline & Quality Gate**: Implemented an idempotent runner
(`src/run_mart_pipeline.py`) that executes transactional view builds and enforces 4
automated data quality assertions (row-count parity, primary/composite key uniqueness,
GMV & payment reconciliation, zero NULL categories), returning a non-zero exit code on
failure.

## Key Business Insights (Delivered Orders)

1. **Seasonality & Black Friday Spike**: Monthly GMV jumped **+53.55% MoM** in Nov 2017
(Black Friday peak: 7,289 orders / 1.15M BRL) before pulling back in Dec (-26.90%).
2. **Delivery Delays Drive 1-Star Reviews**: Only **7.99%** (7,661) of delivered orders
arrived late (avg **31.38 days** vs. 10.88 days on-time), yet late deliveries dropped
average review scores from **4.29 to 2.57** and spiked 1-star rates **~7x** (6.55% →
**46.12%**).
3. **Low Repeat Rate Hypothesis Testing**: Only **3.00%** of 93,358 unique customers
placed 2+ orders. Category Pareto analysis (`health_beauty`, `watches_gifts`, and
`bed_bath_table` lead; top 18 categories drive **81.32%** of GMV; `telephony` ranks #14
at 2.46%) disproved the durable-goods hypothesis—pointing instead to Olist's
multi-marketplace aggregator business model.
4. **High-ROI Operational Levers (RFM & Geo)**:
    - **RFM**: **50.36%** of users (high-value & repeat segments) generate **80.94%** of
    GMV; 21,739 `At-Risk High-Value` users (37.27% of GMV) represent the primary
    win-back pool.
    - **Logistics**: Beyond remote Northeast/North states (12%–19% late rates, 19–24
    days), **RJ** (#2 largest market with 12,211 orders) suffers a **13.29%** late rate
    and **3.97** avg score (vs. neighboring SP 5.83% and MG 5.51%), making RJ the
    highest-ROI fulfillment optimization target.

## Visual Highlights

### 1. Late Delivery Impact on Customer Reviews
![Late Delivery vs Review Score](docs/images/late_delivery_vs_reviews.png)

### 2. Category GMV Pareto Analysis (80/20 Rule)
![Category Pareto Analysis](docs/images/category_pareto.png)

### 3. Brazil State Logistics & Review Attribution
![Brazil State Logistics Bubble Plot](docs/images/geo_logistics_bubble.png)

## Project Structure

```text
olist-analysis/
├── sql/
│   ├── 01_create_schemas.sql               # Create raw schema
│   ├── 02_create_raw_tables.sql            # Raw table DDL
│   ├── 03_load_raw_data.sql                # Load CSVs into PostgreSQL
│   ├── 04_validation.sql                   # Raw row count, key & orphan checks
│   ├── 05_sql_analysis.sql                 # Initial raw-layer SQL exploration
│   ├── 06_create_mart_order_summary.sql    # Order-level mart view (fan-out safe)
│   ├── 07_validation_mart.sql              # Mart layer validation queries
│   ├── 08_create_mart_order_items_enriched.sql # Enriched item-level mart view
│   ├── 09_sql_category_analysis.sql        # Window function Pareto & category
│   └── 10_sql_rfm_and_geo_analysis.sql     # RFM segmentation & state logistics attribution
├── src/
│   └── run_mart_pipeline.py		# Automated mart build + 4 DQ gates
├── notebooks/
│   ├── 01_data_profiling.ipynb		# Raw schema profiling & cardinality audit
│   ├── 02_mart_analysis.ipynb		# Monthly trend, repeat rate & late delivery
│   └── 03_deep_dive_analysis.ipynb         # Pareto, RFM & geo bubble visualizations
├── docs/
│   ├── column_profile.md			# Column-level profiling notes
│   ├── data_model.md			# Grains, candidate keys & data exceptions
│   ├── metrics.md				# Standardized KPI & RFM definitions
│   ├── business_questions.md		# Core business questions & findings
│   └── images/				# Exported visual highlights for README
├── requirements.txt
└── README.md
```

## Tech Stack

- **Database & SQL**: PostgreSQL 18 (`psql`, CTEs, Window Functions: `RANK`, `SUM
OVER`, `NTILE`)
- **Python**: `pandas`, `numpy`, `SQLAlchemy`, `psycopg`, `matplotlib`, `seaborn`

## How to Reproduce

```bash
# 1. Create virtual environment and install dependencies
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

# 2. Download Olist CSVs from Kaggle into data/raw/, then build & validate the raw layer
createdb olist
psql -d olist -f sql/01_create_schemas.sql
psql -d olist -f sql/02_create_raw_tables.sql
psql -d olist -f sql/03_load_raw_data.sql
psql -d olist -f sql/04_validation.sql

# 3. Run the automated mart modeling & data quality gate pipeline
python src/run_mart_pipeline.py
```