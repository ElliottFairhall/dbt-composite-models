"""Bank, lead, quote and leave models against hand-written cases.

Each expected figure is worked out from the rows below. Run with the
snowflake-codebase environment::

    python run_bank_sales_leave_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from run_figures_check import Rows, ago, build, result, rows
from run_scenarios import Run, check

LATER = "2030-01-01 00:00:00"


def transaction(key: str, amount: int, status: str, **more: object) -> dict:
    """One bank statement line on the one account."""
    return {
        "bank_transaction_id": key,
        "bank_account_id": "B1",
        "transaction_date": ago(10),
        "transaction_amount": amount,
        "reconciliation_status": status,
        **more,
    }


def bank() -> Rows:
    """One account; a line resent with a new amount, one deleted, one unknown account."""
    return {
        "stg_dim_bank_account": [
            {"bank_account_id": "B1", "account_name": "Current", "currency_code": "GBP"}
        ],
        "stg_fact_bank_transaction": [
            transaction("T1", 100, "Matched"),
            transaction("T2", -40, "unmatched"),
            transaction("T3", 20, "unmatched"),
            transaction(
                "T3",
                25,
                "matched",
                load_timestamp=LATER,
                record_updated_timestamp=LATER,
            ),
            transaction("T4", 500, "unmatched", is_deleted=True),
            transaction("T5", 7, "unmatched", bank_account_id="NOPE"),
        ],
    }


def quote(key: str, line: int, amount: int, status: str) -> dict:
    """One line of a quote to the one customer account."""
    return {
        "quote_id": key,
        "line_number": line,
        "account_id": "A1",
        "quote_date": ago(20),
        "quote_status": status,
        "line_total_amount": amount,
    }


def sales() -> Rows:
    """Two leads, one converted; an accepted two-line quote and a rejected one."""
    return {
        "stg_dim_account": [{"account_id": "A1", "account_name": "Acme"}],
        "stg_dim_lead": [
            {
                "lead_id": "L1",
                "lead_source": "Web",
                "lead_status": "Converted",
                "converted_account_id": "A1",
            },
            {"lead_id": "L2", "lead_source": "Web", "lead_status": "Open"},
        ],
        "stg_fact_quote": [
            quote("Q1", 1, 60, "accepted"),
            quote("Q1", 2, 40, "accepted"),
            quote("Q2", 1, 50, "rejected"),
        ],
    }


def leave(key: str, category: str, days: int, **more: object) -> dict:
    """One leave request by the one employee."""
    return {
        "leave_request_id": key,
        "employee_id": "E1",
        "leave_category": category,
        "start_date": ago(30),
        "days_requested": days,
        "request_status": "approved",
        **more,
    }


def absence() -> Rows:
    """Two live requests and one deleted at source."""
    return {
        "stg_dim_employee": [{"employee_id": "E1", "first_name": "Sam"}],
        "stg_fact_leave_request": [
            leave("R1", "annual", 5),
            leave("R2", "sickness", 2),
            leave("R3", "annual", 9, is_deleted=True),
        ],
    }


def check_bank(run: Run) -> None:
    """The newest version of a line counts once; deleted lines count nowhere."""
    check(
        "bank: total and unreconciled, live lines only",
        rows(
            run,
            "select sum(transaction_amount),"
            " sum(case when not is_reconciled then transaction_amount else 0 end),"
            " count(*) from fact_bank_transaction where not is_deleted",
        ),
        [(92, -33, 4)],
    )
    check(
        "bank: lines join their account; an unknown account is kept and flagged",
        rows(
            run,
            "select bank_transaction_id, bank_account_key = '-1', has_unresolved_link"
            " from fact_bank_transaction"
            " where bank_transaction_id in ('T1', 'T5') order by 1",
        ),
        [("T1", False, False), ("T5", True, True)],
    )


def check_sales(run: Run) -> None:
    """Conversion is read off the lead; quote value is added from the lines."""
    check(
        "leads: one of two converted, to the account named",
        rows(
            run,
            "select count(*), sum(case when converted_account_key <> '-1' then 1"
            " else 0 end) from dim_lead where is_current and lead_key <> '-1'",
        ),
        [(2, 1)],
    )
    check(
        "quotes: value by status",
        rows(
            run,
            "select quote_status, sum(line_total_amount), count(distinct quote_id)"
            " from fact_quote group by 1 order by 1",
        ),
        [("accepted", 100, 1), ("rejected", 50, 1)],
    )


def check_leave(run: Run) -> None:
    """Days by category, leaving out what the source deleted."""
    check(
        "leave: days by category for a known employee",
        rows(
            run,
            "select leave_category, sum(days_requested) from fact_leave_request"
            " where not is_deleted and employee_key <> '-1' group by 1 order by 1",
        ),
        [("annual", 5), ("sickness", 2)],
    )


def main() -> int:
    """Build from the cases and check them."""
    run = build([bank(), sales(), absence()])
    check_bank(run)
    check_sales(run)
    check_leave(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
