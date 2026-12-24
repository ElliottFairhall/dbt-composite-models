"""The ledger, aging and trial balance reports against hand-written cases.

Part of testing plan T4. Ageing is as of today, so the cases are placed by days
before and after today. Run with the snowflake-codebase environment::

    python run_ledger_figures_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from datetime import date, timedelta

from run_figures_check import TODAY, Rows, ago, build, result, rows
from run_finance_analytics_figures_check import FIRST, PREVIOUS, ledger
from run_product_analytics_figures_check import merged
from run_scenarios import Run, check


def ahead(days: int) -> str:
    """The date that many days after today."""
    return (TODAY + timedelta(days=days)).isoformat()


def invoice(
    key: str, who: str | None, total: int, due: int, when: str, **more: object
) -> dict:
    """One line of a sales invoice. The feed's own days-overdue figure is made stale on purpose."""
    return {
        "invoice_id": key,
        "invoice_date": ago(120),
        "line_number": 1,
        "legal_entity_id": "UK",
        "customer_id": who,
        "currency_code": "USD",
        "invoice_total": total,
        "amount_due": due,
        "due_date": when,
        "days_overdue": 0,
        "payment_status": "open" if due else "paid",
        **more,
    }


def bill(
    key: str, who: str | None, total: int, due: int, when: str, **more: object
) -> dict:
    """One line of a purchase bill."""
    return {
        "bill_id": key,
        "bill_date": ago(120),
        "line_number": 1,
        "legal_entity_id": "UK",
        "vendor_id": who,
        "currency_code": "USD",
        "bill_total": total,
        "amount_due": due,
        "due_date": when,
        "days_until_due": 0,
        "payment_status": "open" if due else "paid",
        **more,
    }


def aging() -> Rows:
    """Receivables and payables in pounds and dollars, one customer and vendor not known."""
    return {
        "stg_fact_exchange_rate": [
            {
                "rate_date": ago(0),
                "from_currency_code": "GBP",
                "to_currency_code": "USD",
                "rate_type": rate,
                "exchange_rate": value,
            }
            for rate, value in (("Closing", 1.5), ("Average", 9.0))
        ],
        "stg_dim_customer": [
            {
                "customer_id": "C1",
                "first_name": "Ann",
                "last_name": "Lee",
                "source_system": "crm",
            },
            {
                "customer_id": "C2",
                "first_name": "Bo",
                "last_name": "Kay",
                "source_system": "crm",
            },
        ],
        "stg_dim_vendor": [
            {"vendor_id": "V1", "vendor_name": "Acme", "source_system": "scm"},
            {"vendor_id": "V2", "vendor_name": "Bolt", "source_system": "scm"},
        ],
        "stg_fact_ar_invoice": [
            invoice("N1", "C1", 100, 40, ago(10), currency_code="GBP"),
            {
                **invoice("N1", "C1", 100, 40, ago(10), currency_code="GBP"),
                "line_number": 2,
            },
            invoice("N2", "C1", 50, 50, ago(45)),
            invoice("N3", "C2", 10, 10, ago(100)),
            invoice("N4", "C2", 20, 0, ago(5)),
            invoice("N5", None, 7, 7, ago(1)),
            invoice("N6", "C2", 5, 5, ahead(5)),
        ],
        "stg_fact_ap_bill": [
            bill("B1", "V1", 80, 80, ago(5), currency_code="GBP"),
            bill("B2", "V1", 30, 30, ago(70)),
            bill("B3", "V2", 15, 0, ago(2)),
            bill("B4", None, 9, 9, ago(40)),
        ],
    }


def books() -> Rows:
    """Receivable and payable postings of every age, with the profit and loss ledger beside them."""

    def line(entry: str, when: str, account: str, net: int) -> dict:
        return {
            "journal_entry_id": entry,
            "line_number": 1,
            "transaction_timestamp": f"{when} 10:00:00",
            "gl_account_id": account,
            "debit_amount": max(net, 0),
            "credit_amount": max(-net, 0),
            "net_amount": net,
            "base_currency_debit": max(net, 0),
            "base_currency_credit": max(-net, 0),
            "base_currency_net": net,
            "source_system": "erp",
        }

    return {
        "stg_dim_gl_account": [
            {
                "account_number": "1200",
                "account_type": "Asset",
                "account_sub_type": "Accounts Receivable",
                "source_system": "erp",
            },
            {
                "account_number": "2000",
                "account_type": "Liability",
                "account_sub_type": "Accounts Payable",
                "source_system": "erp",
            },
        ],
        "stg_fact_general_ledger": [
            line("A1", ago(10), "1200", 100),
            line("A2", ago(40), "1200", 50),
            line("A3", ago(70), "1200", 30),
            line("A4", ago(10), "1200", -20),
            line("A5", ago(100), "1200", 10),
            line("P1", ago(5), "2000", -60),
            line("P2", ago(95), "2000", -15),
        ],
    }


def check_aging(run: Run) -> None:
    """Customers and vendors with what they owe, by age counted from today."""
    check(
        "dt_ar_aging_summary: dollars at the closing rate, ageing from the due date",
        rows(
            run,
            "select first_name, payment_status, invoice_count, total_invoice_amount,"
            " total_outstanding, aging_0_30, aging_31_60, aging_61_90, aging_90_plus"
            " from dt_ar_aging_summary order by 1 nulls last, 2",
        ),
        [
            ("Ann", "open", 2, 200, 110, 60, 50, 0, 0),
            ("Bo", "open", 2, 15, 15, 5, 0, 0, 10),
            ("Bo", "paid", 1, 20, 0, 0, 0, 0, 0),
            (None, "open", 1, 7, 7, 7, 0, 0, 0),
        ],
    )
    check(
        "dt_ap_aging_summary: dollars at the closing rate, an unknown vendor still owed",
        rows(
            run,
            "select vendor_name, payment_status, bill_count, total_bill_amount,"
            " total_outstanding, aging_0_30, aging_31_60, aging_61_90, aging_90_plus"
            " from dt_ap_aging_summary order by 1 nulls last, 2",
        ),
        [
            ("Acme", "open", 2, 150, 150, 120, 0, 30, 0),
            ("Bolt", "paid", 1, 15, 0, 0, 0, 0, 0),
            (None, "open", 1, 9, 9, 0, 9, 0, 0),
        ],
    )
    check(
        "dt_ap_ar_aging: ledger postings by age, payables as negative",
        rows(
            run,
            'select category, "0_30_DAYS", "31_60_DAYS", "61_90_DAYS", "90_PLUS_DAYS",'
            " total_outstanding_balance from dt_ap_ar_aging order by 1",
        ),
        [
            ("Accounts Payable", -60, 0, 0, -15, -75),
            ("Accounts Receivable", 80, 50, 30, 10, 170),
        ],
    )


def check_books(run: Run) -> None:
    """The trial balance holds every posting; the monthly profit and loss leaves closing ones out."""
    check(
        "dt_gl_trial_balance: debits, credits and net of each account",
        rows(
            run,
            "select account_number, total_debits, total_credits, net_balance,"
            " transaction_count from dt_gl_trial_balance"
            " where account_number in ('4000', '5000', '3000') order by 1",
        ),
        [
            ("3000", 0, 1000, -1000, 1),
            ("4000", 1000, 1200, -200, 3),
            ("5000", 400, 0, 400, 1),
        ],
    )
    check(
        "dt_finance_pnl_monthly: a month's income and cost by account type, closing entries out",
        rows(
            run,
            "select month_number, account_type, net_amount, total_debits, total_credits,"
            " transaction_count from dt_finance_pnl_monthly"
            " where account_type in ('Revenue', 'Income', 'Cost of Sales', 'Expense')"
            " order by year, month_number, account_type",
        ),
        [
            (date.fromisoformat(PREVIOUS).month, "Revenue", -200, 0, 200, 1),
            (date.fromisoformat(FIRST).month, "Cost of Sales", 400, 400, 0, 1),
            (date.fromisoformat(FIRST).month, "Expense", 300, 300, 0, 1),
            (date.fromisoformat(FIRST).month, "Income", -50, 0, 50, 1),
            (date.fromisoformat(FIRST).month, "Revenue", -1000, 0, 1000, 1),
        ],
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([merged(aging(), books(), ledger())])
    check_aging(run)
    check_books(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
