"""Move the tables of an account built into one schema to the schema of each domain.

    python tools/move_to_domain_schemas.py -c <connection>            # say what would move
    python tools/move_to_domain_schemas.py -c <connection> --apply    # move it

Tables are renamed, never rebuilt, so history, run logs and incremental facts keep their rows. The new schemas are
given to ``DBT_ROLE``, which has to create in them. Views and dynamic
tables are not moved: the next build makes them in their new schema, and the old ones can then be dropped by hand.
Run it once, before the first build with ``domain_schemas`` on, with a connection that may rename the tables.
Running it again finds nothing left to move.
"""

from __future__ import annotations

import argparse
import logging
import sys

import composite_layout as layout
import snowflake_session

LOG = logging.getLogger("move_to_domain_schemas")
DATABASE = "DBT_COMPOSITE_DB"
OLD_SCHEMA = "DBT_COMPOSITE"
ROLE = "DBT_ROLE"
# run tables no model owns: rows are added to the new table if a build has already started one
RUN_TABLES = {"dbt_deployments": "OPS", "composite_task_log": "OPS"}


def moves(tables: list[str], schemas: dict[str, str]) -> list[tuple[str, str]]:
    """``(table, new schema)`` for every table a model owns.

    Args:
        tables: the base tables still in the old schema.
        schemas: every model and seed with the schema it belongs in.
    """
    found = [(t, schemas.get(t.lower())) for t in sorted(tables)]
    return [(t, schema) for t, schema in found if schema and schema != OLD_SCHEMA]


def main() -> int:
    """Say what would move, or move it."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    parser = argparse.ArgumentParser(description=(__doc__ or "").splitlines()[0])
    parser.add_argument("-c", "--connection", required=True)
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    session = snowflake_session.open_session(args.connection)
    listed = session.query(
        f"select table_name from {DATABASE}.information_schema.tables"  # noqa: S608
        f" where table_schema = '{OLD_SCHEMA}' and table_type = 'BASE TABLE'"
        " and coalesce(is_dynamic, 'NO') = 'NO'"
    )
    old = [str(next(iter(r.values()))) for r in listed]
    there = {
        str(next(iter(r.values())))
        for r in session.query(
            f"select table_name from {DATABASE}.information_schema.tables where table_schema = 'OPS'"  # noqa: S608
        )
    }
    merged = [t for t in old if t.lower() in RUN_TABLES and t in there]
    for table in merged:
        LOG.info("%s: add the old rows to OPS.%s", table, table)
        if args.apply:
            source, target = (
                f"{DATABASE}.{OLD_SCHEMA}.{table}",
                f"{DATABASE}.OPS.{table}",
            )
            session.execute(
                f"insert into {target} select * from {source} minus select * from {target}"  # noqa: S608
            )
    planned = moves(
        [t for t in old if t not in merged], {**layout.schemas(), **RUN_TABLES}
    )
    made: set[str] = set()
    for table, schema in planned:
        LOG.info("%s -> %s", table, schema)
        if not args.apply:
            continue
        if schema not in made:
            session.execute(f"create schema if not exists {DATABASE}.{schema}")
            session.execute(
                f"grant ownership on schema {DATABASE}.{schema} to role {ROLE} copy current grants"
            )
            made.add(schema)
        session.execute(
            f"alter table {DATABASE}.{OLD_SCHEMA}.{table} rename to {DATABASE}.{schema}.{table}"
        )
    LOG.info(
        "%d tables %s",
        len(planned),
        "moved" if args.apply else "would move (add --apply)",
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
