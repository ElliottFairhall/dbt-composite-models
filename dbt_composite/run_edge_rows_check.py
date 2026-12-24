"""Awkward feed rows: two rows for one key, and two rows for one key at the same time.

Part of testing plan T8. A dimension feed can send a record twice. The later load wins;
when two rows tie on every time, the same row must win however the rows arrive. Run with
the snowflake-codebase environment::

    python run_edge_rows_check.py
"""

from __future__ import annotations

import logging
import sys

from run_accounting_check import load
from run_scenarios import CHECKS, FAILURES, LOG, Run, check

EARLY = "2026-03-01 08:00:00"
LATE = "2026-03-02 08:00:00"


def unit(name: str, loaded: str, updated: str) -> dict:
    """One business unit row from the feed."""
    return {
        "business_unit_id": "B1",
        "business_unit_name": name,
        "load_timestamp": loaded,
        "record_updated_timestamp": updated,
        "is_active": True,
    }


def names(feed: list[dict]) -> list[tuple[object, ...]]:
    """Build the business unit dimension from these feed rows; return what it holds for B1."""
    run = Run(demo_feeds=False, domains=["reference_data"], reporting=False)
    load(run, {"stg_dim_business_unit": feed})
    check("the dimension builds", run.dbt("run --select dim_business_unit", 1), True)
    return run.query(
        "select business_unit_name from dim_business_unit where business_unit_id = 'B1'"
    )


def main() -> int:
    """Check the three arrivals."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    check(
        "T8.1 two rows for one key: the later load is kept, however they arrive",
        [
            names([unit("old", EARLY, EARLY), unit("new", LATE, LATE)]),
            names([unit("new", LATE, LATE), unit("old", EARLY, EARLY)]),
        ],
        [[("new",)], [("new",)]],
    )
    check(
        "T8.1 same load, later update: the later update is kept",
        names([unit("first", EARLY, EARLY), unit("second", EARLY, LATE)]),
        [("second",)],
    )
    forward = names([unit("alpha", EARLY, EARLY), unit("beta", EARLY, EARLY)])
    backward = names([unit("beta", EARLY, EARLY), unit("alpha", EARLY, EARLY)])
    check("T8.2 the same key at the same time: one row", len(forward), 1)
    check(
        "T8.2 the same key at the same time: the same row wins whatever the order",
        forward == backward,
        True,
    )
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
