"""Forecast windows at the dates where they are most likely to be wrong.

Month, quarter and fiscal year ends, a leap day and a week that crosses a year. Run
with the snowflake-codebase environment::

    python run_forecast_windows_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

import logging
import sys

import duckdb
from run_scenarios import CHECKS, FAILURES, Run, check

LOG = logging.getLogger("run_forecast_windows_check")
VIEWS = ("vw_forecast_window", "vw_forecast_period")
# (as-of date, first month of the fiscal year, window): (start, end, actual days).
WINDOWS = {
    ("2026-12-13", 1): {
        "NEXT_30_DAYS": ("2026-12-13", "2027-01-11", 0),
        "NEXT_90_DAYS": ("2026-12-13", "2027-03-12", 0),
        "ROLLING_13_WEEKS": ("2026-12-07", "2027-03-07", 6),
        "CURRENT_MONTH": ("2026-12-01", "2026-12-31", 12),
        "CURRENT_QUARTER": ("2026-10-01", "2026-12-31", 73),
        "NEXT_QUARTER": ("2027-01-01", "2027-03-31", 0),
        "CURRENT_FISCAL_YEAR": ("2026-01-01", "2026-12-31", 346),
        "ROLLING_12_MONTHS": ("2026-12-01", "2027-11-30", 12),
        "ROLLING_18_MONTHS": ("2026-12-01", "2028-05-31", 12),
        "TRAILING_3_MONTHS": ("2026-09-01", "2026-11-30", 91),
    },
    # the last day of an April to March year, then the first day of the next
    ("2026-03-31", 4): {
        "CURRENT_QUARTER": ("2026-01-01", "2026-03-31", 89),
        "CURRENT_FISCAL_YEAR": ("2025-04-01", "2026-03-31", 364),
        "NEXT_FISCAL_YEAR": ("2026-04-01", "2027-03-31", 0),
    },
    ("2026-04-01", 4): {
        "CURRENT_QUARTER": ("2026-04-01", "2026-06-30", 0),
        "CURRENT_FISCAL_YEAR": ("2026-04-01", "2027-03-31", 0),
        "TRAILING_12_MONTHS": ("2025-04-01", "2026-03-31", 365),
    },
    # a leap day, and a Friday whose ISO week began the year before
    ("2028-02-29", 1): {"CURRENT_MONTH": ("2028-02-01", "2028-02-29", 28)},
    ("2027-01-01", 1): {"ROLLING_13_WEEKS": ("2026-12-28", "2027-03-28", 4)},
}


def build(run: Run, as_of: str, first_month: int) -> duckdb.DuckDBPyConnection:
    """The two views as of a date, in a database of their own."""
    run.variables["forecast_as_of_date"] = as_of
    run.variables["fiscal_year_start_month"] = first_month
    run.variables["reporting"] = True
    check(f"{as_of}: compiles", run.dbt(f"compile --select {' '.join(VIEWS)}", 1), True)
    db = duckdb.connect()
    for view in VIEWS:
        compiled = next((run.work / "target" / "compiled").rglob(f"{view}.sql"))
        db.execute(f"create view {view} as {compiled.read_text('utf-8')}")
    return db


def check_windows(db: duckdb.DuckDBPyConnection, label: str, expected: dict) -> None:
    """Start, end and actual days of each window."""
    sql = (
        "select window_code, start_date, end_date, actual_days from vw_forecast_window"
    )
    found = {r[0]: (str(r[1]), str(r[2]), r[3]) for r in db.execute(sql).fetchall()}
    wrong = {k: found.get(k) for k, v in expected.items() if found.get(k) != v}
    check(f"{label}: windows", wrong, {})


def check_periods(db: duckdb.DuckDBPyConnection) -> None:
    """Periods meet end to start, and a year reads as actual plus forecast months."""
    gaps = db.execute(
        "select count(*) from (select series_code, start_date, lag(end_date) over"
        " (partition by series_code order by period_number) as before"
        " from vw_forecast_period) where before is not null"
        " and start_date <> before + 1"
    ).fetchone()
    check("periods follow on with no gap or overlap", gaps, (0,))
    counts = db.execute(
        "select series_code, count(*) from vw_forecast_period group by 1 order by 1"
    ).fetchall()
    check(
        "13 weeks, 18 months and a fiscal year",
        counts,
        [("CASH_13_WEEKS", 13), ("FISCAL_YEAR", 12), ("ROLLING_MONTHS", 18)],
    )
    split = db.execute(
        "select period_status, count(*) from vw_forecast_period"
        " where series_code = 'FISCAL_YEAR' group by 1 order by 1"
    ).fetchall()
    check("December reads 11+1", split, [("actual", 11), ("part actual", 1)])


def check_calendar(run: Run) -> None:
    """The date dimension names fiscal years and months for an April start."""
    run.variables["fiscal_year_start_month"] = 4
    check("calendar builds", run.dbt("run --select dim_date", 1), True)
    found = run.query(
        "select cast(full_date as varchar), fiscal_year, fiscal_month from dim_date"
        " where full_date in ('2026-03-31', '2026-04-01') order by 1"
    )
    check(
        "an April fiscal year",
        [(str(r[0])[:10], int(r[1]), int(r[2])) for r in found],
        [("2026-03-31", 2026, 12), ("2026-04-01", 2027, 1)],
    )


def main() -> int:
    """Build the views at each date and check them."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None, reporting=True)
    for (as_of, first_month), expected in WINDOWS.items():
        db = build(run, as_of, first_month)
        check_windows(db, f"{as_of}, year from month {first_month}", expected)
        if as_of == "2026-12-13":
            check_periods(db)
        db.close()
    check_calendar(run)
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
