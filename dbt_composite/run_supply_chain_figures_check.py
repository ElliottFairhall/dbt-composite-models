"""Purchasing, receiving, vendor and stock reports against hand-written cases.

Part of testing plan T4. Written for the purchasing team (what was bought, from
whom, what arrived and what is still due) and the stock controllers (what is on
hand, what is on the way and what is about to run out). All the dates sit in the
last whole month. Run with the snowflake-codebase environment::

    python run_supply_chain_figures_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from datetime import date, timedelta

from run_figures_check import Rows, build, result, rows
from run_hiring_support_figures_check import MONTH
from run_product_analytics_figures_check import merged
from run_scenarios import Run, check

SRC = "scm"
MON = MONTH.replace(day=8) + timedelta(days=(7 - MONTH.replace(day=8).weekday()) % 7)


def on(number: int) -> date:
    """A day of the last whole month."""
    return MONTH.replace(day=number)


def iso(number: int) -> str:
    """A day of the last whole month as the text a query returns."""
    return on(number).isoformat()


def key(number: int) -> int:
    """A day of the last whole month as a date key."""
    return int(on(number).strftime("%Y%m%d"))


def line(
    order: str, number: int, vendor: str, ordered: int, cost: float, **more: object
) -> dict:
    """One purchase order line, ordered on day 3 into the Hub and not yet delivered."""
    return {
        "purchase_order_id": order,
        "purchase_order_line_number": number,
        "vendor_id": vendor,
        "location_id": "L1",
        "product_id": "P1",
        "order_date_key": key(3),
        "expected_delivery_date": on(10).isoformat(),
        "order_quantity": ordered,
        "unit_cost": cost,
        "total_cost": ordered * cost,
        "currency_code": "USD",
        "status": "Partially Received",
        "source_system": SRC,
        **more,
    }


def receipt(
    order: str,
    number: int,
    name: str,
    when: int,
    counts: tuple[int, int, float],
    **more: object,
) -> dict:
    """One receipt against a purchase order line, with the quantity accepted, rejected and its unit cost."""
    got, bad, cost = counts
    return {
        "purchase_order_id": order,
        "purchase_order_line_number": number,
        "receipt_number": name,
        "receiving_date_key": key(when),
        "location_id": "L1",
        "product_id": "P1",
        "received_quantity": got,
        "quantity_rejected": bad,
        "received_unit_cost": cost,
        "source_system": SRC,
        **more,
    }


def purchasing() -> Rows:
    """Five order lines (one cancelled, one for an unknown vendor, one in pounds) and their receipts."""
    done = {"status": "Closed"}
    return {
        "stg_fact_exchange_rate": [
            {
                "rate_date": on(when).isoformat(),
                "from_currency_code": "GBP",
                "to_currency_code": "USD",
                "rate_type": "Average",
                "exchange_rate": rate,
            }
            for when, rate in ((5, 2.0), (16, 2.5))
        ],
        "stg_dim_vendor": [
            {
                "vendor_id": "V1",
                "vendor_name": "Acme",
                "vendor_type": "Supplier",
                "risk_rating": "Medium",
                "source_system": SRC,
            },
            {
                "vendor_id": "V2",
                "vendor_name": "Beta",
                "vendor_type": "Supplier",
                "risk_rating": "Low",
                "source_system": SRC,
            },
        ],
        "stg_dim_location": [
            {
                "location_id": "L1",
                "location_name": "Hub",
                "market": "North",
                "source_system": SRC,
            },
            {
                "location_id": "L2",
                "location_name": "Annex",
                "market": "South",
                "source_system": SRC,
            },
        ],
        "stg_dim_product": [
            {
                "product_id": "P1",
                "product_name": "Bun",
                "category_level_1": "Food",
                "source_system": SRC,
            },
            {
                "product_id": "P2",
                "product_name": "Roll",
                "category_level_1": "Food",
                "source_system": SRC,
            },
            {
                "product_id": "P3",
                "product_name": "Loaf",
                "category_level_1": "Food",
                "source_system": SRC,
            },
            {
                "product_id": "P4",
                "product_name": "Bagel",
                "category_level_1": "Food",
                "source_system": SRC,
            },
        ],
        "stg_fact_purchase_order": [
            line(
                "PO1", 1, "V1", 100, 2.0, actual_delivery_date=on(9).isoformat(), **done
            ),
            line("PO1", 2, "V1", 50, 4.0, actual_delivery_date=on(12).isoformat()),
            line(
                "PO2",
                1,
                "V1",
                10,
                10.0,
                order_date_key=key(5),
                currency_code="GBP",
                expected_delivery_date=on(15).isoformat(),
            ),
            line("PO3", 1, "V2", 20, 5.0, status="Cancelled"),
            line(
                "PO4",
                1,
                "VX",
                10,
                3.0,
                order_date_key=key(4),
                expected_delivery_date=on(12).isoformat(),
                actual_delivery_date=on(12).isoformat(),
                **done,
            ),
        ],
        "stg_fact_receiving": [
            receipt("PO1", 1, "RC1", 9, (100, 0, 2.0)),
            receipt(
                "PO1",
                2,
                "RC2",
                12,
                (30, 5, 4.0),
                temperature_on_receipt_f=40,
                rejection_reason="Damaged",
            ),
            receipt("PO2", 1, "RC3", 16, (4, 0, 10.0)),
            receipt("PO4", 1, "RC4", 12, (10, 0, 3.0)),
            receipt("PO1", 1, "RC5", 9, (5, 0, 2.0), location_id="L9"),
        ],
    }


def stock(
    product: str, place: str, offset: int, ending: int, sold: int, **more: object
) -> dict:
    """One day's stock count, offset from the busy week's Monday."""
    when = MON + timedelta(days=offset)
    return {
        "product_id": product,
        "location_id": place,
        "snapshot_date": when.isoformat(),
        "date_key": int(when.strftime("%Y%m%d")),
        "ending_inventory_qty": ending,
        "sold_qty": sold,
        "unit_cost": 2,
        "reorder_point": 50,
        "is_out_of_stock": False,
        "source_system": SRC,
        **more,
    }


def inventory() -> Rows:
    """Stock counts: a product counted over a week, one sold out, one counted only before, one unknown."""
    return {
        "stg_fact_inventory": [
            stock("P1", "L1", 0, 10, 5, days_of_supply=2),
            stock("P1", "L1", 1, 20, 5, is_out_of_stock=True, days_of_supply=4),
            stock("P1", "L1", 2, 30, 5, days_of_supply=6),
            stock("P2", "L1", 2, 0, 0, is_out_of_stock=True, reorder_point=5),
            stock("P3", "L2", -3, 8, 0, days_of_supply=3),
            stock("P4", "L1", 2, 90, 3, days_of_supply=20),
            stock("P9", "L1", 2, 7, 1, days_of_supply=7),
        ]
    }


def monthly() -> Rows:
    """Vendor months as the vendor supplied them: two for Acme, one for an unknown vendor."""

    def month(vendor: str, back: int, orders: int, on_time: int, quality: int) -> dict:
        return {
            "vendor_id": vendor,
            "month_start_date": (MONTH - timedelta(days=back))
            .replace(day=1)
            .isoformat(),
            "total_orders": orders,
            "on_time_orders": on_time,
            "on_time_pct": on_time * 100 / orders,
            "quality_score": quality,
            "source_system": SRC,
        }

    return {
        "stg_fact_vendor_performance_monthly": [
            month("V1", 5, 10, 9, 90),
            month("V1", 0, 30, 15, 70),
            month("VZ", 0, 10, 5, 80),
        ]
    }


def check_purchasing(run: Run) -> None:
    """Orders, receipts and what is still due."""
    check(
        "dt_po_tracking: orders by vendor and status; spend in dollars; cancelled orders cost nothing",
        rows(
            run,
            "select vendor_name, status, order_count, total_quantity_ordered, total_quantity_received,"
            " quantity_rejected, total_spend, delivered_count, on_time_count, on_time_delivery_rate,"
            " overdue_open_count from dt_po_tracking order by 1, 2",
        ),
        [
            ("Acme", "Closed", 1, 100, 105, 0, 200, 1, 1, 1, 0),
            ("Acme", "Partially Received", 2, 60, 34, 5, 400, 1, 0, 0, 1),
            ("Beta", "Cancelled", 1, 0, 0, 0, 0, 0, 0, None, 0),
            ("Unknown vendor", "Closed", 1, 10, 10, 0, 30, 1, 1, 1, 0),
        ],
    )
    check(
        "dt_purchase_order_summary: a day's orders by vendor and place, cancelled lines apart",
        rows(
            run,
            "select order_date, vendor_name, purchase_order_count, po_line_count, ordered_quantity,"
            " total_cost, avg_unit_cost, completed_line_count, cancelled_line_count, on_time_line_count,"
            " avg_planned_lead_days, avg_actual_lead_days from dt_purchase_order_summary order by 1, 2",
        ),
        [
            (iso(3), "Acme", 1, 2, 150, 400, 2.67, 2, 0, 1, 7, 7.5),
            (iso(3), "Beta", 1, 1, 0, 0, None, 0, 1, 0, None, None),
            (iso(4), "Unknown vendor", 1, 1, 10, 30, 3, 1, 0, 1, 8, 8),
            (iso(5), "Acme", 1, 1, 10, 200, 20, 1, 0, 0, 10, None),
        ],
    )
    check(
        "dt_receiving_quality_summary: what arrived, in dollars at the day's rate, kept when the place is unknown",
        rows(
            run,
            "select receipt_date, vendor_name, location_name, received_quantity, received_cost,"
            " quantity_rejected, rejected_cost, avg_receipt_temperature_f, rejection_event_count,"
            " rejection_rate from dt_receiving_quality_summary order by 1, 2, 3",
        ),
        [
            (iso(9), "Acme", "Hub", 100, 200, 0, 0, None, 0, 0),
            (iso(9), "Acme", "Unknown location", 5, 10, 0, 0, None, 0, 0),
            (iso(12), "Acme", "Hub", 30, 120, 5, 20, 40, 1, 0.14),
            (iso(12), "Unknown vendor", "Hub", 10, 30, 0, 0, None, 0, 0),
            (iso(16), "Acme", "Hub", 4, 100, 0, 0, None, 0, 0),
        ],
    )
    check(
        "vw_stg_purchase_orders: one row for every order line, cancelled ones with their status",
        rows(
            run,
            "select purchase_order_id, status, order_quantity, total_cost, currency_code from vw_stg_purchase_orders"
            " order by 1, 2, 3",
        ),
        [
            ("PO1", "Closed", 100, 200, "USD"),
            ("PO1", "Partially Received", 50, 200, "USD"),
            ("PO2", "Partially Received", 10, 100, "GBP"),
            ("PO3", "Cancelled", 20, 100, "USD"),
            ("PO4", "Closed", 10, 30, "USD"),
        ],
    )


def check_vendors(run: Run) -> None:
    """The vendor's day, month and standing."""
    check(
        "dt_vendor_performance: orders on the day placed and receipts on the day received",
        rows(
            run,
            "select metric_date, vendor_name, location_name, po_cost, ordered_quantity, po_line_count,"
            " on_time_line_count, delivered_line_count, avg_planned_lead_days, avg_actual_lead_days,"
            " received_quantity, rejected_quantity, received_cost from dt_vendor_performance order by 1, 2, 3",
        ),
        [
            (iso(3), "Acme", "Hub", 400, 150, 2, 1, 2, 7, 7.5, 0, 0, 0),
            (iso(4), "Unknown vendor", "Hub", 30, 10, 1, 1, 1, 8, 8, 0, 0, 0),
            (iso(5), "Acme", "Hub", 200, 10, 1, 0, 0, 10, None, 0, 0, 0),
            (iso(9), "Acme", "Hub", 0, 0, 0, 0, 0, None, None, 100, 0, 200),
            (iso(9), "Acme", "Unknown location", 0, 0, 0, 0, 0, None, None, 5, 0, 10),
            (iso(12), "Acme", "Hub", 0, 0, 0, 0, 0, None, None, 30, 5, 120),
            (iso(12), "Unknown vendor", "Hub", 0, 0, 0, 0, 0, None, None, 10, 0, 30),
            (iso(16), "Acme", "Hub", 0, 0, 0, 0, 0, None, None, 4, 0, 100),
        ],
    )
    check(
        "vw_vendor_scorecard: a month of the day figures, rates worked from the totals",
        rows(
            run,
            "select vendor_name, market, po_cost, ordered_quantity, received_quantity, rejected_quantity,"
            " po_line_count, on_time_line_count, avg_planned_lead_days, avg_actual_lead_days,"
            " on_time_rate, rejection_rate from vw_vendor_scorecard order by 1, 2",
        ),
        [
            ("Acme", "North", 600, 160, 134, 5, 3, 1, 8, 7.5, 0.5, 0.04),
            ("Acme", None, 0, 0, 5, 0, 0, 0, None, None, None, 0),
            ("Unknown vendor", "North", 30, 10, 10, 0, 1, 1, 8, 8, 1, 0),
        ],
    )
    check(
        "dt_vendor_scorecard: the vendor's months weighted by their orders",
        rows(
            run,
            "select vendor_name, avg_on_time_delivery_rate, avg_quality_score, total_orders, reporting_months"
            " from dt_vendor_scorecard order by 1",
        ),
        [
            ("Acme", 0.6, 75, 40, 2),
            ("Unknown vendor", 0.5, 80, 10, 1),
        ],
    )


def check_stock(run: Run) -> None:
    """What is on hand, on the way and running low."""
    check(
        "dt_inventory_vs_orders: each place's latest count and what is still to arrive",
        rows(
            run,
            "select product_name, location_name, quantity_on_hand, reorder_level, inbound_quantity,"
            " total_available from dt_inventory_vs_orders order by 1, 2",
        ),
        [
            ("Bagel", "Hub", 90, 50, 0, 90),
            ("Bun", "Hub", 30, 50, 21, 51),
            ("Loaf", "Annex", 8, 50, 0, 8),
            ("Roll", "Hub", 0, 5, 0, 0),
            ("Unknown product", "Hub", 7, 50, 0, 7),
        ],
    )
    check(
        "dt_inventory_turnover_weekly: turnover and days of stock over the days counted",
        rows(
            run,
            "select product_name, avg_inventory_qty, total_sold_qty, turnover_rate, dsi,"
            " days_out_of_stock, stockout_rate from dt_inventory_turnover_weekly"
            " where report_week = date_trunc('week', date '"
            + MON.isoformat()
            + "') order by 1",
        ),
        [
            ("Bagel", 90, 3, 0.03, 30, 0, 0),
            ("Bun", 20, 15, 0.75, 4, 1, 0.33),
            ("Roll", 0, 0, None, None, 1, 1),
            ("Unknown product", 7, 1, 0.14, 7, 0, 0),
        ],
    )
    check(
        "view_supply_chain_risk: only the latest count, sold out first, with the vendor to chase",
        rows(
            run,
            "select product_name, location_name, days_of_supply, vendor_name, vendor_risk_level,"
            " vendor_on_time_pct, overall_risk_rating from view_supply_chain_risk order by 1",
        ),
        [
            ("Bun", "Hub", 6, "Acme", "Medium", 0.5, "MEDIUM"),
            ("Loaf", "Annex", 3, None, None, None, "HIGH"),
            ("Roll", "Hub", None, None, None, None, "HIGH"),
            ("Unknown product", "Hub", 7, None, None, None, "MEDIUM"),
        ],
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([merged(purchasing(), inventory(), monthly())])
    check_purchasing(run)
    check_vendors(run)
    check_stock(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
