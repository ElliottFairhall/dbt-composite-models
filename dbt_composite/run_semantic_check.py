"""Check each Cortex Analyst semantic model against the tables these dbt models build.

A semantic model names a table, then columns by expression and declared type. This reads
every file in ``semantic_models`` (corrected copies of the ``V064__semantic_models`` files), finds the dbt model with the same table name, and
reports columns that are missing or whose declared type clashes with the built one. Then it
computes every metric over the built table (translated from Snowflake SQL to DuckDB with sqlglot),
so a metric that names a missing field or does not parse is reported too::

    python run_semantic_check.py
"""

from __future__ import annotations

import logging
import re
import sys

import duckdb
import sqlglot
import yaml
from run_all_domains import load_feeds
from run_scenarios import PROJECT, Run

LOG = logging.getLogger("composite_scenarios")
SEMANTIC = PROJECT / "semantic_models"
NUMERIC = ("NUMBER", "INT", "FLOAT", "DECIMAL", "DOUBLE", "BIGINT", "NUMERIC")
IDENTIFIER = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")


def declared_columns(table: dict) -> list[tuple[str, str, str]]:
    """``(expression, declared type, kind)`` for each simple column of a semantic table."""
    found = []
    for kind in ("dimensions", "time_dimensions", "facts"):
        for column in table.get(kind) or []:
            expr = str(column.get("expr", ""))
            if IDENTIFIER.match(expr):
                found.append(
                    (expr.lower(), str(column.get("data_type", "")).upper(), kind)
                )
    return found


def built_types(run: Run) -> dict[str, dict[str, str]]:
    """Column name to DuckDB type for every built table."""
    tables: dict[str, dict[str, str]] = {}
    sql = "select table_name, column_name, data_type from information_schema.columns"
    for table, column, kind in run.query(sql):
        tables.setdefault(str(table), {})[str(column).lower()] = str(kind).upper()
    return tables


def clashes(declared: str, built: str) -> bool:
    """True when a declared Snowflake type cannot hold what the model builds."""
    numeric_declared = declared.startswith(NUMERIC)
    numeric_built = built.startswith(
        ("DECIMAL", "INT", "BIGINT", "DOUBLE", "FLOAT", "HUGEINT")
    )
    if (
        numeric_declared != numeric_built
        and declared
        and not declared.startswith("BOOLEAN")
    ):
        return declared.startswith(NUMERIC) or built.startswith("VARCHAR")
    return False


def problems(run: Run) -> list[str]:
    """Missing columns, missing tables and type clashes across all semantic models."""
    built = built_types(run)
    found: list[str] = []
    for path in sorted(SEMANTIC.glob("*.yaml")):
        model = yaml.safe_load(path.read_text("utf-8"))
        for table in model.get("tables") or []:
            base = table["base_table"]
            name = str(base["table"]).lower()
            if name not in built:  # a name used in two schemas is built as name__schema
                name = f"{name}__{str(base['schema']).lower()}"
            if name not in built:
                found.append(f"{path.stem}: {base['table']} is not built")
                continue
            for expr, declared, _kind in declared_columns(table):
                if expr not in built[name]:
                    found.append(f"{name}.{expr}: not in the built table")
                elif clashes(declared, built[name][expr]):
                    found.append(
                        f"{name}.{expr}: declared {declared}, built {built[name][expr]}"
                    )
    return found


def logical_columns(table: dict) -> list[tuple[str, str]]:
    """``(name, expression)`` for every dimension, time dimension and fact of a semantic table."""
    return [
        (str(column["name"]), str(column["expr"]))
        for kind in ("dimensions", "time_dimensions", "facts")
        for column in table.get(kind) or []
    ]


def metric_problems(run: Run) -> list[str]:
    """Metrics that cannot be computed over their built table."""
    built = built_types(run)
    found: list[str] = []
    for path in sorted(SEMANTIC.glob("*.yaml")):
        model = yaml.safe_load(path.read_text("utf-8"))
        for table in model.get("tables") or []:
            name = str(table["base_table"]["table"]).lower()
            if name not in built:
                name = f"{name}__{str(table['base_table']['schema']).lower()}"
            if name not in built or not table.get("metrics"):
                continue
            fields = ", ".join(
                f"{expr} as {field}" for field, expr in logical_columns(table)
            )
            for metric in table["metrics"]:
                sql = f"with t as (select {fields} from {name}) select {metric['expr']} from t"  # noqa: S608
                try:
                    run.query(
                        sqlglot.transpile(sql, read="snowflake", write="duckdb")[0]
                    )
                except (duckdb.Error, sqlglot.errors.SqlglotError) as error:
                    first = str(error).splitlines()[0]
                    found.append(
                        f"{path.stem}.{table['name']}.{metric['name']}: {first}"
                    )
    return found


def main() -> int:
    """Build every model, then compare."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None, reporting=False)
    load_feeds(run)
    if not (run.dbt("seed", 1) and run.dbt("run", 1)):
        return 1
    found = problems(run) + metric_problems(run)
    for line in found:
        LOG.info("MISMATCH  %s", line)
    LOG.info("%d mismatches", len(found))
    return 1 if found else 0


if __name__ == "__main__":
    raise SystemExit(main())
