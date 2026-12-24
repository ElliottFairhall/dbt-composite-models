"""Alert, pipeline run, report usage and generated view reports against hand-written cases.

Part of testing plan T4. Written for whoever is on call for the data platform: what broke
and whether it was fixed, how each pipeline ran day by day, how often reports fail, and
the view definitions that normalise the feeds. The run log is written directly, the way
the end-of-run hook writes it. Run with the snowflake-codebase environment::

    python run_metadata_figures_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

import logging
import sys
from datetime import timedelta

from run_accounting_check import load
from run_figures_check import TODAY, result, rows
from run_reporting_check import create_all
from run_scenarios import Run, check

FIRST = (TODAY - timedelta(days=3)).isoformat()
SECOND = (TODAY - timedelta(days=2)).isoformat()


def text(value: object) -> str:
    """A value as SQL."""
    if value is None:
        return "null"
    return f"'{value}'" if isinstance(value, str) else str(value)


def log(
    invocation: str, node: str, kind: str, status: str, when: str, **more: object
) -> str:
    """One row of the run log, as an insert's values."""
    values = {
        "message": None,
        "rows": None,
        "seconds": None,
        "trigger": "scheduled",
        **more,
    }
    seconds = int(values["seconds"] or 0)
    return (
        f"('{invocation}', '{kind}.{node}', '{node}', '{kind}', '{status}', "
        f"'{when} 10:00:00', '{when} 10:00:{seconds:02d}', "
        f"{text(values['seconds'])}, {text(values['rows'])}, {text(values['message'])}, "
        f"{text(values['trigger'])}, 'dev')"
    )


def write_log(run: Run) -> None:
    """Two invocations: the first has a failure, a skipped model, two failing tests and a warning; the second fixes the model."""
    entries = [
        log("i1", "orders", "model", "success", FIRST, seconds=10, rows=100),
        log("i1", "payments", "model", "error", FIRST, seconds=5, message="boom"),
        log("i1", "refunds", "model", "skipped", FIRST),
        log("i1", "shapes", "model", "warn", FIRST, seconds=20, rows=50),
        log("i1", "unique_orders", "test", "fail", FIRST, message="3 failures"),
        log("i1", "fresh_orders", "test", "warn", FIRST),
        log(
            "i2",
            "orders",
            "model",
            "success",
            SECOND,
            seconds=20,
            rows=300,
            trigger="manual",
        ),
        log("i2", "payments", "model", "success", SECOND, seconds=7, rows=40),
        log(
            "i3",
            "orders",
            "model",
            "success",
            SECOND,
            seconds=40,
            rows=500,
            trigger="manual",
        ),
    ]
    run.execute(
        "insert into dbt_run_log (invocation_id, node_id, node_name, resource_type, status, started_at,"
        " completed_at, execution_seconds, rows_affected, message, trigger_type, target_name) values "
        + ", ".join(entries)
    )
    run.execute("delete from fact_alert where 1 = 1")
    run.execute("delete from fact_pipeline_run where 1 = 1")
    run.dbt("run --select fact_alert fact_pipeline_run", 1)


def write_normalization(run: Run) -> None:
    """Three models: one with columns and a filter, one with none, one switched off."""
    run.variables["record_normalization"] = (
        False  # the projects would otherwise add their own rows
    )
    run.execute("delete from normalization_model where 1 = 1")
    run.execute("delete from normalization_model_column where 1 = 1")
    base = "('{n}', 'sd', 'ss', 'st', 'td', 'ts', 'tt', {f}, {p}, {o}, {a}, 'x', 'y', 'y', now(), now())"
    run.execute(
        "insert into normalization_model values "
        + ", ".join(
            [
                base.format(n="M1", f="'x > 0'", p="'id'", o="'loaded desc'", a="true"),
                base.format(n="M2", f="null", p="''", o="''", a="true"),
                base.format(n="M3", f="null", p="'id'", o="'id'", a="false"),
            ]
        )
    )
    run.execute(
        "insert into normalization_model_column values"
        " ('M1', 'amount', 'amt', 'NUMBER(10,2)', 2, false, false, '0', 'x', 'y', 'y', now(), now()),"
        " ('M1', 'id', 'id', 'VARCHAR', 1, true, true, null, 'x', 'y', 'y', now(), now())"
    )


def write_usage(run: Run) -> None:
    """Report runs on one day: three succeed, one fails, one has no status."""

    def use(key: str, status: str | None, millis: int, count: int) -> str:
        return (
            f"('{key}', 'dt_revenue_daily', 'dynamic_table', 'v', 'u', 'analyst', 'BU1',"
            f" '{FIRST} 09:00:00', {count}, {millis}, {text(status)}, null, 'snowflake', now())"
        )

    run.execute(
        "insert into fact_report_usage values "
        + ", ".join(
            [
                use("U1", "Success", 100, 10),
                use("U2", "Success", 300, 20),
                use("U3", "Success", 200, 30),
                use("U4", "Failed", 900, 0),
                use("U5", None, 50, 5),
            ]
        )
    )


def plain(table: list[tuple[object, ...]]) -> list[tuple[object, ...]]:
    """Dates and times as text, so they compare with what is written here."""
    return [tuple(str(v) if hasattr(v, "isoformat") else v for v in r) for r in table]


def main() -> int:
    """Build, write the log and the generated definitions, and check the reports."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None, reporting=False)
    load(run, {})
    check("every domain builds", run.dbt("seed", 1) and run.dbt("run", 1), True)
    write_log(run)
    write_normalization(run)
    write_usage(run)
    run.variables["reporting"] = True
    check("the reports compile", run.dbt("compile", 1), True)
    check("every report is created", create_all(run)[1], {})
    d1, d2 = FIRST, SECOND
    check(
        "dt_alert_summary: failures by type and day, resolved when a later run passed",
        plain(
            rows(
                run,
                "select alert_date, alert_type, severity, status, alert_count, resolved_count,"
                " open_count, critical_count, distinct_pipelines_impacted from dt_alert_summary"
                " where alert_date < current_date order by 1, 2",
            )
        ),
        [
            (d1, "Pipeline Failure", "Critical", "Resolved", 1, 1, 0, 1, 1),
            (d1, "Pipeline Warning", "Low", "Open", 1, 0, 1, 0, 1),
            (d1, "Test Failure", "High", "Open", 1, 0, 1, 0, 0),
            (d1, "Test Warning", "Medium", "Open", 1, 0, 1, 0, 0),
        ],
    )
    check(
        "dt_pipeline_health: runs by pipeline and day, a warning counts as a success, skipped apart",
        plain(
            rows(
                run,
                "select pipeline_name, run_date, run_count, success_count, failure_count, skipped_count,"
                " success_rate, avg_duration_seconds, max_duration_seconds, rows_processed"
                " from dt_pipeline_health where run_date < current_date order by 2, 1, 3",
            )
        ),
        [
            ("orders", d1, 1, 1, 0, 0, 1, 10, 10, 100),
            ("payments", d1, 1, 0, 1, 0, 0, 5, 5, None),
            ("refunds", d1, 1, 0, 0, 1, None, 0, 0, None),
            ("shapes", d1, 1, 1, 0, 0, 1, 20, 20, 50),
            ("orders", d2, 2, 2, 0, 0, 1, 30, 40, 800),
            ("payments", d2, 1, 1, 0, 0, 1, 7, 7, 40),
        ],
    )
    check(
        "vw_normalization_view_sql: columns in order, none noted, the inactive model left out",
        rows(
            run, "select model_name, view_sql from vw_normalization_view_sql order by 1"
        ),
        [
            (
                "M1",
                "CREATE OR REPLACE VIEW TD.TS.TT AS\nSELECT\n    TRY_CAST(id AS VARCHAR) AS id,\n"
                "    TRY_CAST(COALESCE(amt, 0) AS NUMBER(10,2)) AS amount\nFROM SD.SS.ST SRC\nWHERE x > 0\n"
                "QUALIFY ROW_NUMBER() OVER (PARTITION BY id ORDER BY loaded desc) = 1",
            ),
            (
                "M2",
                "CREATE OR REPLACE VIEW TD.TS.TT AS\nSELECT\n    /* No columns configured for this model */\n"
                "FROM SD.SS.ST SRC\nQUALIFY ROW_NUMBER() OVER (PARTITION BY 1 ORDER BY 1) = 1",
            ),
        ],
    )
    check(
        "vw_reporting_health: a day's report runs, failures include those with no status, rates from the count",
        plain(
            rows(
                run,
                "select report_name, execution_date, execution_count, success_count, failure_count,"
                " success_rate, avg_duration_ms, max_duration_ms, rows_returned from vw_reporting_health",
            )
        ),
        [("dt_revenue_daily", d1, 5, 3, 2, 0.6, 310, 900, 65)],
    )
    check(
        "fact_report_usage: keeps the five report runs written to it (empty on DuckDB otherwise)",
        rows(
            run,
            "select count(*), sum(rows_returned), sum(duration_ms) from fact_report_usage",
        ),
        [(5, 65, 1550)],
    )
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
