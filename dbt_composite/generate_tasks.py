"""Write the Snowflake task graph that runs the projects as chained jobs.

One task per dbt project, each running that project's own project object (published by ``tools/dbt_snowflake.py``),
starting once the projects it reads have succeeded. The project-wide tests (``COMPOSITE``) run last. A task whose
predecessor failed does not run, so a failed project holds up only what reads it; the others carry on. A finalizer
task runs after every graph run, whatever happened, and writes each task that did not succeed into
``COMPOSITE_TASK_LOG``, which is how a failure is noticed.

    python generate_tasks.py            # writes deploy/tasks.sql

``deploy/tasks.sql`` is rewritten from ``order.yml``, so change the schedule below, not the file.
"""

from __future__ import annotations

import logging
import sys
from pathlib import Path

sys.path.insert(
    0,
    str(
        next(
            p / "tools"
            for p in Path(__file__).resolve().parents
            if (p / "tools").is_dir()
        )
    ),
)

import composite_layout as layout  # noqa: E402
import environments  # noqa: E402

LOG = logging.getLogger("generate_tasks")
PROJECT = Path(__file__).resolve().parent
OUT = PROJECT / "deploy" / "tasks.sql"
DATABASE = "DBT_COMPOSITE_DB"  # these five follow the environment: see use()
SCHEMA = f"{DATABASE}.DBT_COMPOSITE"
WAREHOUSE = "COMPUTE_WH"
# The graph starts once a day at 05:00 UTC. A project that needs its own time of day has no
# schedule of its own in one graph: give it a second graph with its own root.
SCHEDULE: str | None = "USING CRON 0 5 * * * UTC"  # None: no schedule, run by hand
PREFIX = "BUILD_"
ROOT = (
    layout.FEEDS_PROJECT
)  # the feed tests: everything that reads nothing else waits for them
TESTS = layout.RESIDUAL_NAME  # the project-wide tests
FINALIZER = "finalize"
OPS = f"{DATABASE}.OPS"  # the run tables (composite_core/macros/schemas.sql)
LOG_TABLE = f"{OPS}.COMPOSITE_TASK_LOG"
# the sample data project is switched off on Snowflake, so it has nothing to run
LEFT_OUT = {"demo"}


def use(env: environments.Environment) -> None:
    """Point the module at one environment: its database, warehouse and schedule."""
    global DATABASE, SCHEMA, WAREHOUSE, SCHEDULE, OPS, LOG_TABLE  # noqa: PLW0603
    DATABASE, WAREHOUSE, SCHEDULE = env.database, env.warehouse, env.schedule
    SCHEMA, OPS = f"{DATABASE}.DBT_COMPOSITE", f"{DATABASE}.OPS"
    LOG_TABLE = f"{OPS}.COMPOSITE_TASK_LOG"


def task_name(job: str) -> str:
    """The Snowflake name of a project's task."""
    return f"{SCHEMA}.{PREFIX}{job.upper()}"


def project_object(job: str) -> str:
    """The dbt project object a task runs."""
    return (
        f"{SCHEMA}.COMPOSITE" if job == TESTS else f"{SCHEMA}.COMPOSITE_{job.upper()}"
    )


def predecessors(order: list[str], reads: dict[str, set[str]]) -> dict[str, list[str]]:
    """What each job waits for: the projects it reads, else the feed tests; for the last tests, every leaf.

    Args:
        order: the split projects in build order.
        reads: for each project, the projects it reads.

    Returns:
        The jobs in an order that can be created, each with what it waits for.
    """
    jobs = [ROOT, *(p for p in order if p not in LEFT_OUT and p != ROOT)]
    after: dict[str, list[str]] = {ROOT: []}
    for job in jobs[1:]:
        needs = sorted(n for n in reads.get(job, set()) if n in jobs)
        after[job] = needs or [ROOT]
    followed = {n for needs in after.values() for n in needs}
    after[TESTS] = sorted(j for j in jobs if j not in followed) or [ROOT]
    return after


def statements(order: list[str], reads: dict[str, set[str]]) -> list[str]:
    """Every statement of the task graph, in the order to run them."""
    out = [
        f"CREATE SCHEMA IF NOT EXISTS {OPS};",
        f"CREATE TABLE IF NOT EXISTS {LOG_TABLE} (\n"
        "    graph_run_group_id VARCHAR,\n"
        "    task_name VARCHAR,\n"
        "    state VARCHAR,\n"
        "    error_message VARCHAR,\n"
        "    scheduled_time TIMESTAMP_LTZ,\n"
        "    logged_at TIMESTAMP_LTZ DEFAULT CURRENT_TIMESTAMP()\n"
        ");",
    ]
    for job, needs in predecessors(order, reads).items():
        head = f"CREATE OR ALTER TASK {task_name(job)}\n    WAREHOUSE = {WAREHOUSE}\n"
        if job == ROOT:
            if SCHEDULE:
                head += f"    SCHEDULE = '{SCHEDULE}'\n"
            head += "    ALLOW_OVERLAPPING_EXECUTION = FALSE\n"
        else:
            head += "    AFTER " + ", ".join(task_name(n) for n in needs) + "\n"
        # Dollar quotes, so the command can hold quotes of its own: the run log says it was scheduled
        command = "build --vars '{trigger_type: scheduled}'"
        out.append(
            f"{head}    AS EXECUTE DBT PROJECT {project_object(job)} ARGS = $${command}$$;"
        )
    out.append(
        f"CREATE OR ALTER TASK {task_name(FINALIZER)}\n    WAREHOUSE = {WAREHOUSE}\n"  # noqa: S608
        f"    FINALIZE = {task_name(ROOT)}\n    AS\n"
        f"    INSERT INTO {LOG_TABLE} (graph_run_group_id, task_name, state, error_message, scheduled_time)\n"
        "    SELECT graph_run_group_id, name, state, error_message, scheduled_time\n"
        f"    FROM TABLE({DATABASE}.INFORMATION_SCHEMA.TASK_HISTORY(\n"
        "        SCHEDULED_TIME_RANGE_START => DATEADD('hour', -6, CURRENT_TIMESTAMP())))\n"
        "    WHERE graph_run_group_id = SYSTEM$TASK_RUNTIME_INFO('CURRENT_TASK_GRAPH_RUN_GROUP_ID')\n"
        f"        AND schema_name = 'DBT_COMPOSITE' AND name LIKE '{PREFIX}%'\n"
        f"        AND name <> '{PREFIX}{FINALIZER.upper()}' AND state <> 'SUCCEEDED';"
    )
    return out


def render(
    order: list[str],
    reads: dict[str, set[str]],
    env: environments.Environment | None = None,
) -> str:
    """The whole file, for one environment (the default when none is given)."""
    use(env or environments.default())
    header = (
        "-- Purpose: run the composite projects as chained Snowflake tasks, one per dbt project.\n"
        "-- Generated by generate_tasks.py from order.yml; do not edit by hand.\n"
        "-- Publish the project objects first: python tools/dbt_snowflake.py <project> -c <connection>.\n"
        "-- Start it: ALTER TASK ... RESUME on every task (SYSTEM$TASK_DEPENDENTS_ENABLE does the lot).\n"
        "-- Run it now: EXECUTE TASK " + task_name(ROOT) + ";\n\n"
    )
    return header + "\n\n".join(statements(order, reads)) + "\n"


def main() -> int:
    """Write deploy/tasks.sql from the projects' build order and reads."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    order, reads = layout.build_order(), layout.project_reads()
    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text(render(order, reads, environments.default()), encoding="utf-8")
    LOG.info("%d statements written to %s", len(statements(order, reads)), OUT.name)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
