"""Remove the objects that earlier layouts of the models left behind on an account.

    python tools/tidy_trial.py -c <connection>            # list what would go, change nothing
    python tools/tidy_trial.py -c <connection> --apply    # remove it

What goes, decided from what is on the account at the time:

* views and dynamic tables of models still in the old single schema, ``DBT_COMPOSITE`` (each has its copy in a
  domain schema, or is no longer built);
* the old per-domain task graph (``COMPOSITE_*`` tasks), only while its root is suspended;
* ``DBT_DEPLOYMENTS`` in the old schema, only when every row of it is also in ``OPS``;
* the retired opportunity table;
* the schema and roles of the masking test (``H5_PROBE``, ``PROBE_*``).

The dbt project objects, the ``BUILD_*`` tasks, the task log and every domain schema are left alone. A removed
table, dynamic table or schema can be brought back with ``UNDROP`` within the retention period.
"""

from __future__ import annotations

import argparse
import logging
import sys
from dataclasses import dataclass, field

import composite_layout as layout
import snowflake_session

LOG = logging.getLogger("tidy_trial")
DATABASE = "DBT_COMPOSITE_DB"
OLD = "DBT_COMPOSITE"
OLD_TASK = "COMPOSITE_"
OLD_ROOT, OLD_FINALIZER = "COMPOSITE_SEEDS", "COMPOSITE_FINALIZE"
RETIRED = ("ODS_OPPORTUNITY_RETIRED_20261212B",)
PROBE_SCHEMA = "H5_PROBE"
PROBE_ROLES = ("PROBE_MANAGER", "PROBE_OTHER")


@dataclass
class Found:
    """What the account holds that bears on the plan."""

    objects: list[tuple[str, str, bool]] = field(
        default_factory=list
    )  # name, type, dynamic
    tasks: dict[str, str] = field(default_factory=dict)  # name -> state
    unsaved_deployments: int = 0  # rows of the old record that OPS lacks
    schemas: set[str] = field(default_factory=set)
    roles: set[str] = field(default_factory=set)


def superseded(found: Found, models: set[str]) -> list[str]:
    """Removals for the old schema's views, dynamic tables and spare tables."""
    out, where = [], f"{DATABASE}.{OLD}"
    for name, kind, dynamic in sorted(found.objects):
        is_model = name.lower() in models
        saved = name == "DBT_DEPLOYMENTS" and not found.unsaved_deployments
        if kind == "VIEW" and is_model:
            out.append(f"DROP VIEW IF EXISTS {where}.{name}")
        elif dynamic and is_model:
            out.append(f"DROP DYNAMIC TABLE IF EXISTS {where}.{name}")
        elif name in RETIRED or saved:
            out.append(f"DROP TABLE IF EXISTS {where}.{name}")
    return out


def old_tasks(found: Found) -> list[str]:
    """Removals for the old graph, finalizer first and root last.

    None while the root is started: a running graph is in use.
    """
    if found.tasks.get(OLD_ROOT, "suspended") != "suspended":
        return []
    order = {OLD_FINALIZER: 0, OLD_ROOT: 2}
    names = [n for n in found.tasks if n.startswith(OLD_TASK)]
    names.sort(key=lambda n: (order.get(n, 1), n))
    return [f"DROP TASK IF EXISTS {DATABASE}.{OLD}.{n}" for n in names]


def plan(found: Found, models: set[str]) -> list[str]:
    """Every statement that would run."""
    out = old_tasks(found) + superseded(found, models)
    if PROBE_SCHEMA in found.schemas:
        out.append(f"DROP SCHEMA IF EXISTS {DATABASE}.{PROBE_SCHEMA}")
    return out + [f"DROP ROLE IF EXISTS {r}" for r in PROBE_ROLES if r in found.roles]


def rows(session: snowflake_session.Session, sql: str) -> list[dict[str, object]]:
    """A query's rows with lower-case column names."""
    return [{k.lower(): v for k, v in r.items()} for r in session.query(sql)]


def look(session: snowflake_session.Session) -> Found:
    """Read the account; changes nothing."""
    listed = rows(
        session,
        "select table_name n, table_type t, coalesce(is_dynamic, 'NO') d"  # noqa: S608
        f" from {DATABASE}.information_schema.tables where table_schema = '{OLD}'",
    )
    found = Found(objects=[(str(r["n"]), str(r["t"]), r["d"] == "YES") for r in listed])
    tasks = rows(session, f"show tasks in schema {DATABASE}.{OLD}")
    found.tasks = {str(r["name"]): str(r["state"]) for r in tasks}
    if any(n == "DBT_DEPLOYMENTS" for n, _, _ in found.objects):
        old, new = (
            f"{DATABASE}.{OLD}.DBT_DEPLOYMENTS",
            f"{DATABASE}.OPS.DBT_DEPLOYMENTS",
        )
        sql = f"select count(*) n from (select * from {old} minus select * from {new})"  # noqa: S608
        found.unsaved_deployments = int(str(rows(session, sql)[0]["n"]))
    schemas = rows(session, f"show schemas in database {DATABASE}")
    found.schemas = {str(r["name"]) for r in schemas}
    found.roles = {str(r["name"]) for r in rows(session, "show roles like 'PROBE%'")}
    return found


def run(session: snowflake_session.Session, statements: list[str]) -> int:
    """Run each statement, carrying on past a failure; returns how many failed."""
    failed = 0
    for statement in statements:
        LOG.info("%s;", statement)
        try:
            session.execute(statement)
        except snowflake_session.DeployError as error:
            failed += 1
            LOG.error("  failed: %s", " ".join(str(error).split())[:200])
    return failed


def main() -> int:
    """List what would go, or remove it."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    parser = argparse.ArgumentParser(description=(__doc__ or "").splitlines()[0])
    parser.add_argument("-c", "--connection", required=True)
    parser.add_argument("--apply", action="store_true", help="remove what is listed")
    args = parser.parse_args()
    session = snowflake_session.open_session(args.connection)
    statements = plan(look(session), set(layout.schemas()))
    if not args.apply:
        for statement in statements:
            LOG.info("%s;", statement)
        LOG.info("%s would be removed (add --apply)", len(statements))
        return 0
    failed = run(session, statements)
    LOG.info("%s removed, %s failed", len(statements) - failed, failed)
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
