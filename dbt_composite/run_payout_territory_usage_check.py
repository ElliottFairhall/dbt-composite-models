"""Payout, territory and usage reports against hand-written cases.

Run with the snowflake-codebase environment::

    python run_payout_territory_usage_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from run_figures_check import Rows, ago, build, result, rows
from run_scenarios import Run, check


def card(key: str, net: int) -> dict:
    """One card transaction settled in batch S1."""
    return {
        "transaction_id": key,
        "settlement_batch_id": "S1",
        "transaction_timestamp": f"{ago(5)} 10:00:00",
        "net_amount": net,
    }


def money() -> Rows:
    """Two card sales of 97 and 48 net; a payout of 145; 140 arrived at the bank."""
    return {
        "stg_fact_payment_transaction": [card("C1", 97), card("C2", 48)],
        "stg_fact_payout": [
            {
                "payout_id": "P1",
                "settlement_batch_id": "S1",
                "bank_transaction_id": "B1",
                "payout_date": ago(3),
                "net_amount": 145,
            }
        ],
        "stg_fact_bank_transaction": [
            {
                "bank_transaction_id": "B1",
                "transaction_date": ago(2),
                "transaction_amount": 140,
            }
        ],
    }


def sales() -> Rows:
    """One account in the North territory with an open and a won opportunity."""
    return {
        "stg_dim_territory": [{"territory_id": "N", "territory_name": "North"}],
        "stg_dim_account": [{"account_id": "A1", "territory_id": "N"}],
        "stg_dim_opportunity": [
            {
                "opportunity_id": "O1",
                "account_id": "A1",
                "amount": 500,
                "is_closed": False,
                "is_won": False,
            },
            {
                "opportunity_id": "O2",
                "account_id": "A1",
                "amount": 300,
                "is_closed": True,
                "is_won": True,
            },
        ],
    }


def usage() -> Rows:
    """Two records of one metric on one subscription."""
    row = {
        "subscription_id": "SUB1",
        "usage_date": ago(4),
        "metric_name": "api_calls",
        "currency": "USD",
    }
    return {
        "stg_fact_usage_record": [
            {**row, "usage_record_id": "U1", "usage_quantity": 100, "usage_amount": 2},
            {**row, "usage_record_id": "U2", "usage_quantity": 150, "usage_amount": 3},
        ]
    }


def check_reports(run: Run) -> None:
    """Each difference and total worked out from the rows above."""
    check(
        "payouts: agrees with the card lines, five short at the bank",
        rows(
            run,
            "select transaction_count, difference_to_transactions, difference_to_bank"
            " from dt_payout_reconciliation",
        ),
        [(2, 0, 5)],
    )
    check(
        "territory: open and won amounts",
        rows(
            run,
            "select territory_name, open_amount, won_amount"
            " from dt_pipeline_by_territory",
        ),
        [("North", 500, 300)],
    )
    check(
        "usage: quantity and value for the month",
        rows(
            run,
            "select sum(usage_quantity), sum(usage_amount) from dt_usage_monthly",
        ),
        [(250, 5)],
    )


def main() -> int:
    """Build from the cases and check them."""
    run = build([money(), sales(), usage()])
    check_reports(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
