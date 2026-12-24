"""Check the accounting reports against a small set of books whose answers are worked out by hand.

Two legal entities (a UK company keeping its books in GBP and a US company in USD) post one
month of journals, period balances, invoices, receipts, bills, payments, an asset and an
intercompany balance. The models are built on DuckDB, the reports are translated as in
``run_reporting_check.py``, and each figure is compared with the expected one::

    pip install sqlglot
    python run_accounting_check.py
"""

from __future__ import annotations

import logging
import sys
from decimal import Decimal
from typing import Any

import duckdb
from run_all_domains import column_type, feeds
from run_reporting_check import create_all
from run_scenarios import CHECKS, FAILURES, Run, check

LOG = logging.getLogger("composite_scenarios")
DOMAINS = ["finance", "reference_data"]
STAMP = "2026-03-15 08:00:00"

# account: (name, type, sub-type, statement section, bank, cash flow category)
ACCOUNTS = {
    "1000": ("Current account", "Asset", "Bank", "Current Assets", True, "Cash"),
    "1010": ("Savings account", "Asset", "Bank", "Current Assets", True, "Cash"),
    "1100": (
        "Trade debtors",
        "Asset",
        "Accounts Receivable",
        "Current Assets",
        False,
        "Operating",
    ),
    "1200": ("Stock", "Asset", "Inventory", "Current Assets", False, "Operating"),
    "1500": (
        "Due from group",
        "Asset",
        "Intercompany Balances",
        "Current Assets",
        False,
        "Operating",
    ),
    "1700": (
        "Computer equipment",
        "Asset",
        "Fixed Assets",
        "Non-current Assets",
        False,
        "Investing",
    ),
    "2000": (
        "Trade creditors",
        "Liability",
        "Accounts Payable",
        "Current Liabilities",
        False,
        "Operating",
    ),
    "2500": (
        "Due to group",
        "Liability",
        "Intercompany Balances",
        "Current Liabilities",
        False,
        "Operating",
    ),
    "3000": (
        "Retained earnings",
        "Equity",
        "Retained Earnings",
        "Equity",
        False,
        "Financing",
    ),
    "4000": ("Sales", "Revenue", "Sales", "Revenue", False, "Operating"),
    "5000": (
        "Cost of sales",
        "Cost of Sales",
        "Cost of Goods Sold",
        "Cost of Sales",
        False,
        "Operating",
    ),
    "6000": (
        "Rent",
        "Expense",
        "Operating Expense",
        "Operating Expenses",
        False,
        "Operating",
    ),
}

# journal: (date, posted, manual, created by, approved by, [(account, debit, credit)])
JOURNALS = {
    "J1": (
        "2026-01-05 10:00:00",
        None,
        False,
        "E1",
        "E2",
        [("1100", 1050, 0), ("4000", 0, 1050)],
    ),
    "J2": (
        "2026-01-12 10:00:00",
        None,
        False,
        "E1",
        "E2",
        [("1000", 600, 0), ("1100", 0, 600)],
    ),
    "J3": (
        "2026-01-14 10:00:00",
        None,
        False,
        "E1",
        "E2",
        [("1700", 300, 0), ("1000", 0, 300)],
    ),
    "J4": (
        "2026-01-15 10:00:00",
        None,
        False,
        "E1",
        "E2",
        [("1010", 100, 0), ("1000", 0, 100)],
    ),
    # Saturday, manual, self-approved, unbalanced, round, posted at 23:30 after the period closed
    "J5": (
        "2026-01-03 09:00:00",
        "2026-03-10 23:30:00",
        True,
        "E1",
        "E1",
        [("6000", 5000, 0), ("2000", 0, 4000)],
    ),
}

# UK balances for January 2026: account -> (scenario, period net, closing balance, partner)
UK_BALANCES = [
    ("1000", "Actual", 300, 500, None),
    ("1100", "Actual", 450, 1000, None),
    ("1200", "Actual", 0, 600, None),
    ("1500", "Actual", 0, 800, "US"),
    ("1700", "Actual", 300, 300, None),
    ("2000", "Actual", -450, -450, None),
    ("3000", "Actual", 0, -2750, None),
    ("4000", "Actual", -3100, -3100, None),
    ("5000", "Actual", 1500, 1500, None),
    ("6000", "Actual", 200, 200, None),
    ("4000", "Budget", -3000, -3000, None),
    ("6000", "Budget", 250, 250, None),
]


def rows() -> dict[str, list[dict[str, Any]]]:
    """The feed rows, by table name."""
    accounts = [
        {
            "account_number": number,
            "account_name": name,
            "account_type": kind,
            "account_sub_type": sub,
            "financial_statement": "Balance Sheet"
            if kind in {"Asset", "Liability", "Equity"}
            else "Income Statement",
            "financial_statement_section": section,
            "is_bank_account": bank,
            "cash_flow_category": flow,
        }
        for number, (name, kind, sub, section, bank, flow) in ACCOUNTS.items()
    ]
    ledger = []
    for journal, (when, posted, manual, created, approved, lines) in JOURNALS.items():
        for number, (account, debit, credit) in enumerate(lines, start=1):
            ledger.append(
                {
                    "journal_entry_id": journal,
                    "journal_entry_number": journal,
                    "line_number": number,
                    "transaction_timestamp": when,
                    "posted_timestamp": posted or when,
                    "fiscal_year": 2026,
                    "fiscal_month": 1,
                    "legal_entity_id": "UK",
                    "gl_account_id": account,
                    "debit_amount": debit,
                    "credit_amount": credit,
                    "net_amount": debit - credit,
                    "base_currency_debit": debit,
                    "base_currency_credit": credit,
                    "base_currency_net": debit - credit,
                    "currency_code": "GBP",
                    "currency_id": "GBP",
                    "is_manual_entry": manual,
                    "created_by_id": created,
                    "approved_by_id": approved,
                }
            )
    balances = [
        {
            "legal_entity_id": "UK",
            "gl_account_id": account,
            "fiscal_year": 2026,
            "fiscal_period": 1,
            "scenario": scenario,
            "intercompany_legal_entity_id": partner,
            "period_end_date": "2026-01-31",
            "functional_currency_code": "GBP",
            "opening_balance": closing - net,
            "period_net": net,
            "period_debit": max(net, 0),
            "period_credit": max(-net, 0),
            "closing_balance": closing,
        }
        for account, scenario, net, closing, partner in UK_BALANCES
    ]
    balances.append(
        {
            "legal_entity_id": "US",
            "gl_account_id": "2500",
            "fiscal_year": 2026,
            "fiscal_period": 1,
            "scenario": "Actual",
            "intercompany_legal_entity_id": "UK",
            "period_end_date": "2026-01-31",
            "functional_currency_code": "USD",
            "opening_balance": -1000,
            "period_net": 0,
            "period_debit": 0,
            "period_credit": 0,
            "closing_balance": -1000,
        }
    )
    return {
        "stg_dim_currency": [{"currency_code": c} for c in ("GBP", "USD")],
        "stg_fact_exchange_rate": [
            {
                "rate_date": "2026-01-31",
                "from_currency_code": "GBP",
                "to_currency_code": "USD",
                "rate_type": "Closing",
                "exchange_rate": 1.25,
            },
            {
                "rate_date": "2026-01-31",
                "from_currency_code": "GBP",
                "to_currency_code": "USD",
                "rate_type": "Average",
                "exchange_rate": 1.24,
            },
        ],
        "stg_dim_employee": [{"employee_id": e} for e in ("E1", "E2")],
        "stg_dim_legal_entity": [
            {
                "legal_entity_id": "UK",
                "legal_entity_name": "UK Ltd",
                "functional_currency_code": "GBP",
                "parent_legal_entity_id": "US",
            },
            {
                "legal_entity_id": "US",
                "legal_entity_name": "US Inc",
                "functional_currency_code": "USD",
            },
        ],
        "stg_dim_gl_account": accounts,
        "stg_dim_accounting_period": [
            {
                "legal_entity_id": "UK",
                "fiscal_year": 2026,
                "fiscal_period": 1,
                "period_name": "Jan-2026",
                "period_start_date": "2026-01-01",
                "period_end_date": "2026-01-31",
                "period_status": "Closed",
                "closed_timestamp": "2026-02-04 10:00:00",
                "reopen_count": 0,
            },
        ],
        "stg_fact_general_ledger": ledger,
        "stg_fact_gl_period_balance": balances,
        "stg_fact_ar_invoice": [
            {
                "invoice_id": "INV1",
                "line_number": 1,
                "legal_entity_id": "UK",
                "invoice_date": "2026-01-05",
                "due_date": "2026-01-20",
                "line_total": 1050,
                "is_credit_memo": False,
            },
            {
                "invoice_id": "INV2",
                "line_number": 1,
                "legal_entity_id": "UK",
                "invoice_date": "2026-01-05",
                "due_date": "2026-02-04",
                "line_total": 400,
                "is_credit_memo": False,
            },
        ],
        "stg_fact_ar_receipt": [
            {
                "receipt_id": "R1",
                "application_line_number": 1,
                "legal_entity_id": "UK",
                "invoice_id": "INV1",
                "receipt_date": "2026-01-25",
                "invoice_date": "2026-01-05",
                "invoice_due_date": "2026-01-20",
                "receipt_amount": 600,
                "applied_amount": 600,
                "unapplied_amount": 0,
                "is_reversed": False,
            },
            {
                "receipt_id": "R2",
                "application_line_number": 1,
                "legal_entity_id": "UK",
                "invoice_id": "INV2",
                "receipt_date": "2026-01-15",
                "invoice_date": "2026-01-05",
                "invoice_due_date": "2026-02-04",
                "receipt_amount": 400,
                "applied_amount": 400,
                "unapplied_amount": 0,
                "is_reversed": False,
            },
        ],
        "stg_fact_ap_bill": [
            {
                "bill_id": "B1",
                "line_number": 1,
                "legal_entity_id": "UK",
                "bill_date": "2026-01-02",
                "due_date": "2026-01-31",
                "line_total": 450,
                "is_credit_note": False,
                "is_from_po": True,
            },
        ],
        "stg_fact_ap_payment": [
            {
                "payment_id": "P1",
                "application_line_number": 1,
                "legal_entity_id": "UK",
                "bill_id": "B1",
                "payment_date": "2026-01-20",
                "bill_date": "2026-01-02",
                "bill_due_date": "2026-01-31",
                "payment_amount": 450,
                "discount_available_amount": 9,
                "discount_taken_amount": 0,
                "is_void": False,
            },
        ],
        "stg_dim_fixed_asset": [
            {
                "asset_id": "FA1",
                "asset_class": "IT Equipment",
                "legal_entity_id": "UK",
                "salvage_value": 0,
            }
        ],
        "stg_fact_asset_depreciation": [
            {
                "asset_id": "FA1",
                "depreciation_book": "Corporate",
                "fiscal_year": 2026,
                "fiscal_period": 1,
                "legal_entity_id": "UK",
                "period_end_date": "2026-01-31",
                "currency_code": "GBP",
                "cost_basis": 300,
                "depreciation_amount": 10,
                "accumulated_depreciation": 10,
                "net_book_value": 290,
                "is_disposed_in_period": False,
            },
        ],
    }


def literal(value: object) -> str:
    """A SQL literal."""
    if value is None:
        return "null"
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, (int, float, Decimal)):
        return str(value)
    return "'" + str(value).replace("'", "''") + "'"


def load(run: Run, data: dict[str, list[dict[str, Any]]] | None = None) -> None:
    """Create every staging table empty, then insert the rows (the books by default).

    Args:
        run: the warehouse to load.
        data: rows by staging table name; columns left out are null.
    """
    data = rows() if data is None else data
    with duckdb.connect(str(run.work / "integrated_db.duckdb")) as db:
        for schema, table, columns in feeds():
            db.execute(f"create schema if not exists {schema}")
            definitions = ", ".join(
                f'"{c["name"]}" {column_type(c["name"], c["data_type"])}'
                for c in columns
            )
            db.execute(f"create table {schema}.{table} ({definitions})")
            names = {c["name"] for c in columns}
            for row in data.get(table, []):
                values = {
                    "load_timestamp": STAMP,
                    "record_updated_timestamp": STAMP,
                    **row,
                }
                values = {k: v for k, v in values.items() if k in names}
                db.execute(
                    f"insert into {schema}.{table} ({', '.join(values)}) "  # noqa: S608
                    f"values ({', '.join(literal(v) for v in values.values())})"
                )


def one(run: Run, sql: str) -> tuple[object, ...]:
    """The single row a query returns."""
    found = run.query(sql)
    return found[0] if len(found) == 1 else (f"{len(found)} rows",)


def rounded(values: tuple[object, ...], places: int = 2) -> tuple[object, ...]:
    """Numbers rounded, for comparing computed ratios."""
    return tuple(
        round(float(v), places)
        if isinstance(v, (int, float, Decimal)) and not isinstance(v, bool)
        else v
        for v in values
    )


def check_reports(run: Run) -> None:
    """Compare each report with the figures worked out by hand."""
    check(
        "fx: GBP to USD closing rate on period end",
        rounded(
            one(
                run,
                "select exchange_rate from fact_fx_rate_daily where rate_date = '2026-01-31' and from_currency_code = 'GBP' and to_currency_code = 'USD' and rate_type = 'Closing'",
            )
        ),
        (1.25,),
    )
    check(
        "fx: inverse USD to GBP carried forward a day",
        rounded(
            one(
                run,
                "select exchange_rate, days_carried_forward, is_inverted from fact_fx_rate_daily where rate_date = '2026-02-01' and from_currency_code = 'USD' and to_currency_code = 'GBP' and rate_type = 'Closing'",
            )
        ),
        (0.8, 1, True),
    )
    check(
        "balance sheet: payables presented positive, converted at closing",
        rounded(
            one(
                run,
                "select presented_balance, closing_balance_reporting, closing_rate from dt_balance_sheet_monthly where account_sub_type = 'Accounts Payable'",
            )
        ),
        (450.0, -562.5, 1.25),
    )
    check(
        "balance sheet: income statement accounts left out",
        one(
            run,
            "select count(*) from dt_balance_sheet_monthly where account_type in ('Revenue', 'Expense', 'Cost of Sales')",
        ),
        (0,),
    )
    check(
        "budget: revenue above budget is favourable",
        rounded(
            one(
                run,
                "select actual_amount, budget_amount, budget_variance, is_favourable from dt_gl_budget_variance_monthly where account_number = '4000'",
            )
        ),
        (-3100.0, -3000.0, -100.0, True),
    )
    check(
        "budget: rent below budget is favourable",
        rounded(
            one(
                run,
                "select budget_variance_pct, is_favourable from dt_gl_budget_variance_monthly where account_number = '6000'",
            )
        ),
        (-0.2, True),
    )
    check(
        "working capital: receivables, payables, inventory, days",
        rounded(
            one(
                run,
                "select trade_receivables, trade_payables, inventory, days_in_period, days_sales_outstanding, days_payable_outstanding, days_inventory_outstanding, cash_conversion_cycle_days from dt_working_capital_monthly where legal_entity_name = 'UK Ltd'",
            ),
            1,
        ),
        (1000.0, 450.0, 600.0, 31, 10.0, 9.3, 12.4, 13.1),
    )
    check(
        "working capital: current and quick ratio",
        rounded(
            one(
                run,
                "select current_assets, current_liabilities, current_ratio, quick_ratio from dt_working_capital_monthly where legal_entity_name = 'UK Ltd'",
            ),
            3,
        ),
        (2900.0, 450.0, 6.444, 5.111),
    )
    flows = {
        str(r[0]): rounded(r[1:])
        for r in run.query(
            "select cash_flow_category, cash_inflow, cash_outflow, net_cash_flow from dt_cash_flow_monthly"
        )
    }
    check(
        "cash flow: customer receipt is operating inflow",
        flows.get("Operating"),
        (600.0, 0.0, 600.0),
    )
    check(
        "cash flow: equipment purchase is investing outflow",
        flows.get("Investing"),
        (0.0, 300.0, -300.0),
    )
    check(
        "cash flow: transfer between bank accounts nets to zero",
        flows.get("Transfer between cash accounts"),
        (100.0, 100.0, 0.0),
    )
    check(
        "cash flow: no other categories",
        sorted(flows),
        ["Investing", "Operating", "Transfer between cash accounts"],
    )
    check(
        "journal testing: the risky journal raises every indicator",
        one(
            run,
            "select is_unbalanced, is_self_approved, is_manual, is_weekend_entry, is_out_of_hours, is_posted_after_close, is_backdated, is_round_amount, risk_score from dt_journal_entry_testing where journal_entry_id = 'J5'",
        ),
        (True, True, True, True, True, True, True, True, 8),
    )
    check(
        "journal testing: an ordinary journal scores zero",
        one(
            run,
            "select risk_score from dt_journal_entry_testing where journal_entry_id = 'J1'",
        ),
        (0,),
    )
    check(
        "period close: four days, on time, one late journal",
        one(
            run,
            "select days_to_close, is_closed_late, journal_count, manual_journal_count, journals_posted_after_close from dt_period_close_status",
        ),
        (4, False, 5, 1, 1),
    )
    check(
        "intercompany: 800 GBP against 1,000 USD matches on both sides",
        sorted(
            rounded(r)
            for r in run.query(
                "select legal_entity_id, partner_legal_entity_id, difference_reporting, is_matched from dt_intercompany_reconciliation"
            )
        ),
        [("UK", "US", 0.0, True), ("US", "UK", 0.0, True)],
    )
    check(
        "fixed assets: roll-forward",
        rounded(
            one(
                run,
                "select asset_count, cost_basis, depreciation_charge, net_book_value, fully_depreciated_count from dt_fixed_asset_rollforward",
            )
        ),
        (1, 300.0, 10.0, 290.0, 0),
    )
    check(
        "collections: invoiced, collected, days to pay, paid late",
        rounded(
            one(
                run,
                "select invoiced_amount, collected_amount, average_days_to_pay, paid_late_share from dt_ar_collections_monthly",
            )
        ),
        (1450.0, 1000.0, 16.0, 0.6),
    )
    check(
        "payments: days to pay, on time, early, discount missed",
        rounded(
            one(
                run,
                "select paid_amount, average_days_to_pay, paid_on_time_share, paid_early_share, discount_missed_amount, po_backed_bill_share from dt_ap_payments_monthly",
            )
        ),
        (450.0, 18.0, 1.0, 1.0, 9.0, 1.0),
    )


def main() -> int:
    """Build the books, create the reports and check them."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=DOMAINS, reporting=False)
    load(run)
    check(
        "the finance and reference data models build",
        run.dbt("seed", 1) and run.dbt("run", 1),
        True,
    )
    run.variables["reporting"] = True
    check("the reports compile", run.dbt("compile", 1), True)
    count, failures = create_all(run)
    for name, reason in sorted(failures.items()):
        LOG.info("FAIL  %s: %s", name, reason)
    check("every report of the two domains is created", failures, {})
    check_reports(run)
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
