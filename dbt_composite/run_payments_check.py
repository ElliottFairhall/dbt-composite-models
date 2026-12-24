"""The four payments reports against hand-written payments, attempts and disputes.

Two currencies, a declined attempt, and disputes raised on a day with no transactions.
Run with the snowflake-codebase environment::

    python run_payments_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

import logging
import sys
from datetime import date, timedelta

from run_accounting_check import load
from run_reporting_check import create_all
from run_scenarios import CHECKS, FAILURES, Run, check

LOG = logging.getLogger("run_payments_check")
TODAY = date.today()
Rows = dict[str, list[dict[str, object]]]


def ago(days: int) -> date:
    """The date that many days before today."""
    return TODAY - timedelta(days=days)


def attempt(
    key: str, currency: str, amount: int, fees: int, status: str, kind: str = "sale"
) -> dict:
    """One card transaction ten days ago."""
    flags = ("authorization", "capture", "sale", "refund")
    return {
        "transaction_id": key,
        "payment_gateway": "stripe",
        "transaction_timestamp": f"{ago(10)} 10:00:00",
        "transaction_type": kind,
        **{f"is_{name}": name == kind for name in flags},
        "status": status,
        "is_success": status == "succeeded",
        "is_declined": status == "declined",
        "transaction_amount": amount,
        "total_fees": fees,
        "currency_code": currency,
    }


def dispute(key: str, transaction: str, status: str, amount: int, **extra) -> dict:
    """A dispute raised five days ago."""
    return {
        "dispute_id": key,
        "payment_transaction_id": transaction,
        "payment_gateway": "stripe",
        "dispute_date_key": int(f"{ago(5):%Y%m%d}"),
        "dispute_status": status,
        "dispute_reason_code": "fraud",
        "dispute_amount": amount,
        **extra,
    }


def payment(order: str, currency: str, amount: int) -> dict:
    """One card payment ten days ago."""
    return {
        "order_id": order,
        "payment_timestamp": f"{ago(10)} 10:00:00",
        "payment_method_code": "card",
        "payment_status": "paid",
        "payment_amount": amount,
        "currency_code": currency,
        "is_refund": False,
    }


def cases() -> Rows:
    """Attempts in two currencies, one declined; a dispute won and one still open."""
    return {
        "stg_fact_payment": [payment("O1", "GBP", 100), payment("O2", "USD", 200)],
        "stg_fact_payment_transaction": [
            attempt("T1", "GBP", 100, 2, "succeeded"),
            attempt("T2", "GBP", 50, 0, "declined"),
            attempt("T3", "USD", 200, 6, "succeeded"),
            # authorised then captured: one payment of 40, not two; and a refund
            attempt("T4", "GBP", 40, 0, "succeeded", "authorization"),
            attempt("T5", "GBP", 40, 1, "succeeded", "capture"),
            attempt("T6", "GBP", 10, 0, "succeeded", "refund"),
        ],
        "stg_fact_payment_dispute": [
            # won, though it looked unlikely
            dispute("D1", "T1", "won", 100, resolution_date=ago(2), win_probability=10),
            dispute("D2", "T3", "open", 200, win_probability=90),
        ],
    }


def rows(run: Run, sql: str) -> list[tuple]:
    """A query's rows with numbers as floats and dates as text."""

    def plain(value: object) -> object:
        if isinstance(value, date):
            return value.isoformat()
        return value if value is None or isinstance(value, str) else float(value)

    return [tuple(plain(v) for v in row) for row in run.query(sql)]


def main() -> int:
    """Build from the cases, create the reports and check them."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None, reporting=False)
    load(run, cases())
    built = run.dbt("seed", 1) and run.dbt("run", 1)
    run.variables["reporting"] = True
    check("builds", built and run.dbt("compile", 1), True)
    check("reports are created", create_all(run)[1], {})
    check(
        "payments total by currency",
        rows(
            run,
            "select currency_code, payment_count, total_revenue"
            " from dt_revenue_daily order by 1",
        ),
        [("GBP", 1.0, 100.0), ("USD", 1.0, 200.0)],
    )
    check(
        "gateway transactions by currency and status",
        rows(
            run,
            "select currency_code, status, sum(transaction_count),"
            " sum(total_transaction_amount), sum(total_processing_fees)"
            " from dt_payment_gateway_daily group by 1, 2 order by 1, 2",
        ),
        [
            ("GBP", "declined", 1.0, 50.0, 0.0),
            ("GBP", "succeeded", 4.0, 190.0, 3.0),
            ("USD", "succeeded", 1.0, 200.0, 6.0),
        ],
    )
    check(
        "gateway metrics keep disputes raised on a quiet day",
        rows(
            run,
            "select report_date, currency_code, total_attempts,"
            " successful_transactions, payment_count, total_volume, refund_volume,"
            " total_fees, dispute_count"
            " from dt_payment_gateway_metrics order by 1, 2",
        ),
        [
            (ago(10).isoformat(), "GBP", 3.0, 2.0, 2.0, 140.0, 10.0, 3.0, 0.0),
            (ago(10).isoformat(), "USD", 1.0, 1.0, 1.0, 200.0, 0.0, 6.0, 0.0),
            (ago(5).isoformat(), "GBP", 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0),
            (ago(5).isoformat(), "USD", 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0),
        ],
    )
    check(
        "a dispute is won by its outcome, and takes days to resolve",
        rows(
            run,
            "select dispute_status, currency_code, dispute_count,"
            " total_dispute_amount, won_count, avg_days_to_resolve"
            " from dt_chargeback_summary order by 1",
        ),
        [("open", "USD", 1.0, 200.0, 0.0, 5.0), ("won", "GBP", 1.0, 100.0, 1.0, 3.0)],
    )
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
