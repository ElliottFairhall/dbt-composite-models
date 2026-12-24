"""Check that the domains build as chained jobs, with the same figures as one full build.

T13.1 no domain depends on one that depends on it; T13.2 core, each domain and the reports run
as separate jobs and together build every model once with the same rows as one full build;
T13.3 (the logic only: the Snowflake tasks are checked on the trial) a failed domain holds up
just the domains that read it. Run::

    python run_chain_check.py
"""

from __future__ import annotations

import logging
import sys
import time

import chain
from run_sample_check import load_sample
from run_scenarios import CHECKS, FAILURES, PROJECT, Run, check, layout

LOG = logging.getLogger("run_chain_check")
# Set by the run itself each time, so they differ between two builds of the same data.
VOLATILE = {"record_updated_timestamp", "dbt_loaded_at", "run_started_at"}
# What the run wrote about itself: one row per node of each dbt call, so it differs by design.
RUN_RECORDS = {"dbt_run_log", "normalization_model", "normalization_model_column"}


def build(chained: bool) -> tuple[Run, dict[str, set[str]], list[str]]:
    """Build the sample data one way; return the run, the domain graph and the jobs that failed."""
    run = Run(split=True, demo_feeds=False, domains=None, reporting=True)
    load_sample(run)
    started = time.monotonic()
    run.dbt("parse", 1)  # with the reports, so the graph shows what reads what
    nodes = layout.composed_nodes(run.work)
    reads = chain.graph(nodes)
    run.variables["reporting"] = (
        False  # the reports use Snowflake functions; run_reporting_check covers them
    )
    failed: list[str] = []
    if chained:
        for name in other_order(project_reads(nodes)):
            LOG.info("project %s", name)
            project = (
                PROJECT if name == layout.RESIDUAL_NAME else layout.PROJECTS / name
            )
            target = "target" if name == layout.RESIDUAL_NAME else f"target_{name}"
            if not run._dbt("build", 1, project, target):
                failed.append(name)
                LOG.info("project %s FAILED", name)
    elif not run.dbt("build", 1):
        failed.append("build")
    LOG.info(
        "%s build took %d seconds",
        "reordered" if chained else "standard",
        time.monotonic() - started,
    )
    return run, reads, failed


def other_order(project_reads: dict[str, set[str]]) -> list[str]:
    """The split projects in another valid order than the build's (ties the other way), then the rest.

    The build runs the projects in the order ``build_order`` gives; if the projects really depend only on
    what they read, any order that keeps each after what it reads builds the same tables.
    """
    split = layout.build_order()
    needs = {p: project_reads.get(p, set()) & set(split) for p in split}
    done: list[str] = []
    while len(done) < len(split):
        ready = sorted(p for p in split if p not in done and needs[p] <= set(done))
        done.append(ready[-1])
    return [*done, layout.RESIDUAL_NAME]


def project_reads(nodes: dict) -> dict[str, set[str]]:
    """For each project, the projects whose models or seeds it reads."""
    found: dict[str, set[str]] = {}
    for node in nodes.values():
        for parent in node.get("depends_on", {}).get("nodes", []):
            other = nodes.get(parent)
            if other and other.get("project") != node.get("project"):
                found.setdefault(node["project"], set()).add(other["project"])
    return found


def tables(run: Run) -> dict[str, tuple[int, str]]:
    """Every table of the warehouse (views only read the feeds again) with its row count and a hash of its rows."""
    found: dict[str, tuple[int, str]] = {}
    columns: dict[str, list[str]] = {}
    for table, column in run.query(
        "select c.table_name, c.column_name from duckdb_columns() as c"
        " join duckdb_tables() as t on t.table_name = c.table_name and t.schema_name = c.schema_name"
        " where c.schema_name = 'main' order by c.table_name, c.column_index"
    ):
        if str(column).lower() not in VOLATILE and str(table) not in RUN_RECORDS:
            columns.setdefault(str(table), []).append(str(column))
    for table, names in sorted(columns.items()):
        parts = ", ".join(f"coalesce(cast(\"{c}\" as varchar), '~')" for c in names)
        row = run.query(
            "select count(*), md5(coalesce(string_agg(h, '' order by h), '')) from ("  # noqa: S608
            f'select md5(concat_ws(chr(31), {parts})) as h from "{table}")'
        )[0]
        found[table] = (int(str(row[0])), str(row[1]))
    return found


def unlike(
    full: dict[str, tuple[int, str]], parted: dict[str, tuple[int, str]]
) -> list[str]:
    """Tables missing from one build or holding other rows in the two."""
    out = [f"{t}: only in one build" for t in sorted(set(full) ^ set(parted))]
    out += [
        f"{t}: {full[t][0]} rows against {parted[t][0]}"
        if full[t][0] != parted[t][0]
        else f"{t}: same rows counted, different values"
        for t in sorted(set(full) & set(parted))
        if full[t] != parted[t]
    ]
    return out


def check_logic(reads: dict[str, set[str]]) -> None:
    """The order and the held-up sets, on the real graph."""
    jobs = chain.order(reads)
    check(
        "every domain runs after the domains it reads",
        [d for i, d in enumerate(jobs) if any(n in jobs[i:] for n in reads[d])],
        [],
    )
    check("every domain is in the order once", sorted(jobs), sorted(reads))
    check("the reports run last", jobs[-1], "reporting")
    check(
        "a failed orders job holds up the domains that read orders, and the reports",
        sorted(chain.held_up(reads, {"orders"})),
        ["marketing", "payments", "reporting"],
    )
    check(
        "a failed locations job holds up only the reports",
        sorted(chain.held_up(reads, {"locations"})),
        ["reporting"],
    )
    check(
        "a failed job holds up nothing it does not feed",
        sorted(
            set(chain.held_up(reads, {"payments"})) & {"orders", "finance", "customers"}
        ),
        [],
    )
    check(
        "a loop between domains is refused",
        _refused({"a": {"b"}, "b": {"a"}}),
        True,
    )


def _refused(reads: dict[str, set[str]]) -> bool:
    """True when ordering the domains fails because they read each other."""
    try:
        chain.order(reads)
    except ValueError as error:
        return chain.CYCLE_MESSAGE in str(error)
    return False


def main() -> int:
    """Build once whole and once in jobs, then compare."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    chained, reads, failed = build(True)
    check_logic(reads)
    check("every chained job succeeds", failed, [])
    full, _, full_failed = build(False)
    check("the full build succeeds", full_failed, [])
    check(
        "projects built in another valid order give the same rows in every table",
        unlike(tables(full), tables(chained)),
        [],
    )
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
