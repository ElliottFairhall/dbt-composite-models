"""Check that every report has rows when built from the sample data.

A report that returns nothing is not being tested, here or on the trial account. Each
report must also keep its rows and totals when the records it names change: nothing
lost, repeated or zeroed. Run after changing ``tools/sample_*.py`` or adding a report::

    python run_sample_check.py
"""

from __future__ import annotations

import logging
import re
import sys
from datetime import date

import duckdb
from run_reporting_check import age_snapshot, create_all
from run_scenarios import CHECKS, FAILURES, PROJECT, Run, check, layout

sys.path.insert(
    0, str(next(p / "tools" for p in PROJECT.parents if (p / "tools").is_dir()))
)

import sample_data  # noqa: E402
import sample_transfer  # noqa: E402

LOG = logging.getLogger("run_sample_check")
# Not about the sample data: vw_reporting_health needs Snowflake's own history views,
# and the other two summarise pipeline runs and alerts, which a test build records.
NOT_FROM_SAMPLE = {"vw_reporting_health", "dt_alert_summary", "dt_pipeline_health"}


def load_sample(run: Run) -> None:
    """Build today's sample data and copy it into the run's feed database."""
    path = run.work / "sample.duckdb"
    sample_data.build(path, date.today())
    with duckdb.connect(str(run.work / "integrated_db.duckdb")) as db:
        db.execute(f"attach '{path.as_posix()}' as sample (read_only)")
        for schema, table, _ in sample_transfer.tables():
            db.execute(f"create schema if not exists {schema.upper()}")
            db.execute(
                f"create table {schema.upper()}.{table} as "  # noqa: S608
                f"select * from sample.{schema}.{table}"
            )


def empty_reports(run: Run, names: list[str]) -> list[str]:
    """The reports that return no rows."""
    return [
        name
        for name in sorted(names)
        if name not in NOT_FROM_SAMPLE
        and not run.query(f"select 1 from {name} limit 1")  # noqa: S608
    ]


def lists_unknown(run: Run, names: list[str]) -> list[str]:
    """The report columns that hold the unknown member's key '-1' as a value.

    A fact that has not found its record points at '-1', which is right in the fact; a
    report should say 'Unknown' or leave the row out, never show it as an id or a name.
    Columns named *_key are the join keys a report passes through, so they are left alone.
    """
    found = []
    for name in names:
        columns = [
            str(r[0])
            for r in run.query(
                "select column_name from duckdb_columns() where table_name = "  # noqa: S608
                f"'{name}' and data_type = 'VARCHAR'"
            )
        ]
        found.extend(
            f"{name}.{column}"
            for column in columns
            if not column.lower().endswith("_key")
            and run.query(f"select 1 from {name} where \"{column}\" = '-1' limit 1")  # noqa: S608
        )
    return found


def unresolved_in_sample(run: Run) -> list[str]:
    """The facts that hold a row whose link found no record: the sample should resolve every one."""
    facts = [
        str(r[0])
        for r in run.query(
            "select table_name from duckdb_columns() where column_name = 'has_unresolved_link'"
        )
    ]
    return [
        f
        for f in sorted(facts)
        if run.query(f"select 1 from {f} where has_unresolved_link limit 1")  # noqa: S608
    ]


def figures(run: Run, names: list[str]) -> dict[str, tuple[object, ...]]:
    """Each report's row count and the total of each of its numeric columns."""
    numeric = (
        "select column_name from information_schema.columns where table_name = '{}'"
        " and data_type similar to '(DECIMAL.*|DOUBLE|FLOAT|.*INT.*)'"
        " order by column_name"
    )
    found = {}
    for name in names:
        columns = [str(r[0]) for r in run.query(numeric.format(name))]
        # exact decimals: a float total of x.5 rounds either way with the row order
        totals = "".join(f', round(sum("{c}"::decimal(38,6)), 0)' for c in columns)
        found[name] = run.query(f"select count(*){totals} from {name}")[0]  # noqa: S608
    return found


# Feeds with a history but no name column: another column to change.
OTHER_LABELS = [
    ("stg_dim_product_user", "country"),
    ("stg_dim_subscription", "collection_method"),
]


def rename_everything(run: Run) -> None:
    """Change a name on every record that has one, so history gains a new version."""
    sql = (
        "select table_schema, table_name, min(column_name)"
        " from information_schema.columns"
        " where table_catalog = current_database() and table_name like 'stg_dim_%'"
        " and data_type = 'VARCHAR'"
        " and (column_name like '%\\_name' escape '\\' or column_name = 'name')"
        " group by table_schema, table_name"
        " having count(*) filter (where true) > 0 and table_name in ("
        " select table_name from information_schema.columns"
        " where column_name = 'record_updated_timestamp')"
    )
    with duckdb.connect(str(run.work / "integrated_db.duckdb")) as db:
        others = [
            (str(row[0]), table, column)
            for table, column in OTHER_LABELS
            for row in db.execute(
                "select table_schema from information_schema.columns"
                " where table_name = ? and column_name = ?",
                [table, column],
            ).fetchall()
        ]
        for schema, table, column in db.execute(sql).fetchall() + others:
            db.execute(
                f"update {schema}.{table} set {column} = {column} || ' (renamed)',"  # noqa: S608
                " record_updated_timestamp = current_timestamp::timestamp"
            )


def changed_reports(run: Run, names: list[str]) -> list[str]:
    """Reports whose rows or totals move when every record gets a new version."""
    before = figures(run, names)
    rename_everything(run)
    run.variables["reporting"] = False
    check("the renamed records load", run.dbt("run", 1), True)
    run.variables["reporting"] = True  # the reports are views: they follow the data
    after = figures(run, names)
    return [n for n in names if before[n] != after[n]]


# A link to a history dimension, as a model declares it.
HISTORY_LINK = re.compile(
    r"\{'column': '(\w+)', 'model': '(dim_\w+)'[^}]*'history': true, 'key': '(\w+)'"
)


def history_links() -> list[tuple[str, str, str, str]]:
    """Each table column holding a version key: table, column, dimension, its key."""
    return [
        (path.stem, column, dim, key)
        for path in sorted(layout.model_files("*.sql"))
        for column, dim, key in HISTORY_LINK.findall(path.read_text("utf-8"))
    ]


def move_half_to_today(run: Run) -> int:
    """Point half of the rows at the record's current version, as later rows would."""
    moved = 0
    with duckdb.connect(str(run.work / "composite.duckdb")) as db:
        for table, column, dim, key in history_links():
            durable = f"{key[:-4]}_durable_key"
            moved += db.execute(
                f"update {table} as f set {column} = today.{key}"  # noqa: S608
                f" from {dim} as held, {dim} as today"
                f" where held.{key} = f.{column} and today.{durable} = held.{durable}"
                f" and today.is_current and held.{key} <> today.{key}"
                " and hash(f.rowid) % 2 = 0"
            ).fetchone()[0]
    return moved


def split_reports(run: Run, names: list[str]) -> list[str]:
    """Reports that change when a record's rows are spread over its versions."""
    before = figures(run, names)
    check("rows move to the newer versions", move_half_to_today(run) > 0, True)
    after = figures(run, names)
    return [n for n in names if before[n] != after[n]]


def main() -> int:
    """Build every domain from the sample data and count the reports' rows."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(split=True, demo_feeds=False, domains=None, reporting=False)
    load_sample(run)
    check("every domain builds", run.dbt("seed", 1) and run.dbt("run", 1), True)
    run.variables["reporting"] = True
    check("the reports compile", run.dbt("compile", 1), True)
    _, failures = create_all(run)
    check("every report is created", failures, {})
    listed = run.query(
        "select view_name from duckdb_views() where not internal"
        " and regexp_matches(view_name, '^(dt|vw|view|dim_campaign__)')"
    )
    names = sorted(str(r[0]) for r in listed if r[0] not in NOT_FROM_SAMPLE)
    age_snapshot(run)  # only a finished month can be scored
    check("every report returns rows", empty_reports(run, names), [])
    check(
        "renaming records changes no report's figures", changed_reports(run, names), []
    )
    check("no report splits a record across versions", split_reports(run, names), [])
    check("every link in the sample finds its record", unresolved_in_sample(run), [])
    check("no report lists the unknown member's key", lists_unknown(run, names), [])
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
