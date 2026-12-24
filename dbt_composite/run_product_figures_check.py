"""The stock and budget reports against hand-written cases (testing plan T4).

Run with the snowflake-codebase environment::

    python run_product_figures_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from run_figures_check import TODAY, Rows, at, build, day, key_of, result, rows
from run_scenarios import Run, check

FIRST = TODAY.replace(day=1)


def stock(place: str, offset: int, *counts: int) -> dict:
    """A day's stock: opening, received, sold, wasted, sent away and closing."""
    opening, received, sold, waste, sent, closing = counts
    return {
        "product_id": "P1",
        "location_id": place,
        "snapshot_date": day(offset),
        "date_key": key_of(day(offset)),
        "beginning_inventory_qty": opening,
        "received_qty": received,
        "sold_qty": sold,
        "waste_qty": waste,
        "transferred_out_qty": sent,
        "transferred_in_qty": 0,
        "ending_inventory_qty": closing,
    }


def budget(offset: int, revenue: int, cost: int) -> dict:
    """One day's food budget for the first shop."""
    return {
        "budget_name": "Plan",
        "budget_start_date": FIRST.isoformat(),
        "location_id": "LOC1",
        "date_key": key_of(FIRST.replace(day=offset).isoformat()),
        "category": "Food",
        "target_revenue": revenue,
        "target_cost": cost,
        "target_margin": revenue - cost,
    }


def cases() -> Rows:
    """One product in two shops; the second did not count stock on the latest day."""
    line = {
        "order_line_number": 1,
        "product_id": "P1",
        "location_id": "LOC1",
        "order_timestamp": at(2, 12),
        "quantity": 2,
        "line_total_amount": 20,
        "line_cost_amount": 8,
    }
    return {
        "stg_dim_product": [
            {"product_id": "P1", "product_name": "Bun", "category_level_1": "Food"}
        ],
        "stg_dim_location": [
            {"location_id": "LOC1", "location_name": "Hub"},
            {"location_id": "LOC2", "location_name": "Annex"},
        ],
        "stg_fact_inventory": [
            stock("LOC1", -1, 90, 30, 19, 0, 0, 101),
            stock("LOC1", 0, 101, 20, 40, 5, 10, 66),
            stock("LOC2", -3, 10, 0, 2, 0, 0, 8),
        ],
        "stg_fact_budget_daily": [budget(1, 100, 40), budget(2, 200, 80)],
        "stg_fact_order": [
            {**line, "order_id": "O1"},
            {**line, "order_id": "O2", "order_status": "Cancelled"},
        ],
    }


def check_products(run: Run) -> None:
    """Stock is each shop's latest count; goods sent elsewhere are not lost."""
    check(
        "dt_inventory_status: the latest count of each shop",
        rows(
            run,
            "select location_name, snapshot_date, current_quantity"
            " from dt_inventory_status order by 1",
        ),
        [("Annex", day(-3), 8), ("Hub", day(0), 66)],
    )
    check(
        "dt_inventory_health: days of stock, turn and shrinkage",
        rows(
            run,
            "select forward_days_of_supply, inventory_turn_ratio, shrinkage_pct"
            f" from dt_inventory_health where snapshot_date = date '{day(0)}'",
        ),
        [(1.65, 0.48, 0.04)],
    )
    check(
        "vw_stg_inventory: a row a shop and day",
        rows(
            run,
            "select ending_inventory_qty, sold_qty, waste_qty"
            " from vw_stg_inventory order by 1",
        ),
        [(8, 2, 0), (66, 40, 5), (101, 19, 0)],
    )
    check(
        "dt_budget_vs_actual: the month's targets and planned shares",
        rows(
            run,
            "select location_name, budget_category, reporting_days,"
            " total_target_revenue, total_target_cost, total_target_margin,"
            " avg_daily_target_revenue, planned_cost_pct, planned_margin_pct"
            " from dt_budget_vs_actual",
        ),
        [("Hub", "Food", 2, 300, 120, 180, 150, 0.4, 0.6)],
    )
    check(
        "dt_product_daypart_performance: sales that were not cancelled",
        rows(
            run,
            "select product_name, daypart, units_sold, gross_sales_amount,"
            " cogs_amount, gross_profit_amount from dt_product_daypart_performance",
        ),
        [("Bun", "Lunch", 2, 20, 8, 12)],
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([cases()])
    check_products(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
