"""Expected cash by week from open invoices and bills, against hand-written figures.

As of Wednesday 15 July: overdue items, three of the thirteen weeks, one far off, one
already paid, and two-line documents that must count once. Run with the
snowflake-codebase environment::

    python run_cash_forecast_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

import logging
import sys

from run_accounting_check import load
from run_reporting_check import create_all
from run_scenarios import CHECKS, FAILURES, Run, check

LOG = logging.getLogger("run_cash_forecast_check")
Rows = dict[str, list[dict[str, object]]]


def document(kind: str, key: str, due: str, amount: int, lines: int = 1) -> list[dict]:
    """An invoice or bill; the amount due repeats on each line."""
    party = "customer_id" if kind == "invoice" else "vendor_id"
    return [
        {
            f"{kind}_id": key,
            "line_number": line,
            "legal_entity_id": "UK",
            party: "P1",
            "due_date": due,
            "amount_due": amount,
            "currency_code": "GBP",
        }
        for line in range(1, lines + 1)
    ]


def cases() -> Rows:
    """Receivables of 520 and payables of 150 still open."""
    return {
        "stg_dim_legal_entity": [{"legal_entity_id": "UK"}],
        # the documents are in pounds, and the aging reports show dollars at the closing rate
        "stg_fact_exchange_rate": [
            {
                "rate_date": "2026-01-01",
                "from_currency_code": "GBP",
                "to_currency_code": "USD",
                "rate_type": "Closing",
                "exchange_rate": 1,
            }
        ],
        "stg_dim_customer": [{"customer_id": "P1"}],
        "stg_dim_vendor": [{"vendor_id": "P1", "vendor_name": "Supplier"}],
        "stg_fact_ar_invoice": [
            *document("invoice", "A1", "2026-07-16", 300, lines=2),
            *document("invoice", "A2", "2026-07-01", 100),
            *document("invoice", "A3", "2026-07-27", 50),
            *document("invoice", "A4", "2026-12-31", 70),
            *document("invoice", "A5", "2026-07-20", 0),
        ],
        "stg_fact_ap_bill": [
            *document("bill", "B1", "2026-07-22", 120, lines=2),
            *document("bill", "B2", "2026-07-14", 30),
        ],
    }


def main() -> int:
    """Build from the cases, create the reports as of 15 July and check them."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None, reporting=False)
    load(run, cases())
    built = run.dbt("seed", 1) and run.dbt("run", 1)
    run.variables["reporting"] = True
    run.variables["forecast_as_of_date"] = "2026-07-15"
    check("builds", built and run.dbt("compile", 1), True)
    check("reports are created", create_all(run)[1], {})
    weeks = run.query(
        "select bucket_number, expected_receipts, expected_payments, net_cash"
        " from vw_cash_forecast order by 1"
    )
    check(
        "cash by week, two-line documents once",
        [tuple(float(v) for v in row) for row in weeks],
        [
            (0.0, 100.0, 30.0, 70.0),
            (1.0, 300.0, 0.0, 300.0),
            (2.0, 0.0, 120.0, -120.0),
            (3.0, 50.0, 0.0, 50.0),
            (14.0, 70.0, 0.0, 70.0),
        ],
    )
    for name, total in [("dt_ar_aging_summary", 520), ("dt_ap_aging_summary", 150)]:
        found = run.query(f"select sum(total_outstanding) from {name}")
        check(f"{name} owes each document once", float(found[0][0]), float(total))
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
