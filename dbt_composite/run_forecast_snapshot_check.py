"""Forecasts saved in March, scored in July, against hand-written figures.

Run with the snowflake-codebase environment::

    python run_forecast_snapshot_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

import logging
import sys

from run_accounting_check import load
from run_finance_forecast_check import cases
from run_scenarios import CHECKS, FAILURES, Run, check

LOG = logging.getLogger("run_forecast_snapshot_check")
SNAPSHOT = "build --select snap_forecast --exclude-resource-type test"


def saved(run: Run) -> list[tuple]:
    """Rows saved for the expense account, by month."""
    return [
        (str(r[0])[:10], str(r[1])[:10], float(r[2]))
        for r in run.query(
            "select s.forecast_date, s.target_month, s.amount from snap_forecast as s"
            " join dim_gl_account as g on g.gl_account_key = s.gl_account_key"
            " where g.account_number = '6000' and s.currency_code = 'GBP'"
            " and s.target_month between date '2026-03-01' and date '2026-06-01'"
            " order by 1, 2"
        )
    ]


def scores(run: Run) -> list[tuple]:
    """The finance score for the pound account by months ahead."""
    rows = run.query(
        "select months_ahead, actual_amount, forecast_amount, bias, absolute_error"
        " from vw_forecast_snapshot_accuracy"
        " where forecast_kind = 'finance' and currency_code = 'GBP' order by 1"
    )
    return [tuple(float(v) for v in row) for row in rows]


def main() -> int:
    """Forecast as of March, then score as of July."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None, reporting=False)
    load(run, cases())
    built = run.dbt("seed", 1) and run.dbt("run", 1)
    run.variables["reporting"] = True
    run.variables["forecast_as_of_date"] = "2026-03-15"
    wanted = "run --select +vw_forecast_snapshot_accuracy"
    check("builds", built and run.dbt(wanted, 1), True)
    first = saved(run)
    check("running again the same day adds nothing", run.dbt(SNAPSHOT, 1), True)
    check("same rows", saved(run), first)
    check(
        "what March expected",
        [(month, amount) for _, month, amount in first],
        [
            ("2026-03-01", 100.0),
            ("2026-04-01", 100.0),
            ("2026-05-01", 150.0),
            ("2026-06-01", 200.0),
        ],
    )
    run.variables["forecast_as_of_date"] = "2026-07-15"
    later = "run --select snap_forecast+ --full-refresh"
    check("a full refresh in July keeps March's forecasts", run.dbt(later, 1), True)
    check(
        "March rows still there", [r for r in saved(run) if r[0] == "2026-03-15"], first
    )
    # actual 100, 120, 150, 180 for March to June; the budget-only account adds zeros
    check(
        "scored by how far ahead",
        scores(run),
        [
            (0.0, 100.0, 100.0, 0.0, 0.0),
            (1.0, 120.0, 100.0, -20.0, 20.0),
            (2.0, 150.0, 150.0, 0.0, 0.0),
            (3.0, 180.0, 200.0, 20.0, 20.0),
        ],
    )
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
