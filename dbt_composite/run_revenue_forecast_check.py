"""Revenue to come from subscriptions and pipeline, against hand-written figures.

As of 15 July: a cancellation ahead, one at the end of its period, a cancelled
subscription, and open, overdue, won and far-off opportunities. Run with the
snowflake-codebase environment::

    python run_revenue_forecast_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

import logging
import sys

from run_accounting_check import load
from run_reporting_check import create_all
from run_scenarios import CHECKS, FAILURES, Run, check

LOG = logging.getLogger("run_revenue_forecast_check")
Rows = dict[str, list[dict[str, object]]]


def subscription(key: str, status: str, mrr: int, **extra: object) -> dict:
    """One subscription as it stands."""
    return {
        "subscription_id": key,
        "status": status,
        "mrr": mrr,
        "currency": "GBP",
        **extra,
    }


def deal(key: str, amount: int, chance: int, close: str, closed: bool = False) -> dict:
    """One sales opportunity."""
    return {
        "opportunity_id": key,
        "amount": amount,
        "probability_pct": chance,
        "close_date": close,
        "is_closed": closed,
        "currency_code": "GBP",
    }


def cases() -> Rows:
    """Recurring revenue of 170 this month; one deal ahead and one overdue."""
    return {
        "stg_dim_subscription": [
            subscription("S1", "active", 100),
            subscription("S2", "active", 50, cancel_at="2026-09-10 00:00:00"),
            subscription("S3", "canceled", 999),
            subscription(
                "S4",
                "active",
                20,
                cancel_at_period_end=True,
                current_period_end="2026-07-31 00:00:00",
            ),
        ],
        "stg_dim_opportunity": [
            deal("O1", 1000, 40, "2026-08-20"),
            deal("O2", 500, 50, "2026-06-01"),
            deal("O3", 700, 100, "2026-08-01", closed=True),
            deal("O4", 200, 25, "2028-06-01"),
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
    months = run.query(
        "select cast(month_start as varchar), contracted_recurring_revenue,"
        " weighted_pipeline, past_due_pipeline from vw_revenue_forecast order by 1"
    )
    found = [(r[0], *(float(v) for v in r[1:])) for r in months]
    check(
        "the next four months",
        found[:4],
        [
            ("2026-07-01", 170.0, 0.0, 250.0),
            ("2026-08-01", 150.0, 400.0, 0.0),
            ("2026-09-01", 150.0, 0.0, 0.0),
            ("2026-10-01", 100.0, 0.0, 0.0),
        ],
    )
    check(
        "eighteen months, nothing beyond",
        (len(found), found[-1][0]),
        (18, "2027-12-01"),
    )
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
