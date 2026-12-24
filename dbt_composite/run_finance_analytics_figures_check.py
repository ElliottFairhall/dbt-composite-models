"""The profit and loss, billing, subscription revenue and vendor analytics reports.

Part of testing plan T4, against hand-written cases. Run with the
snowflake-codebase environment::

    python run_finance_analytics_figures_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from datetime import date

from run_figures_check import Rows, build, day, result, rows
from run_hiring_support_figures_check import MONTH, month_date  # sets the case month
from run_scenarios import Run, check

FIRST = MONTH.isoformat()
PREVIOUS = month_date(1, 1)[:10]
THREE_BACK = month_date(3, 1)[:10]


def ledger() -> Rows:
    """A month of income and costs, a closing entry, and a smaller month before."""

    def line(entry: str, when: str, account: str, net: int, **flags: object) -> dict:
        return {
            "journal_entry_id": entry,
            "line_number": 1,
            "transaction_timestamp": when,
            "gl_account_id": account,
            "debit_amount": max(net, 0),
            "credit_amount": max(-net, 0),
            "net_amount": net,
            "base_currency_debit": max(net, 0),
            "base_currency_credit": max(-net, 0),
            "base_currency_net": net,
            "source_system": "erp",
            **flags,
        }

    this, before = month_date(0, 10), month_date(1, 10)
    account = {"source_system": "erp"}
    return {
        "stg_dim_gl_account": [
            {**account, "account_number": "4000", "account_type": "Revenue"},
            {**account, "account_number": "4900", "account_type": "Income"},
            {**account, "account_number": "5000", "account_type": "Cost of Sales"},
            {**account, "account_number": "6000", "account_type": "Expense"},
            {**account, "account_number": "1000", "account_type": "Asset"},
            {**account, "account_number": "3000", "account_type": "Equity"},
        ],
        "stg_fact_general_ledger": [
            line("J1", this, "4000", -1000),
            line("J2", this, "4900", -50),
            line("J3", this, "5000", 400),
            line("J4", this, "6000", 300),
            line("J5", this, "1000", 1500),
            line("J6", this, "4000", 1000, is_closing_entry=True),
            line("J7", this, "3000", -1000, is_closing_entry=True),
            line("J8", before, "4000", -200),
        ],
    }


def invoices() -> Rows:
    """Pound invoices of every kind and one in dollars, all starting on one day."""

    def invoice(key: str, status: str, due: int, paid: int, **more: object) -> dict:
        return {
            "invoice_id": key,
            "status": status,
            "currency": "GBP",
            "amount_due": due,
            "amount_paid": paid,
            "period_start": day(0),
            "due_date": day(5),
            "attempt_count": 1,
            "source_system": "billing",
            **more,
        }

    return {
        "stg_fact_invoice": [
            invoice("I1", "paid", 100, 100),
            invoice(
                "I2", "open", 200, 0, attempt_count=3, dunning_status="in_progress"
            ),
            invoice("I3", "void", 50, 0, attempt_count=0),
            invoice(
                "I4", "uncollectible", 80, 0, attempt_count=4, dunning_status="failed"
            ),
            invoice("I5", "paid", 40, 40, attempt_count=2, dunning_status="recovered"),
            invoice("I6", "paid", 10, 10, currency="USD"),
        ]
    }


def subscriptions() -> Rows:
    """Monthly payments from two customers, and ones that must not count."""

    def payment(
        key: str, who: str | None, when: str, amount: int, **more: object
    ) -> dict:
        return {
            "transaction_id": key,
            "payment_gateway": "card",
            "customer_id": who,
            "transaction_timestamp": when,
            "amount_reporting_currency": amount,
            "is_recurring": True,
            "is_success": True,
            "source_system": "pay",
            **more,
        }

    return {
        "stg_dim_customer": [
            {"customer_id": name, "source_system": "pay"} for name in ("C1", "C2", "C3")
        ],
        "stg_fact_payment_transaction": [
            payment("Y1", "C1", f"{day(0)} 09:00:00", 30),
            payment("Y2", "C2", f"{day(10)} 10:00:00", 60),
            # C1 pays again on day 5 (an upgrade): the latest payment is their monthly amount, not the sum
            payment("Y6", "C1", f"{day(5)} 09:00:00", 40),
            payment("Y3", None, f"{day(0)} 09:00:00", 15),
            payment("Y4", "C3", f"{day(0)} 09:00:00", 999, is_recurring=False),
            payment("Y5", "C3", f"{day(0)} 09:00:00", 999, is_success=False),
        ],
    }


def vendors() -> Rows:
    """One vendor over three non-consecutive months and one with a single month."""

    def month(vendor: str, start: str, orders: int, on_time: int, quality: int) -> dict:
        return {
            "vendor_id": vendor,
            "month_start_date": start,
            "total_orders": orders,
            "on_time_orders": on_time,
            "on_time_pct": on_time * 100 / orders,
            "quality_score": quality,
            "source_system": "scm",
        }

    return {
        "stg_dim_vendor": [
            {"vendor_id": "V1", "vendor_name": "Acme", "source_system": "scm"},
            {"vendor_id": "V2", "vendor_name": "Bolt", "source_system": "scm"},
        ],
        "stg_fact_vendor_performance_monthly": [
            month("V1", THREE_BACK, 10, 9, 80),
            month("V1", PREVIOUS, 10, 10, 95),
            month("V1", FIRST, 20, 15, 85),
            month("V2", FIRST, 4, 4, 50),
        ],
    }


def check_all(run: Run) -> None:
    """Every report, against the figures worked out in the cases above."""
    check(
        "dt_finance_pl_monthly: income as positive, costs apart, closing entries left out",
        rows(
            run,
            "select report_month, total_revenue, total_cogs, gross_profit, total_opex,"
            " other_income, net_income, gross_margin_pct from dt_finance_pl_monthly"
            " order by 1",
        ),
        [
            (PREVIOUS, 200, 0, 200, 0, 0, 200, 1),
            (FIRST, 1000, 400, 600, 300, 50, 350, 0.6),
        ],
    )
    check(
        "dt_billing_health_daily: what is due, collected and still owed, by currency",
        rows(
            run,
            "select currency, total_invoices, total_amount_due, total_amount_collected,"
            " total_outstanding, paid_invoices, overdue_invoices, voided_invoices,"
            " uncollectible_invoices, in_dunning, dunning_recovered, dunning_failed,"
            " avg_payment_attempts, max_payment_attempts, payment_success_rate,"
            " overdue_rate, dunning_recovery_rate from dt_billing_health_daily"
            f" where report_date = date '{day(0)}' order by 1",
        ),
        [
            ("GBP", 5, 420, 140, 200, 2, 1, 1, 1, 1, 1, 1, 2, 4, 0.5, 0.25, 0.33),
            ("USD", 1, 10, 10, 0, 1, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, None),
        ],
    )
    first = date.fromisoformat(day(0))
    expected = [
        (day(0), 1, 30, 360, 30),
        (day(4), 1, 30, 360, 30),
        (day(5), 1, 40, 480, 40),
        (day(9), 1, 40, 480, 40),
        (day(10), 2, 100, 1200, 50),
        (day(29), 2, 100, 1200, 50),
        (day(30), 2, 100, 1200, 50),
        (day(35), 1, 60, 720, 60),
        (day(39), 1, 60, 720, 60),
    ]
    check(
        "dt_saas_metrics_daily: a payment counts for 30 days, from the day it was made",
        [
            r
            for r in rows(
                run,
                "select report_date, active_subscribers, mrr, arr, arpu"
                " from dt_saas_metrics_daily"
                f" where report_date between date '{first}' and date '{day(45)}'"
                " order by 1",
            )
            if r[0] in {e[0] for e in expected}
        ],
        expected,
    )
    check(
        "dt_saas_metrics_daily: no subscribers the day after the last payment lapses",
        rows(
            run,
            "select count(*) from dt_saas_metrics_daily"
            f" where report_date = date '{day(40)}'",
        ),
        [(0,)],
    )
    check(
        "dt_vendor_scorecard_monthly: change on the calendar month before, tier and score",
        rows(
            run,
            "select vendor_name, month_start_date, prior_month_total_orders,"
            " on_time_pct_mom_change, quality_score_mom_change, orders_mom_change,"
            " vendor_tier, composite_score from dt_vendor_scorecard_monthly"
            " order by 1, 2",
        ),
        [
            ("Acme", THREE_BACK, None, None, None, None, "Approved", 86),
            ("Acme", PREVIOUS, None, None, None, None, "Preferred", 98),
            ("Acme", FIRST, 10, -25, -10, 10, "Conditional", 79),
            ("Bolt", FIRST, None, None, None, None, "Conditional", 80),
        ],
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([ledger(), invoices(), subscriptions(), vendors()])
    check_all(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
