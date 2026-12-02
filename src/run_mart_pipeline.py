"""Automated mart modeling and data quality gate pipeline for Olist."""

from __future__ import annotations

import os
import sys
import time
from pathlib import Path
from sqlalchemy import Engine, create_engine

DEFAULT_DATABASE_URL = "postgresql+psycopg://localhost:5432/olist"
PROJECT_ROOT = Path(__file__).resolve().parent.parent

MART_SQL_FILES = [
    PROJECT_ROOT / "sql" / "06_create_mart_order_summary.sql",
    PROJECT_ROOT / "sql" / "08_create_mart_order_items_enriched.sql",
]

def get_engine() -> Engine:
    """Create a SQLAlchemy engine from DATABASE_URL or local default."""
    database_url = os.getenv("DATABASE_URL", DEFAULT_DATABASE_URL)
    return create_engine(database_url)

def run_sql_file(engine: Engine, sql_path: Path) -> None:
    """Execute a SQL file inside a single database transaction."""
    if not sql_path.exists():
        raise FileNotFoundError(f"SQL file not found: {sql_path}")

    sql_text = sql_path.read_text(encoding="utf-8")
    rel_path = sql_path.relative_to(PROJECT_ROOT)

    with engine.begin() as conn:
        conn.exec_driver_sql(sql_text)

    print(f"[OK] Executed {rel_path}")

def run_quality_checks(engine: Engine) -> None:
    """Run all 4 data quality gates; raise ValueError if any check fails."""
    checks = [
        (
            "Check 1: order_summary row count & PK uniqueness",
            """
            SELECT
                (SELECT COUNT(*) FROM raw.orders) AS raw_orders_cnt,
                COUNT(*) AS mart_rows_cnt,
                COUNT(DISTINCT order_id) AS mart_distinct_orders_cnt
            FROM mart.order_summary;
            """,
            lambda r: r["raw_orders_cnt"] == r["mart_rows_cnt"] == r["mart_distinct_orders_cnt"],
            lambda r: (
                f"raw_orders={r['raw_orders_cnt']}, "
                f"mart_rows={r['mart_rows_cnt']}, "
                f"distinct_order_id={r['mart_distinct_orders_cnt']}"               
            ),
        ),
        (
            "Check 2: order_summary amount reconciliation",
            """
            SELECT
                (SELECT SUM(price) FROM raw.order_items) AS raw_item_value,
                (SELECT SUM(item_value) FROM mart.order_summary) AS mart_item_value, 
                (SELECT SUM(payment_value) FROM raw.order_payments) AS raw_payment_value, 
                (SELECT SUM(payment_value) FROM mart.order_summary) AS mart_payment_value;
            """,
            lambda r: (
                r["raw_item_value"] == r["mart_item_value"]
                and r["raw_payment_value"] == r["mart_payment_value"]
            ),
            lambda r: (
                f"item_value(raw={r['raw_item_value']}, mart={r['mart_item_value']}), "
                f"payment_value(raw={r['raw_payment_value']}, mart={r['mart_payment_value']})"
            ),
        ),
        (
            "Check 3: order_items_enriched row count & composite PK uniqueness",
            """
            SELECT
                (SELECT COUNT(*) FROM raw.order_items) AS raw_items_cnt,
                COUNT(*) AS mart_items_cnt,
                COUNT(DISTINCT (order_id, order_item_id)) AS mart_distinct_pk_cnt
            FROM mart.order_items_enriched;
            """,
            lambda r: r["raw_items_cnt"] == r["mart_items_cnt"] == r["mart_distinct_pk_cnt"],
            lambda r: (
                f"raw_items={r['raw_items_cnt']}, "
                f"mart_items={r['mart_items_cnt']}, "
                f"distinct_pk={r['mart_distinct_pk_cnt']}"
            )
        ),
        (
            "Check 4: category_name_en has zero NULLs",
            """
            SELECT
                COUNT(*) FILTER (WHERE category_name_en IS NULL) AS null_category_cnt
            FROM mart.order_items_enriched;
            """,
            lambda r: r["null_category_cnt"] == 0,
            lambda r: f"null_category_cnt={r['null_category_cnt']}",
        ),
    ]

    failed_checks: list[str] = []

    with engine.connect() as conn:
        for name, query, predicate, formatter in checks:
            row = conn.exec_driver_sql(query).mappings().one()
            passed = predicate(row)
            status = "[PASS]" if passed else "[FAIL]"
            print(f"{status} {name} | {formatter(row)}")

            if not passed:
                failed_checks.append(name)

    if failed_checks:
        raise ValueError(
            f"Data quality gate failed ({len(failed_checks)}/{len(checks)}): "
            + "; ".join(failed_checks)
        )

def main() -> None:
    start_time = time.perf_counter()
    engine = get_engine()

    try:
        print("=== Step 1: Building mart views ===")
        for sql_path in MART_SQL_FILES:
            run_sql_file(engine, sql_path)

        print("\n=== Step 2: Running data quality gates ===")
        run_quality_checks(engine)

        elapsed = time.perf_counter() - start_time
        print(f"\n[SUCCESS] Mart pipeline completed and passed all checks in {elapsed:.2f}s.")
    finally:
        engine.dispose()

if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"\n[ERROR] Pipeline aborted: {exc}", file=sys.stderr)
        sys.exit(1)