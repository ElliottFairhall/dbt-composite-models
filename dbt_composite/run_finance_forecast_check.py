"""Actuals, budget and forecast for a year, against hand-written figures.

Six months finished as of 15 July: one loaded forecast, run rate elsewhere, and a
line that has a budget but nothing posted. Run with the snowflake-codebase
environment::

    python run_finance_forecast_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

import calendar
import logging
import sys

from run_accounting_check import load
from run_reporting_check import create_all
from run_scenarios import CHECKS, FAILURES, Run, check

LOG = logging.getLogger("run_finance_forecast_check")
# Actual expense posted by month; July is still open.
ACTUALS = {1: 100, 2: 100, 3: 100, 4: 120, 5: 150, 6: 180, 7: 40}
Rows = dict[str, list[dict[str, object]]]


def end(month: int) -> str:
    """The last day of a month of 2026."""
    return f"2026-{month:02d}-{calendar.monthrange(2026, month)[1]}"


def balance(account: str, month: int, scenario: str, amount: int) -> dict:
    """One month of one account."""
    return {
        "legal_entity_id": "UK",
        "gl_account_id": account,
        "cost_center_id": "C1",
        "fiscal_year": 2026,
        "fiscal_period": month,
        "scenario": scenario,
        "period_end_date": end(month),
        "period_net": amount,
        "functional_currency_code": "GBP",
    }


def us_entity() -> Rows:
    """An entity whose fiscal year starts in May, so July is its third period."""
    ends = ["2026-05-31", "2026-06-30", "2026-07-31"]
    keys = {"legal_entity_id": "US", "fiscal_year": 2027}
    return {
        "stg_dim_accounting_period": [
            {**keys, "fiscal_period": p, "period_end_date": d}
            for p, d in enumerate(ends, 1)
        ],
        "stg_fact_gl_period_balance": [
            {
                **keys,
                "gl_account_id": "6000",
                "cost_center_id": "C1",
                "fiscal_period": p,
                "scenario": scenario,
                "period_end_date": ends[p - 1],
                "period_net": amount,
                "functional_currency_code": "USD",
            }
            for p in (1, 2)
            for scenario, amount in (("Actual", 10), ("Forecast", 11))
        ],
    }


def cases() -> Rows:
    """Account 6000 spends and is budgeted; account 6100 is only budgeted."""
    months = range(1, 13)
    us = us_entity()
    return {
        "stg_dim_legal_entity": [
            {"legal_entity_id": "UK", "legal_entity_name": "UK Ltd"},
            {"legal_entity_id": "US", "legal_entity_name": "US Inc"},
        ],
        "stg_dim_cost_center": [{"cost_center_id": "C1", "cost_center_name": "Ops"}],
        "stg_dim_gl_account": [
            {"gl_account_id": a, "account_number": a, "account_type": "Expense"}
            for a in ("6000", "6100")
        ],
        "stg_dim_accounting_period": [
            {
                "legal_entity_id": "UK",
                "fiscal_year": 2026,
                "fiscal_period": m,
                "period_end_date": end(m),
            }
            for m in months
        ]
        + us["stg_dim_accounting_period"],
        "stg_fact_gl_period_balance": [
            *us["stg_fact_gl_period_balance"],
            *[balance("6000", m, "Actual", v) for m, v in ACTUALS.items()],
            *[balance("6000", m, "Budget", 130) for m in months],
            balance("6000", 8, "Forecast", 200),
            # forecasts of months since finished, to score
            *[
                balance("6000", m, "Forecast", v)
                for m, v in {1: 90, 4: 100, 5: 150, 6: 200}.items()
            ],
            *[balance("6100", m, "Budget", 10) for m in months],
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
    year = run.query(
        "select account_number, actual_periods, forecast_periods, actual_to_date,"
        " forecast_remaining, outturn_amount, budget_amount, variance_to_budget"
        " from vw_finance_outturn where legal_entity_name = 'UK Ltd' order by 1"
    )
    # run rate is April to June, 150; July 150, August 200, September to December 600
    check(
        "the year side by side",
        [(r[0], *(float(v) for v in r[1:])) for r in year],
        [
            ("6000", 6.0, 6.0, 750.0, 950.0, 1700.0, 1560.0, 140.0),
            ("6100", 6.0, 6.0, 0.0, 0.0, 0.0, 120.0, -120.0),
        ],
    )
    months = run.query(
        "select fiscal_period, outturn_amount, outturn_basis"
        " from vw_finance_forecast_period"
        " where account_number = '6000' and legal_entity_name = 'UK Ltd'"
        " and fiscal_period between 6 and 9 order by 1"
    )
    check(
        "each month says where its figure came from",
        [(r[0], float(r[1]), r[2]) for r in months],
        [
            (6, 180.0, "actual"),
            (7, 150.0, "run rate"),
            (8, 200.0, "loaded forecast"),
            (9, 150.0, "run rate"),
        ],
    )
    scored = run.query(
        "select window_code, forecasts, actual_amount, forecast_amount, bias,"
        " absolute_error from vw_finance_forecast_accuracy"
        " where window_code in ('TRAILING_3_MONTHS', 'CURRENT_FISCAL_YEAR')"
        " and legal_entity_name = 'UK Ltd' order by 1"
    )
    check(
        "past forecasts against what happened, by window",
        [(r[0], *(float(v) for v in r[1:])) for r in scored],
        [
            ("CURRENT_FISCAL_YEAR", 4.0, 550.0, 540.0, -10.0, 50.0),
            ("TRAILING_3_MONTHS", 3.0, 450.0, 450.0, 0.0, 40.0),
        ],
    )
    own = run.query(
        "select window_code, forecasts, actual_amount, bias"
        " from vw_finance_forecast_accuracy where legal_entity_name = 'US Inc'"
        " and window_code like 'CURRENT%' order by 1"
    )
    check(
        "an entity's quarter and year follow its own calendar",
        [(r[0], *(float(v) for v in r[1:])) for r in own],
        [("CURRENT_FISCAL_YEAR", 2.0, 20.0, 2.0), ("CURRENT_QUARTER", 2.0, 20.0, 2.0)],
    )
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
