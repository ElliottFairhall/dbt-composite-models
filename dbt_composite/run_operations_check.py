"""Check the ERP operations and business measure facts against answers worked out by hand.

A month or two of made-up but realistic activity: purchase orders received and billed, orders
shipped, invoiced and paid, stock moving through a warehouse, quotas, opportunities, employees
joining and leaving, support tickets, survey answers, subscriptions, marketing spend and an A/B
test. The models are built on DuckDB, the reports are translated as in
``run_reporting_check.py`` to confirm they still build, and each figure is compared with the expected one::

    pip install sqlglot
    python run_operations_check.py
"""

from __future__ import annotations

import logging
import sys
from typing import Any

import duckdb

from run_accounting_check import load, one, rounded
from run_reporting_check import create_all
from run_scenarios import CHECKS, FAILURES, Run, check

LOG = logging.getLogger("composite_scenarios")
Rows = dict[str, list[dict[str, Any]]]


def purchasing() -> Rows:
    """Purchase orders, receipts, bills and payments (procure to pay)."""
    po = [
        ("PO1", 1, 100, 2.0),
        ("PO1", 2, 50, 4.0),
        ("PO2", 1, 10, 1.0),
        ("PO3", 1, 10, 10.0),
        ("PO4", 1, 20, 1.0),
    ]
    return {
        "stg_fact_purchase_order": [
            {
                "purchase_order_id": order,
                "purchase_order_line_number": line,
                "vendor_id": "V1",
                "order_date_key": 20260105,
                "order_quantity": qty,
                "unit_cost": cost,
                "total_cost": qty * cost,
            }
            for order, line, qty, cost in po
        ],
        "stg_fact_receiving": [
            {
                "purchase_order_id": "PO1",
                "receipt_number": "RC1",
                "purchase_order_line_number": 1,
                "receiving_date_key": 20260110,
                "received_quantity": 100,
                "quantity_rejected": 0,
            },
            {
                "purchase_order_id": "PO1",
                "receipt_number": "RC1",
                "purchase_order_line_number": 2,
                "receiving_date_key": 20260110,
                "received_quantity": 50,
                "quantity_rejected": 5,
            },
            {
                "purchase_order_id": "PO3",
                "receipt_number": "RC2",
                "purchase_order_line_number": 1,
                "receiving_date_key": 20260112,
                "received_quantity": 10,
                "quantity_rejected": 0,
            },
            {
                "purchase_order_id": "PO4",
                "receipt_number": "RC3",
                "purchase_order_line_number": 1,
                "receiving_date_key": 20260113,
                "received_quantity": 20,
                "quantity_rejected": 20,
            },
        ],
        "stg_fact_ap_bill": [
            {
                "bill_id": "B1",
                "line_number": 1,
                "purchase_order_id": "PO1",
                "purchase_order_line_number": 1,
                "bill_date": "2026-01-12",
                "quantity": 100,
                "line_amount": 200,
                "is_credit_note": False,
            },
            {
                "bill_id": "B1",
                "line_number": 2,
                "purchase_order_id": "PO1",
                "purchase_order_line_number": 2,
                "bill_date": "2026-01-12",
                "quantity": 50,
                "line_amount": 200,
                "is_credit_note": False,
            },
            {
                "bill_id": "B2",
                "line_number": 1,
                "purchase_order_id": "PO3",
                "purchase_order_line_number": 1,
                "bill_date": "2026-01-15",
                "quantity": 10,
                "line_amount": 120,
                "is_credit_note": False,
            },
        ],
        "stg_fact_ap_payment": [
            {
                "payment_id": "P1",
                "application_line_number": 1,
                "bill_id": "B1",
                "payment_date": "2026-01-30",
                "payment_amount": 400,
                "is_void": False,
            },
        ],
    }


# O1 is fulfilled 24 hours after it was placed, O2 48 hours after.
FULFILLED = {"O1": "2026-01-03 09:00:00", "O2": "2026-02-17 09:00:00"}


def selling() -> Rows:
    """Orders, shipments, invoices, receipts and stock movements (order to cash)."""
    orders = [
        (
            "O1",
            1,
            "C1",
            "2026-01-02 09:00:00",
            60,
            "In-Store",
        ),  # the code map reads In-Store as POS
        ("O1", 2, "C1", "2026-01-02 09:00:00", 40, "In-Store"),
        (
            "O2",
            1,
            "C1",
            "2026-02-15 09:00:00",
            50,
            "Drive-Through",
        ),  # not mapped: passes through
        ("O3", 1, "C2", "2026-01-20 09:00:00", 80, None),
    ]
    stock = [
        (
            "T1",
            "2026-01-05 08:00:00",
            "101",
            100,
            200,
        ),  # a client code the code map reads as Receipt
        ("T2", "2026-01-20 08:00:00", "Sale", -30, -60),
        ("T3", "2026-01-25 08:00:00", "Write-off", -5, -10),
        ("T4", "2026-02-03 08:00:00", "Receipt", 50, 100),
        ("T5", "2026-02-10 08:00:00", "Adjustment", -2, -4),
    ]
    return {
        "stg_fact_order": [
            {
                "order_id": o,
                "order_line_number": n,
                "customer_id": c,
                "order_timestamp": t,
                "line_total_amount": a,
                "order_channel": channel,
                "requires_shipping": o in ("O1", "O2"),
                "fulfilled_timestamp": FULFILLED.get(o),
                "quantity": 2,
                "line_cost_amount": 10,
            }
            for o, n, c, t, a, channel in orders
        ],
        "stg_fact_shipment": [
            {
                "shipment_id": "S1",
                "shipment_line_number": 1,
                "order_id": "O1",
                "order_line_number": 1,
                "carrier_name": "DHL",
                "ship_timestamp": "2026-01-03 10:00:00",
                "promised_delivery_date": "2026-01-06",
                "delivered_timestamp": "2026-01-05 12:00:00",
                "quantity_ordered": 6,
                "quantity_shipped": 6,
                "quantity_delivered": 6,
                "freight_cost": 5,
            },
            {
                "shipment_id": "S1",
                "shipment_line_number": 2,
                "order_id": "O1",
                "order_line_number": 2,
                "carrier_name": "DHL",
                "ship_timestamp": "2026-01-03 10:00:00",
                "promised_delivery_date": "2026-01-06",
                "delivered_timestamp": "2026-01-08 12:00:00",
                "quantity_ordered": 4,
                "quantity_shipped": 4,
                "quantity_delivered": 3,
                "freight_cost": 5,
            },
        ],
        "stg_fact_ar_invoice": [
            {
                "invoice_id": "INV9",
                "line_number": 1,
                "order_id": "O1",
                "invoice_date": "2026-01-04",
                "line_total": 100,
            },
        ],
        "stg_fact_ar_receipt": [
            {
                "receipt_id": "R9",
                "application_line_number": 1,
                "invoice_id": "INV9",
                "receipt_date": "2026-01-24",
                "applied_amount": 100,
                "is_reversed": False,
            },
        ],
        "stg_fact_inventory_transaction": [
            {
                "transaction_id": t,
                "line_number": 1,
                "transaction_timestamp": when,
                "product_id": "P1",
                "location_id": "L1",
                "transaction_type": kind,
                "quantity": qty,
                "extended_cost": value,
            }
            for t, when, kind, qty, value in stock
        ],
    }


def people() -> Rows:
    """Quotas, opportunities, employees and support tickets."""
    tickets = [
        ("T1", 0, 1, 5, False, False),
        ("T2", 1, 2, 2, False, False),
        ("T3", 0, 1, None, True, False),
        ("T4", 0, 3, 4, False, True),
    ]
    return {
        "stg_fact_sales_quota": [
            {
                "owner_id": "E1",
                "quota_period_start_date": "2026-01-01",
                "quota_period_end_date": "2026-03-31",
                "quota_type": "Bookings",
                "quota_amount": 1000,
            },
            {
                "owner_id": "E1",
                "quota_period_start_date": "2026-01-01",
                "quota_period_end_date": "2026-03-31",
                "quota_type": "New Logos",
                "quota_count": 2,
            },
            {
                "owner_id": "E2",
                "quota_period_start_date": "2026-01-01",
                "quota_period_end_date": "2026-03-31",
                "quota_type": "Revenue",
                "quota_amount": 1000,
                "currency_code": "USD",
            },
            {
                "owner_id": "E3",
                "quota_period_start_date": "2026-01-01",
                "quota_period_end_date": "2026-03-31",
                "quota_type": "Margin",
                "quota_amount": 1000,
                "currency_code": "EUR",
            },
        ],
        "stg_dim_opportunity": [
            {
                "opportunity_id": "OP4",
                "owner_id": "E2",
                "is_won": True,
                "amount": 100,
                "currency_code": "GBP",
                "amount_reporting_currency": 130,
                "closed_date": "2026-02-12",
            },
            {
                "opportunity_id": "OP5",
                "owner_id": "E2",
                "is_won": True,
                "amount": 200,
                "currency_code": "USD",
                "amount_reporting_currency": 200,
                "closed_date": "2026-02-12",
            },
            {
                "opportunity_id": "OP6",
                "owner_id": "E3",
                "is_won": True,
                "amount": 100,
                "currency_code": "GBP",
                "amount_reporting_currency": 130,
                "closed_date": "2026-02-12",
            },
            {
                "opportunity_id": "OP1",
                "owner_id": "E1",
                "is_won": True,
                "amount": 600,
                "closed_date": "2026-02-10",
            },
            {
                "opportunity_id": "OP2",
                "owner_id": "E1",
                "is_won": True,
                "amount": 300,
                "closed_date": "2026-04-02",
            },
            {
                "opportunity_id": "OP3",
                "owner_id": "E1",
                "is_won": False,
                "amount": 500,
                "closed_date": "2026-02-11",
            },
        ],
        "stg_dim_employee": [
            {"employee_id": "E1", "department": "Sales", "hire_date": "2025-12-15"},
            {
                "employee_id": "E2",
                "department": "Sales",
                "hire_date": "2026-01-10",
                "termination_date": "2026-02-20",
            },
            {
                "employee_id": "E3",
                "department": "Operations",
                "hire_date": "2025-11-01",
                "termination_date": "2026-01-31",
            },
            {
                "employee_id": "E4",
                "department": "Finance",
                "hire_date": "2025-11-10",
                "record_updated_timestamp": "2025-11-10 09:00:00",
            },
        ],
        "stg_fact_support_ticket": [
            {
                "ticket_id": t,
                "source_system": "desk",
                "channel": "email",
                "assigned_team": "A",
                "created_timestamp": "2026-01-09 09:00:00",
                "solved_timestamp": "2026-01-10 09:00:00",
                "reopen_count": reopens,
                "agent_touch_count": touches,
                "csat_score": csat,
                "is_escalated": escalated,
                "resolution_sla_breached": breached,
            }
            for t, reopens, touches, csat, escalated, breached in tickets
        ],
    }


def customers() -> Rows:
    """Survey answers, subscriptions, marketing spend and an experiment."""
    events = [
        (
            "EV1",
            "S1",
            "customer.subscription.created",
            "2026-01-05 00:00:00",
            None,
            100,
        ),
        (
            "EV2",
            "S2",
            "customer.subscription.created",
            "2026-01-06 00:00:00",
            None,
            200,
        ),
        ("EV3", "S1", "customer.subscription.updated", "2026-02-05 00:00:00", 100, 150),
        ("EV4", "S2", "customer.subscription.deleted", "2026-02-06 00:00:00", 200, 0),
        ("EV5", "S3", "customer.subscription.created", "2026-02-07 00:00:00", None, 50),
    ]
    assignments = [
        {
            "experiment_id": "EXP1",
            "user_id": f"{variant}{n}",
            "source_system": "app",
            "variant_name": variant,
            "is_control": variant == "A",
            "is_converted": n < converted,
            "assigned_timestamp": "2026-01-10 00:00:00",
        }
        for variant, converted in (("A", 20), ("B", 35))
        for n in range(200)
    ]
    return {
        "stg_fact_customer_feedback": [
            {
                "customer_id": f"C{n}",
                "date_key": 20260115,
                "feedback_source": "Survey",
                "feedback_type": "NPS",
                "nps_value": v,
            }
            for n, v in enumerate((10, 9, 8, 3, 0), start=1)
        ],
        "stg_fact_subscription_event": [
            {
                "event_id": e,
                "subscription_id": s,
                "event_type": kind,
                "event_timestamp": when,
                "previous_mrr": before,
                "new_mrr": after,
                "currency": "USD",
            }
            for e, s, kind, when, before, after in events
        ],
        "stg_fact_marketing_spend_daily": [
            {"date_key": 20260110, "channel_id": "search", "spend_amount": 600},
            {"date_key": 20260111, "channel_id": "search", "spend_amount": 300},
        ],
        "stg_dim_experiment": [
            {
                "experiment_id": "EXP1",
                "source_system": "app",
                "experiment_name": "New checkout",
            }
        ],
        "stg_fact_experiment_assignment": assignments,
    }


def check_operations(run: Run) -> None:
    """Procure to pay, order to cash, delivery and stock."""
    match = (
        "select purchase_order_id || '/' || cast(cast(purchase_order_line_number as integer)"
        " as varchar), match_status from fact_purchase_order_match"
    )
    status = {str(r[0]): r[1] for r in run.query(match)}
    check(
        "three-way match: status of each line",
        status,
        {
            "PO1/1": "Matched",
            "PO1/2": "Quantity variance",
            "PO2/1": "Open",
            "PO3/1": "Price variance",
            "PO4/1": "Rejected",
        },
    )
    variance = "select price_variance_amount from fact_purchase_order_match where purchase_order_id = 'PO3'"
    check(
        "three-way match: price variance amount", rounded(one(run, variance)), (20.0,)
    )
    cycle = (
        "select days_order_to_receipt, days_receipt_to_bill, days_bill_to_payment, days_order_to_payment"
        " from fact_procure_to_pay_cycle where purchase_order_id = 'PO1'"
    )
    check("procure to pay: days between steps", one(run, cycle), (5, 2, 18, 25))
    cash = (
        "select days_order_to_ship, days_ship_to_invoice, days_invoice_to_cash, days_order_to_cash,"
        " is_fully_collected from fact_order_to_cash_cycle where order_id = 'O1'"
    )
    check("order to cash: days between steps", one(run, cash), (1, 1, 20, 22, True))
    otif = (
        "select count(*), sum(case when is_on_time then 1 else 0 end), sum(case when is_in_full then 1 else 0 end),"
        " sum(case when is_otif then 1 else 0 end), avg(case when is_otif then 1.0 else 0 end), avg(transit_days),"
        " sum(freight_cost) / sum(quantity_shipped) from fact_shipment"
    )
    check(
        "on time in full: flags on the shipment lines",
        rounded(one(run, otif)),
        (2, 1, 1, 1, 0.5, 3.5, 1.0),
    )
    stock = (
        "select month_start_date, opening_quantity, quantity_in, quantity_out, closing_quantity, closing_value,"
        " cost_of_sales_value, shrinkage_value, stock_turn_in_month, adjustment_quantity from fact_inventory_balance_monthly"
    )
    months = {str(r[0]): rounded(r[1:], 3) for r in run.query(stock)}
    check(
        "stock: January movements, value, shrinkage and turn",
        months.get("2026-01-01"),
        (0.0, 100.0, 30.0, 65.0, 130.0, 60.0, 10.0, 0.923, -5.0),
    )
    check(
        "stock: February carries January's closing",
        rounded(months.get("2026-02-01", ())[:6]),
        (65.0, 50.0, 0.0, 113.0, 226.0, 0.0),
    )
    check(
        "stock: a month with no movement carries the balance",
        rounded(months.get("2026-03-01", ())[:5]),
        (113.0, 0.0, 0.0, 113.0, 226.0),
    )


def check_sales_and_people(run: Run) -> None:
    """Quotas, headcount and support quality."""
    sql = "select quota_type, achieved, attainment_pct from fact_quota_attainment"
    quota = {r[0]: rounded(r[1:]) for r in run.query(sql)}
    check(
        "quota: bookings counts the won deal closed in the period",
        quota.get("Bookings"),
        (600.0, 0.6),
    )
    check(
        "quota: another currency counts at its reporting amount",
        quota.get("Revenue"),
        (330.0, 0.33),
    )
    check(
        "quota: a deal with no rate leaves attainment empty",
        quota.get("Margin"),
        (None, None),
    )
    check("quota: new logos counts deals", quota.get("New Logos"), (1, 0.5))
    sql = (
        "select month_start_date, department, opening_headcount, starters, leavers,"
        " closing_headcount, attrition_rate, transfers_in, transfers_out"
        " from fact_headcount_monthly"
    )
    heads = {(str(r[0]), r[1]): rounded(r[2:], 3) for r in run.query(sql)}
    check(
        "headcount: January sales",
        heads.get(("2026-01-01", "Sales")),
        (1, 1, 0, 2, 0.0, 0, 0),
    )
    check(
        "headcount: February sales loses one of two",
        heads.get(("2026-02-01", "Sales")),
        (2, 0, 1, 1, 0.667, 0, 0),
    )
    check(
        "headcount: operations leaver on the last day of January",
        heads.get(("2026-01-01", "Operations")),
        (1, 0, 1, 0, 2.0, 0, 0),
    )
    check(
        "headcount: before the move, counted in the old department",
        heads.get(("2026-01-01", "Finance")),
        (1, 0, 0, 1, 0.0, 0, 0),
    )
    check(
        "headcount: the month of the move, out of the old department",
        heads.get(("2026-02-01", "Finance")),
        (1, 0, 0, 0, 0.0, 0, 1),
    )
    check(
        "headcount: and into the new one",
        heads.get(("2026-02-01", "Marketing")),
        (0, 0, 0, 1, 0.0, 1, 0),
    )
    check(
        "headcount: opening plus movements is closing in every row",
        one(
            run,
            "select count(*) from fact_headcount_monthly where opening_headcount"
            " + starters + transfers_in - leavers - transfers_out <> closing_headcount",
        ),
        (0,),
    )
    # the support measures as the semantic model defines them, on the ticket fact
    sql = (
        "select count(*),"
        " avg(case when coalesce(reopen_count, 0) = 0 and coalesce(agent_touch_count, 0) <= 1 then 1.0 else 0 end),"
        " avg(case when coalesce(reopen_count, 0) > 0 then 1.0 else 0 end),"
        " avg(case when is_escalated then 1.0 else 0 end),"
        " avg(case when resolution_sla_breached then 1.0 else 0 end),"
        " count(csat_score), avg(csat_score),"
        " sum(case when csat_score >= 4 then 1.0 else 0 end) / count(csat_score)"
        " from fact_support_ticket where solved_timestamp is not null"
    )
    check(
        "support: first-contact resolution, reopens, escalations, CSAT",
        rounded(one(run, sql), 3),
        (4, 0.5, 0.25, 0.25, 0.25, 3, 3.667, 0.667),
    )


def check_customers(run: Run) -> None:
    """NPS, retention, acquisition, lifecycle and experiments."""
    sql = (
        "select count(nps_value), sum(case when nps_value >= 9 then 1 else 0 end),"
        " sum(case when nps_value between 7 and 8 then 1 else 0 end),"
        " sum(case when nps_value <= 6 then 1 else 0 end),"
        " 100.0 * (sum(case when nps_value >= 9 then 1 else 0 end)"
        " - sum(case when nps_value <= 6 then 1 else 0 end)) / count(nps_value)"
        " from fact_customer_feedback"
    )
    check(
        "NPS: two promoters, one passive, two detractors",
        rounded(one(run, sql)),
        (5, 2, 1, 2, 0.0),
    )
    sql = (
        "select opening_mrr, new_mrr, expansion_mrr, churned_mrr, closing_mrr, gross_revenue_retention,"
        " net_revenue_retention from fact_revenue_retention_monthly where month_start_date = '2026-02-01'"
    )
    check(
        "retention: February opening, movements, GRR and NRR",
        rounded(one(run, sql), 3),
        (300.0, 50.0, 50.0, -200.0, 200.0, 0.333, 0.5),
    )
    sql = "select opening_mrr, closing_mrr from fact_revenue_retention_monthly where month_start_date = '2026-03-01'"
    check(
        "retention: a month with no movement carries MRR",
        rounded(one(run, sql)),
        (200.0, 200.0),
    )
    sql = (
        "select marketing_spend, new_customers, customer_acquisition_cost, average_first_order_value,"
        " revenue_per_new_customer_90_days, revenue_90_days_to_cac from fact_customer_acquisition_monthly"
        " where month_start_date = '2026-01-01'"
    )
    check(
        "acquisition: January CAC and 90-day revenue",
        rounded(one(run, sql), 3),
        (900.0, 2, 450.0, 90.0, 115.0, 0.256),
    )
    sql = (
        "select month_start_date, active_customers, new_customers, retained_customers,"
        " reactivated_customers, churned_customers from fact_customer_lifecycle_monthly"
    )
    life = {str(r[0]): r[1:] for r in run.query(sql)}
    check("lifecycle: January two new", life.get("2026-01-01"), (2, 2, 0, 0, 0))
    check(
        "lifecycle: February one retained, one churned",
        life.get("2026-02-01"),
        (1, 0, 1, 0, 1),
    )
    check(
        "lifecycle: March the last customer churns",
        life.get("2026-03-01"),
        (0, 0, 0, 0, 1),
    )
    sql = (
        "select users, conversions, conversion_rate, control_conversion_rate, relative_uplift, z_score,"
        " is_significant_95 from fact_experiment_result where variant_name = 'B'"
    )
    check(
        "experiment: B beats A, significant at 95%",
        rounded(one(run, sql), 3),
        (200, 35, 0.175, 0.1, 0.75, 2.178, True),
    )


def check_core(run: Run) -> None:
    """Client codes map to standard values; the retail calendar follows its pattern."""
    channel = "select order_channel from fact_order where order_id = 'O1' and order_line_number = 1"
    check(
        "code map: a client's channel code reads as the standard value",
        one(run, channel),
        ("POS",),
    )
    unmapped = "select order_channel from fact_order where order_id = 'O2' and order_line_number = 1"
    check(
        "code map: an unmapped value passes through",
        one(run, unmapped),
        ("Drive-Through",),
    )
    run.variables["retail_calendar"] = {
        "pattern": [4, 5, 4],
        "year_end_month": 1,
        "week_end_day": 6,
        "year_end_rule": "nearest",
    }
    check("retail calendar builds", run.dbt("run --select dim_date", 1), True)
    retail = (
        "select cast(full_date as varchar), retail_year, retail_quarter, retail_period, retail_week"
        " from dim_date where full_date in"
        " (date '2024-02-03', date '2025-03-02', date '2026-01-31', date '2026-02-01')"
    )
    found = {str(r[0]): tuple(int(str(v)) for v in r[1:]) for r in run.query(retail)}
    check(
        "retail calendar: 4-5-4 years end on the Saturday nearest 31 January",
        found,
        {
            "2024-02-03": (2023, 4, 12, 53),
            "2025-03-02": (2025, 1, 2, 5),
            "2026-01-31": (2025, 4, 12, 52),
            "2026-02-01": (2026, 1, 1, 1),
        },
    )


def extensions() -> Rows:
    """One work order, inspection, project, contract and the lines around them."""
    return {
        "stg_dim_bill_of_material": [
            {
                "bom_id": "B1",
                "line_number": 1,
                "parent_product_id": "P1",
                "component_product_id": "P2",
                "quantity_per": 2,
                "scrap_pct": 10,
            },
        ],
        "stg_fact_work_order": [
            {
                "work_order_id": "WO1",
                "product_id": "P1",
                "status": "TECO",
                "planned_quantity": 100,
                "completed_quantity": 90,
                "scrapped_quantity": 10,
                "planned_start_date": "2026-01-05",
                "planned_end_date": "2026-01-10",
                "actual_end_timestamp": "2026-01-12 16:00:00",
                "material_cost": 50,
                "labor_cost": 30,
                "overhead_cost": 10,
                "standard_cost": 80,
            },
        ],
        "stg_fact_quality_inspection": [
            {
                "inspection_id": "I1",
                "inspection_date": "2026-01-11",
                "work_order_id": "WO1",
                "sample_size": 50,
                "defects_found": 5,
                "result": "Rejected",
            },
            {
                "inspection_id": "I2",
                "inspection_date": "2026-01-12",
                "work_order_id": "WO1",
                "sample_size": 20,
                "defects_found": 0,
                "result": "Pass",
            },
        ],
        "stg_dim_project": [
            {
                "project_id": "PR1",
                "status": "Won",
                "billing_type": "T&M",
                "budget_amount": 10000,
                "budget_cost": 6000,
            },
        ],
        "stg_fact_timesheet_entry": [
            {
                "timesheet_entry_id": "T1",
                "work_date": "2026-01-05",
                "employee_id": "E1",
                "project_id": "PR1",
                "hours": 8,
                "billable_hours": 6,
                "bill_amount": 600,
                "cost_amount": 300,
                "entry_status": "Pending Approval",
            },
            {
                "timesheet_entry_id": "T2",
                "work_item_id": "W1",
                "work_date": "2026-01-06",
                "employee_id": "E1",
                "project_id": "PR1",
                "hours": 8,
                "billable_hours": 8,
                "bill_amount": 800,
                "cost_amount": 300,
                "entry_status": "Approved",
            },
            {
                "timesheet_entry_id": "T3",
                "work_date": "2026-01-07",
                "employee_id": "E1",
                "project_id": "PR1",
                "hours": 4,
                "billable_hours": 0,
                "bill_amount": 0,
                "cost_amount": 150,
                "entry_status": "Billed",
            },
        ],
        "stg_fact_project_milestone": [
            {
                "milestone_id": "M1",
                "project_id": "PR1",
                "due_date": "2026-02-01",
                "completed_date": "2026-02-04",
                "status": "Done",
            },
        ],
        "stg_dim_contract": [
            {
                "contract_id": "C1",
                "status": "Executed",
                "start_date": "2026-01-01",
                "end_date": "2026-12-31",
                "renewal_type": "Auto Renew",
            },
        ],
        "stg_fact_contract_obligation": [
            {
                "obligation_id": "O1",
                "contract_id": "C1",
                "due_date": "2026-03-01",
                "completed_date": "2026-03-05",
                "status": "Completed",
            },
            {
                "obligation_id": "O2",
                "contract_id": "C1",
                "due_date": "2026-04-01",
                "status": "Missed",
            },
        ],
        "stg_fact_contract_event": [
            {
                "contract_event_id": "CE1",
                "contract_id": "C1",
                "event_type": "Variation",
                "event_date": "2026-06-01",
            },
        ],
    }


def check_extensions(run: Run) -> None:
    """Manufacturing, professional services and contracts, then the sector switch."""
    sql = (
        "select total_actual_cost, cost_variance, yield_pct, schedule_variance_days, is_complete, status"
        " from fact_work_order where work_order_id = 'WO1'"
    )
    check(
        "manufacturing: work order cost, yield, lateness and mapped status",
        rounded(one(run, sql)),
        (90.0, 10.0, 90.0, 2.0, True, "Completed"),
    )
    sql = (
        "select inspection_id, defect_rate, is_pass, result from fact_quality_inspection"
        " order by inspection_id"
    )
    check(
        "manufacturing: inspection defect rate and mapped result",
        [rounded(tuple(r)) for r in run.query(sql)],
        [("I1", 10.0, False, "Fail"), ("I2", 0.0, True, "Pass")],
    )
    sql = (
        "select count(*) from fact_quality_inspection as i"
        " inner join fact_work_order as w on w.work_order_key = i.work_order_key"
    )
    check("manufacturing: inspections link to their work order", one(run, sql), (2,))
    sql = "select quantity_with_scrap from dim_bill_of_material where bom_id = 'B1'"
    check(
        "manufacturing: component quantity with scrap", rounded(one(run, sql)), (2.2,)
    )
    sql = "select budget_margin_amount, billing_type, status from dim_project where project_id = 'PR1'"
    check(
        "professional services: project margin and mapped billing type and status",
        rounded(one(run, sql)),
        (4000.0, "Time and Materials", "Active"),
    )
    sql = (
        "select count(*) from fact_timesheet_entry as t"
        " inner join dim_project as p on p.project_key = t.project_key"
    )
    check("professional services: time links to its project", one(run, sql), (3,))
    sql = (
        "select total_hours, billable_hours, non_billable_hours, utilization_pct, bill_amount,"
        " cost_amount, margin_amount from fact_utilization_monthly"
        " where month_start_date = date '2026-01-01'"
    )
    check(
        "professional services: January utilisation counts approved and invoiced time only",
        rounded(one(run, sql)),
        (12.0, 8.0, 4.0, 66.67, 800.0, 450.0, 350.0),
    )
    sql = "select days_late, is_complete, status from fact_project_milestone where milestone_id = 'M1'"
    check(
        "professional services: milestone days late and mapped status",
        rounded(one(run, sql)),
        (3.0, True, "Complete"),
    )
    sql = (
        "select status, term_months, is_auto_renew, is_open_ended from dim_contract"
        " where contract_id = 'C1'"
    )
    check(
        "contracts: mapped status, term and renewal flags",
        rounded(one(run, sql)),
        ("Active", 11.0, True, False),
    )
    sql = (
        "select obligation_id, status, days_late, is_open from fact_contract_obligation"
        " order by obligation_id"
    )
    check(
        "contracts: obligations, days late and mapped status",
        [rounded(tuple(r)) for r in run.query(sql)],
        [("O1", "Completed", 4.0, False), ("O2", "Breached", None, False)],
    )
    sql = "select count(*) from fact_contract_obligation as o inner join dim_contract as c on c.contract_key = o.contract_key"
    check("contracts: obligations link to their contract", one(run, sql), (2,))
    sql = "select event_type from fact_contract_event where contract_event_id = 'CE1'"
    check("contracts: event type mapped", one(run, sql), ("Amended",))
    for sectors, expected in (
        (
            ["contracts"],
            {"dim_contract", "fact_contract_obligation", "fact_contract_event"},
        ),
        ([], set()),
    ):
        run.variables["sectors"] = sectors
        run.dbt(
            "ls --resource-type model --select path:models/sectors --output name", 1
        )
        listed = {w for w in run.output.split() if w.startswith(("dim_", "fact_"))}
        check(f"sectors {sectors}: only those extensions build", listed, expected)
    run.variables.pop("sectors", None)


def work_management() -> Rows:
    """One sprint, three work items and their status changes."""
    return {
        "stg_dim_sprint": [
            {
                "sprint_id": "SP1",
                "project_id": "PR1",
                "status": "Closed",
                "committed_points": 10,
                "completed_points": 8,
            },
        ],
        "stg_dim_work_item": [
            {
                "work_item_id": "W1",
                "item_type": "Feature",
                "status": "Complete",
                "priority": "Highest",
                "project_id": "PR1",
                "sprint_id": "SP1",
                "created_timestamp": "2026-01-05 09:00:00",
                "due_date": "2026-01-10",
                "completed_timestamp": "2026-01-12 17:00:00",
                "estimate_hours": 8,
                "actual_hours": 10,
                "story_points": 5,
            },
            {
                "work_item_id": "W2",
                "item_type": "Task",
                "status": "Doing",
                "priority": "Normal",
                "project_id": "PR1",
                "created_timestamp": "2026-01-20 09:00:00",
                "due_date": "2026-01-25",
            },
            {
                "work_item_id": "W3",
                "item_type": "Task",
                "status": "Closed",
                "priority": "Low",
                "project_id": "PR1",
                "created_timestamp": "2026-02-03 09:00:00",
                "due_date": "2026-02-15",
                "completed_timestamp": "2026-02-10 10:00:00",
                "story_points": 3,
            },
        ],
        "stg_fact_work_item_status_change": [
            {
                "status_change_id": "SC1",
                "work_item_id": "W1",
                "from_status": "To Do",
                "to_status": "Doing",
                "changed_timestamp": "2026-01-06 09:00:00",
            },
            {
                "status_change_id": "SC2",
                "work_item_id": "W1",
                "from_status": "Doing",
                "to_status": "Complete",
                "changed_timestamp": "2026-01-12 17:00:00",
            },
        ],
    }


def check_work_management(run: Run) -> None:
    """Work item flags, mapped codes, status changes, sprint and the monthly summary."""
    sql = (
        "select item_type, status, priority, is_open, is_complete, is_late, cycle_time_days, hours_variance"
        " from dim_work_item where work_item_key <> '-1' order by work_item_id"
    )
    check(
        "work management: mapped codes, flags, cycle time and hours variance",
        [rounded(tuple(r)) for r in run.query(sql)],
        [
            ("Story", "Done", "Urgent", False, True, True, 7.0, 2.0),
            ("Task", "In Progress", "Medium", True, False, False, None, None),
            ("Task", "Done", "Low", False, True, False, 7.0, None),
        ],
    )
    sql = "select status, completion_pct from dim_sprint where sprint_id = 'SP1'"
    check(
        "work management: sprint status and completion",
        rounded(one(run, sql)),
        ("Completed", 80.0),
    )
    sql = (
        "select s.from_status, s.to_status from fact_work_item_status_change as s"
        " inner join dim_work_item as w on w.work_item_key = s.work_item_key order by s.status_change_id"
    )
    check(
        "work management: status changes map and link to their item",
        [tuple(r) for r in run.query(sql)],
        [("Not Started", "In Progress"), ("In Progress", "Done")],
    )
    sql = (
        "select count(*) from dim_work_item as w"
        " inner join dim_project as p on p.project_key = w.project_key"
        " inner join dim_sprint as s on s.sprint_key = w.sprint_key where w.work_item_id = 'W1'"
    )
    check(
        "work management: items link to their project and sprint", one(run, sql), (1,)
    )
    sql = (
        "select count(*) from fact_timesheet_entry as t"
        " inner join dim_work_item as w on w.work_item_key = t.work_item_key"
        " where w.work_item_key <> '-1'"
    )
    check("work management: time links to its task", one(run, sql), (1,))
    sql = (
        "select cast(month_start_date as varchar), opened_count, completed_count, backlog_end_count,"
        " late_completed_count, completed_story_points, avg_cycle_time_days"
        " from fact_work_item_monthly order by month_start_date"
    )
    check(
        "work management: monthly opened, completed, backlog, late and points",
        [rounded(tuple(r)) for r in run.query(sql)],
        [("2026-01-01", 2, 1, 1, 1, 5.0, 7.0), ("2026-02-01", 1, 1, 1, 0, 3.0, 7.0)],
    )


def check_order_reports(run: Run) -> None:
    """The four order reports, against O1 (100), O2 (50) and O3 (80)."""
    sql = (
        "select cast(order_date as varchar), sum(order_count), sum(order_line_count),"
        " sum(units_sold), sum(gross_sales_amount), sum(gross_profit_amount)"
        " from dt_daily_location_sales group by 1"
    )
    check(
        "daily sales: orders, lines, units, sales and profit by day",
        {r[0]: rounded(r[1:]) for r in run.query(sql)},
        {
            "2026-01-02": (1, 2, 4, 100, 80),
            "2026-01-20": (1, 1, 2, 80, 70),
            "2026-02-15": (1, 1, 2, 50, 40),
        },
    )
    sql = (
        "select cast(cast(report_week as date) as varchar), sum(total_orders),"
        " max(avg_hours_to_fulfill), max(fulfilled_within_24h_rate),"
        " sum(cancelled_orders) from dt_fulfillment_performance group by 1"
    )
    check(
        "fulfilment: a two-line order counts once; only orders that ship",
        {r[0]: rounded(r[1:]) for r in run.query(sql)},
        {"2025-12-29": (1, 24, 1, 0), "2026-02-09": (1, 48, 0, 0)},
    )
    sql = (
        "select count(*), sum(units_sold), sum(gross_sales_amount),"
        " sum(gross_sales_amount - cogs_amount - gross_profit_amount)"
        " from vw_daypart_scorecard"
    )
    check(
        "daypart: every line lands in a daypart and the money adds up",
        rounded(one(run, sql)[1:]),
        (8, 230, 0),
    )
    sql = (
        "select count(*), count(distinct order_line_key), sum(line_total_amount),"
        " sum(promo_discount_amount) from vw_stg_orders"
    )
    check(
        "order staging view: one row a line without promotions",
        rounded(one(run, sql)),
        (4, 4, 230, 0),
    )


def overwrite_employees(run: Run) -> bool:
    """Merge the employee feed as the pipeline does, then build headcount again.

    The merge overwrites rows in place and re-stamps every one, changed or not. E4 has moved
    from Finance to Marketing.
    """
    with duckdb.connect(str(run.work / "integrated_db.duckdb")) as db:
        db.execute(
            "update reference_data.stg_dim_employee set"
            " record_updated_timestamp = timestamp '2026-02-15 09:00:00',"
            " department = case when employee_id = 'E4' then 'Marketing' else department end"
        )
    return run.dbt("run --select +fact_headcount_monthly", 1)


def delete_at_source(run: Run) -> bool:
    """Flag one order line and one customer as deleted, as a merge would, and build again."""
    run.variables["reporting"] = False
    with duckdb.connect(str(run.work / "integrated_db.duckdb")) as db:
        db.execute(
            "insert into reference_data.stg_dim_customer"
            " (customer_id, record_updated_timestamp, load_timestamp)"
            " values ('C2', timestamp '2026-02-20', timestamp '2026-02-20')"
        )
    if not run.dbt("run --select +dim_customer", 2):
        return False
    with duckdb.connect(str(run.work / "integrated_db.duckdb")) as db:
        db.execute(
            "update orders.stg_fact_order set is_deleted = true,"
            " load_timestamp = timestamp '2026-03-01 09:00:00'"
            " where order_id = 'O1' and order_line_number = 2"
        )
        db.execute(
            "update reference_data.stg_dim_customer set is_deleted = true,"
            " record_updated_timestamp = timestamp '2026-03-01 09:00:00'"
            " where customer_id = 'C2'"
        )
    return run.dbt("run --select +fact_order +dim_customer", 3)


def check_deleted_rows(run: Run) -> None:
    """D1: nothing is removed, and deleted rows leave totals and current lists."""
    check("deleted rows: the project builds", delete_at_source(run), True)
    check(
        "deleted line: still in the fact, flagged",
        rounded(
            one(
                run,
                "select count(*), sum(case when is_deleted then 1 else 0 end),"
                " sum(line_total_amount) from fact_order",
            )
        ),
        (4, 1, 230),
    )
    check(
        "deleted line: left out of daily sales",
        rounded(
            one(
                run,
                "select sum(order_line_count), sum(gross_sales_amount)"
                " from dt_daily_location_sales",
            )
        ),
        (3, 190),
    )
    check(
        "deleted customer: the old version stays and a flagged one is current",
        run.query(
            "select is_current, is_deleted from dim_customer where customer_id = 'C2'"
            " order by effective_from"
        ),
        [(False, False), (True, True)],
    )


def main() -> int:
    """Build every domain from the activity, create the reports and check them."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None, reporting=False)
    load(
        run,
        {
            **purchasing(),
            **selling(),
            **people(),
            **customers(),
            **extensions(),
            **work_management(),
        },
    )
    check("every domain builds", run.dbt("seed", 1) and run.dbt("run", 1), True)
    check("an overwritten feed builds again", overwrite_employees(run), True)
    check(
        "only the record that changed gets a new version",
        one(run, "select count(*) from dim_employee where employee_key <> '-1'"),
        (5,),
    )
    run.variables["reporting"] = True
    check("the reports compile", run.dbt("compile", 1), True)
    _, failures = create_all(run)
    for name, reason in sorted(failures.items()):
        LOG.info("FAIL  %s: %s", name, reason)
    check("every report is created", failures, {})
    check_operations(run)
    check_order_reports(run)
    check_sales_and_people(run)
    check_customers(run)
    check_core(run)
    check_extensions(run)
    check_work_management(run)
    check_deleted_rows(run)
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
