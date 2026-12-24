"""Check that every reporting model resolves against the dimensions and facts.

The reporting SQL is written for Snowflake. dbt compiles it, sqlglot translates it to
DuckDB, and each model is created over made-up data in dependency order. This catches
missing tables and columns and type clashes. It does not prove Snowflake behaviour::

    pip install sqlglot
    python run_reporting_check.py
"""

from __future__ import annotations

import logging
import re
import sys

import duckdb
import sqlglot
from run_all_domains import load_feeds
from run_scenarios import Run, layout

LOG = logging.getLogger("composite_scenarios")
# Read Snowflake's ACCOUNT_USAGE, which DuckDB does not have, so empty here.
NEEDS_SNOWFLAKE = {"vw_reporting_health"}


def reporting_models(run: Run) -> list[tuple[str, str, list[str]]]:
    """``(name, compiled SQL, reporting parents)`` for each reporting model."""
    found = {
        key: node
        for key, node in layout.composed_nodes(run.work).items()
        if node["resource_type"] == "model"
        and node["original_file_path"].startswith("models/reporting/")
    }
    if not found:  # an empty list would pass every check that loops over the reports
        raise RuntimeError("no reporting models in any manifest")
    return [
        (
            node["name"],
            node["compiled_code"],
            [found[k]["name"] for k in node["depends_on"]["nodes"] if k in found],
        )
        for node in found.values()
    ]


def create_all(run: Run) -> tuple[int, dict[str, str]]:
    """Create every reporting model as a view; return the count and the failures."""
    pending = reporting_models(run)
    created: set[str] = set()
    failures: dict[str, str] = {}
    with duckdb.connect(str(run.work / "composite.duckdb")) as db:
        db.execute(
            f"attach '{(run.work / 'models_db.duckdb').as_posix()}' as MODELS_DB"
        )
        while pending:
            ready = [m for m in pending if all(p in created for p in m[2])]
            if not ready:
                failures.update(
                    {m[0]: "depends on a model that failed" for m in pending}
                )
                break
            for name, code, _parents in ready:
                try:
                    translated = sqlglot.transpile(
                        code, read="snowflake", write="duckdb"
                    )
                    db.execute(f"create view {name} as {translated[0]}")
                    db.execute(f"select * from {name}").fetchall()  # noqa: S608
                    created.add(name)
                except (duckdb.Error, sqlglot.errors.SqlglotError) as error:
                    failures[name] = " ".join(str(error).split())[:220]
            pending = [
                m for m in pending if m[0] not in created and m[0] not in failures
            ]
    return len(created), failures


def age_snapshot(run: Run) -> None:
    """Move the saved forecasts back a year, so that some months have finished.

    A forecast can only be scored once its month is over, which a first build never has.
    """
    with duckdb.connect(str(run.work / "composite.duckdb")) as db:
        db.execute(
            f"attach '{(run.work / 'models_db.duckdb').as_posix()}' as MODELS_DB"
        )
        db.execute(
            "create table aged_forecast as select * replace ("
            " cast(forecast_date - interval 12 month as date) as forecast_date,"
            " cast(target_month - interval 12 month as date) as target_month)"
            " from snap_forecast"
        )
        db.execute("drop view snap_forecast")
        db.execute("alter table aged_forecast rename to snap_forecast")


def empty_reports(run: Run) -> tuple[list[str], int]:
    """Reports returning no rows, and how many reports there are."""
    with duckdb.connect(str(run.work / "composite.duckdb")) as db:
        db.execute(
            f"attach '{(run.work / 'models_db.duckdb').as_posix()}' as MODELS_DB"
        )
        names = [m[0] for m in reporting_models(run)]
        empty = [
            n
            for n in names
            if db.execute(f"select count(*) from {n}").fetchone()[0] == 0  # noqa: S608
        ]
    return empty, len(names)


def empty_by_test(run: Run, select: str) -> list[str]:
    """Run the has_rows tests for the selected reports; return those that warned."""
    run.dbt(f"test --select {select}", 1)
    found = run.tests_with("has_rows_", {"warn"})
    return sorted({re.sub(r"^has_rows_|_$", "", name) for name in found})


def main() -> int:
    """Build the models, compile the reporting layer and create it."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None, reporting=False)
    load_feeds(run)
    # The first run creates dbt_run_log; the second fills it, and the run facts built after read it.
    if not (
        run.dbt("seed", 1)
        and run.dbt("run --select dbt_run_log", 1)
        and run.dbt("run", 1)
        and run.dbt("run", 1)
    ):
        return 1
    # A clean build raises no alerts, so record one failed run for the alert report to read.
    run.execute(
        "insert into dbt_run_log values ('inv', 'model.composite.fact_order', 'fact_order', 'model', "
        "'error', now() - interval 1 hour, now() - interval 1 hour, 1.5, null, 'simulated failure', "
        "'manual', 'dev')"
    )
    run.dbt("run --select fact_pipeline_run fact_alert", 1)
    run.variables["reporting"] = True
    if not run.dbt("compile", 1):
        return 1
    count, failures = create_all(run)
    for name, reason in sorted(failures.items()):
        LOG.info("FAIL  %s: %s", name, reason)
    LOG.info(
        "%d of %d reporting models created and queried", count, count + len(failures)
    )
    age_snapshot(run)
    empty, total = empty_reports(run)
    empty = [n for n in empty if n not in NEEDS_SNOWFLAKE]
    for name in empty:
        LOG.info("EMPTY  %s returns no rows", name)
    LOG.info("%d of %d reports return rows", total - len(empty), total)
    caught = empty_by_test(run, "reporting")
    LOG.info("has_rows finds %d empty reports: %s", len(caught), ", ".join(caught))
    run.execute("delete from fact_order where true")
    emptied = empty_by_test(run, "vw_daypart_scorecard")
    LOG.info("has_rows notices a report emptied of rows: %s", emptied)
    unexpected = set(caught) - NEEDS_SNOWFLAKE
    return (
        1
        if failures or empty or unexpected or emptied != ["vw_daypart_scorecard"]
        else 0
    )


if __name__ == "__main__":
    raise SystemExit(main())
