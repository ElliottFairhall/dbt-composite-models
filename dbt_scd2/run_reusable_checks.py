"""Pass and fail cases for the reusable tests and operations in this project.

Each check is shown good data, which it must accept, and bad data, which it must
reject. ``run_scenarios.py`` runs this after the history scenarios.

Run from anywhere:  python run_reusable_checks.py [--target snowflake_key]

The checks that need Snowflake (fingerprint, schema reconciliation, stale tables)
run only on a Snowflake target.
"""

import contextlib
import logging
import os
import re
import subprocess
import sys
from collections.abc import Generator
from pathlib import Path
from typing import Any

LOG = logging.getLogger("reusable_checks")
HERE = Path(__file__).resolve().parent
TARGET = sys.argv[sys.argv.index("--target") + 1] if "--target" in sys.argv else "dev"
SNOW = TARGET in ("snowflake", "snowflake_key")
ENV = {**os.environ, "DBT_PROFILES_DIR": str(HERE), "SCD2_TARGET": TARGET}
PROBE_TEST = HERE / "tests" / "zz_probe_reusable.sql"
PROBE_MODEL = HERE / "models" / "raw" / "zz_probe_legacy.sql"
# A second schema DBT_ROLE may create tables in, for the reconciliation mismatch.
OTHER_DATABASE, OTHER_SCHEMA = "MODELS_DB", "REFERENCE_DATA"
FAILURES: list[str] = []


def connect() -> Any:
    """Open a connection to the target being tested."""
    if not SNOW:
        import duckdb  # noqa: PLC0415 - only one backend is installed

        return duckdb.connect(str(HERE / "scd2.duckdb"))
    import snowflake.connector  # noqa: PLC0415 - only one backend is installed

    env = os.environ
    key = env.get("SNOWFLAKE_PRIVATE_KEY_PATH")
    login = (
        {"authenticator": "SNOWFLAKE_JWT", "private_key_file": key}
        if key
        else {"password": env["SNOWFLAKE_PASSWORD"]}
    )
    return snowflake.connector.connect(
        account=env["SNOWFLAKE_ACCOUNT"],
        user=env["SNOWFLAKE_USER"],
        role=env.get("SNOWFLAKE_ROLE", "DBT_ROLE"),
        warehouse=env.get("SNOWFLAKE_WAREHOUSE", "COMPUTE_WH"),
        database=env.get("SNOWFLAKE_DATABASE", "DEMO_DB"),
        schema=env.get("SNOWFLAKE_SCHEMA", "SCD2_DEMO"),
        **login,
    )


def execute(*statements: str) -> None:
    """Run statements on the target."""
    with contextlib.closing(connect()) as connection:
        cursor = connection.cursor()
        for statement in statements:
            cursor.execute(statement)


def dbt(*args: str) -> tuple[bool, str]:
    """Run dbt; return whether it succeeded, and its output."""
    done = subprocess.run(
        ["dbt", *args], cwd=HERE, env=ENV, capture_output=True, text=True, check=False
    )
    return done.returncode == 0, done.stdout + done.stderr


def record(name: str, ok: bool, output: str) -> None:
    """Log one result, with dbt's output when it is not what was expected."""
    LOG.info("  %s  %s", "PASS" if ok else "FAIL", name)
    if not ok:
        FAILURES.append(name)
        LOG.info("%s", output[-1500:])


@contextlib.contextmanager
def temporary(path: Path, text: str) -> Generator[None]:
    """A project file that exists only for one check."""
    path.write_text(text, encoding="utf-8")
    try:
        yield
    finally:
        path.unlink()


def assertion(name: str, sql: str, passes: bool) -> None:
    """Run ``sql`` as a test that must pass, or must fail on its rows."""
    with temporary(PROBE_TEST, sql + "\n"):
        succeeded, output = dbt("test", "--select", PROBE_TEST.stem)
    # A compile or SQL error also fails a run, so require a real test failure.
    rejected = not succeeded and re.search(r"FAIL \d+", output) is not None
    record(name, succeeded if passes else rejected, output)


def operation(name: str, macro: str, args: str, message: str | None) -> None:
    """Run an operation that must succeed, or must stop with ``message``."""
    succeeded, output = dbt("run-operation", macro, "--args", args)
    ok = succeeded if message is None else not succeeded and message in output
    record(name, ok, output)


def relation(table: str) -> str:
    """Jinja for a table in the target schema that dbt does not build."""
    return (
        "api.Relation.create(database=target.database, "
        f"schema=target.schema, identifier='{table}')"
    )


def set_up() -> None:
    """Small tables with known contents."""
    rows = "select 1 as n, 'a' as s union all select 2, 'b' union all select 3, 'c'"
    execute(
        f"create or replace table chk_good as {rows}",
        f"create or replace table chk_same as {rows}",
        "create or replace table chk_short as select n, s from chk_good where n < 3",
        "create or replace table chk_empty as select n, s from chk_good where n > 9",
        "create or replace table chk_nulls as "
        "select n, cast(null as varchar) as s from chk_good",
    )


def comparisons() -> None:
    """Row counts and column totals."""
    for other, passes in (("chk_same", True), ("chk_short", False)):
        verdict = "accepts" if passes else "rejects"
        assertion(
            f"row_count_matches {verdict} {other}",
            f"{{{{ test_row_count_matches({relation('chk_good')}, '{other}') }}}}",
            passes,
        )
        assertion(
            f"sum_matches {verdict} {other}",
            f"{{{{ test_sum_matches({relation('chk_good')}, 'n', '{other}') }}}}",
            passes,
        )
    assertion(
        "row_count_matches allows a gap inside the tolerance",
        f"{{{{ test_row_count_matches({relation('chk_short')}, 'chk_good', 40) }}}}",
        True,
    )


def column_checks() -> None:
    """Null rates, empty columns and the adapter's null count."""
    for table, passes in (("chk_good", True), ("chk_nulls", False)):
        verdict = "accepts" if passes else "rejects"
        assertion(
            f"null_rate_below {verdict} {table}",
            f"{{{{ test_null_rate_below({relation(table)}, 's') }}}}",
            passes,
        )
        assertion(
            f"no_all_null_columns {verdict} {table}",
            f"{{{{ test_no_all_null_columns({relation(table)}) }}}}",
            passes,
        )
    assertion(
        "null_count counts the nulls",
        "select total from (select {{ null_count('s') }} as total "  # noqa: S608
        f"from {{{{ {relation('chk_nulls')} }}}}) as counted where total != 3",
        True,
    )


def legacy_counts() -> None:
    """The legacy comparison reads the old table's name from model meta."""
    for legacy, passes in (("chk_good", True), ("chk_short", False)):
        model = (
            f"{{{{ config(meta={{'legacy_table': '{legacy}'}}) }}}}\n"
            "select n, s from chk_good\n"
        )
        with temporary(PROBE_MODEL, model):
            built, output = dbt("run", "--select", PROBE_MODEL.stem)
            if not built:
                record(f"legacy probe model builds against {legacy}", False, output)
                continue
            assertion(
                f"row_count_matches_legacy {'accepts' if passes else 'rejects'} "
                f"{legacy}",
                "{{ test_row_count_matches_legacy(ref('zz_probe_legacy')) }}",
                passes,
            )


def untested_models() -> None:
    """The sweep for models without tests."""
    operation(
        "list_untested_models accepts a tested model",
        "list_untested_models",
        "{path_contains: ods_customer}",
        None,
    )
    with temporary(PROBE_MODEL, "select 1 as n\n"):
        operation(
            "list_untested_models reports an untested model",
            "list_untested_models",
            "{path_contains: zz_probe_legacy}",
            "have no tests",
        )
    operation(
        "list_untested_models refuses a path that matches nothing",
        "list_untested_models",
        "{path_contains: no_such_folder}",
        "no models match",
    )


def fingerprints() -> None:
    """Whole-table comparison with hash_agg."""
    cases = (
        ("chk_good", "chk_same", True),
        ("chk_good", "chk_short", False),
        ("chk_good", "chk_empty", False),
        ("chk_empty", "chk_good", False),
    )
    for model, other, passes in cases:
        assertion(
            f"fingerprint_matches {'accepts' if passes else 'rejects'} "
            f"{model} against {other}",
            f"{{{{ test_fingerprint_matches({relation(model)}, '{other}', "
            "['n', 's']) }}",
            passes,
        )


def reconciliation() -> None:
    """Row counts across two schemas."""
    demo = "left_db: DEMO_DB, left_schema: SCD2_DEMO"
    other = f"right_db: {OTHER_DATABASE}, right_schema: {OTHER_SCHEMA}"
    operation(
        "reconcile_schemas accepts a schema against itself",
        "reconcile_schemas",
        f"{{{demo}, right_db: DEMO_DB, right_schema: SCD2_DEMO}}",
        None,
    )
    copy = f"{OTHER_DATABASE}.{OTHER_SCHEMA}.CHK_GOOD"
    execute(f"create or replace table {copy} as select n, s from chk_short")  # noqa: S608
    try:
        operation(
            "reconcile_schemas reports a different row count",
            "reconcile_schemas",
            f"{{{demo}, {other}}}",
            "table(s) differ",
        )
    finally:
        execute(f"drop table {copy}")
    operation(
        "reconcile_schemas refuses to compare nothing",
        "reconcile_schemas",
        f"{{{demo}, right_db: DEMO_DB, right_schema: NO_SUCH_SCHEMA}}",
        "no tables in common",
    )


def stale_tables() -> None:
    """The sweep for empty or stale tables."""
    here = "database: DEMO_DB, schema: SCD2_DEMO"
    operation(
        "audit_stale_tables reports an empty table",
        "audit_stale_tables",
        f"{{{here}, max_age_hours: 100000}}",
        "empty or stale",
    )
    execute("drop table chk_empty")
    operation(
        "audit_stale_tables accepts filled, recent tables",
        "audit_stale_tables",
        f"{{{here}, max_age_hours: 100000}}",
        None,
    )
    operation(
        "audit_stale_tables refuses a schema with no tables",
        "audit_stale_tables",
        "{database: DEMO_DB, schema: NO_SUCH_SCHEMA}",
        "no tables found",
    )


def main() -> int:
    """Run every case; return 1 if any behaved wrongly."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    logging.getLogger("snowflake").setLevel(logging.WARNING)
    LOG.info("== reusable tests and operations ==")
    set_up()
    try:
        comparisons()
        column_checks()
        legacy_counts()
        untested_models()
        if SNOW:
            fingerprints()
            reconciliation()
            stale_tables()
    finally:
        execute(
            *(
                f"drop table if exists {name}"
                for name in (
                    "chk_good",
                    "chk_same",
                    "chk_short",
                    "chk_empty",
                    "chk_nulls",
                )
            ),
            "drop view if exists zz_probe_legacy",
        )
    if FAILURES:
        LOG.info("%d FAILED:\n  - %s", len(FAILURES), "\n  - ".join(FAILURES))
        return 1
    LOG.info("ALL REUSABLE CHECKS PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())
