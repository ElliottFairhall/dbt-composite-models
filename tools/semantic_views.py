"""Create the semantic views in ``dbt_composite/semantic_views`` on Snowflake.

``generate_semantic_views.py`` writes one SQL file per domain. The pipeline runs this after the models
are built, with the same login, role and database as dbt, so each view sits beside the tables it
describes. A semantic view holds no data, so each file replaces the view whole; running it twice
changes nothing.

    python tools/semantic_views.py          # with the deploy environment set
"""

from __future__ import annotations

import logging
import os
import re
import sys
from pathlib import Path

import composite_layout as layout
import environments

LOG = logging.getLogger("semantic_views")
FOLDER = layout.RESIDUAL / "semantic_views"


def statements(folder: Path = FOLDER) -> dict[str, str]:
    """The statement in each file, without its comment lines or closing semicolon."""
    found = {}
    for path in sorted(folder.glob("*.sql")):
        lines = [
            x for x in path.read_text("utf-8").splitlines() if not x.startswith("--")
        ]
        found[path.stem] = "\n".join(lines).strip().rstrip(";")
    return in_import_order(found)


def in_import_order(found: dict[str, str]) -> dict[str, str]:
    """The views with each one after the views it imports.

    Args:
        found: the statement of each view, by name.

    Returns:
        The same views, in an order that creates every import first.

    Raises:
        ValueError: when the views import each other in a circle.
    """
    ordered: dict[str, str] = {}
    waiting = dict(found)
    while waiting:
        ready = [n for n, sql in waiting.items() if not needs(sql, waiting, n)]
        if not ready:
            raise ValueError("semantic views import each other: " + ", ".join(waiting))
        for name in ready:
            ordered[name] = waiting.pop(name)
    return ordered


def needs(sql: str, waiting: dict[str, str], own: str) -> bool:
    """Whether a statement imports a view that has not been created yet."""
    return any(
        f".{other.upper()}_SEMANTIC_VIEW DIMENSIONS" in sql
        for other in waiting
        if other != own
    )


def connect(env: dict[str, str]) -> object:
    """A session with the deployment's login, role, warehouse and database."""
    import snowflake.connector  # noqa: PLC0415 - only needed when deploying

    options = {
        "account": env["SNOWFLAKE_ACCOUNT"],
        "user": env["SNOWFLAKE_USER"],
        "role": env.get("SNOWFLAKE_ROLE"),
        "warehouse": env.get("SNOWFLAKE_WAREHOUSE"),
        "database": env.get("SNOWFLAKE_DATABASE"),
        "session_parameters": {"QUERY_TAG": "dbt_composite semantic views"},
    }
    if env.get("SNOWFLAKE_PRIVATE_KEY_PATH"):
        options["private_key_file"] = env["SNOWFLAKE_PRIVATE_KEY_PATH"]
    else:
        options["password"] = env["SNOWFLAKE_PASSWORD"]
    return snowflake.connector.connect(**{k: v for k, v in options.items() if v})


def view_name(sql: str) -> str:
    """The schema-qualified name a ``CREATE SEMANTIC VIEW`` statement creates."""
    found = re.search(r"SEMANTIC VIEW\s+(\w+\.\w+)", sql, re.IGNORECASE)
    if not found:
        raise ValueError("no semantic view name in: " + sql[:80])
    return found.group(1)


def grants(name: str, database: str, role: str) -> list[str]:
    """The statements that let a role query one view.

    Args:
        name: the view as ``SCHEMA.VIEW``.
        database: the database the view is in.
        role: the role to give access to.

    Returns:
        ``GRANT`` statements: use of the schema, and select on the view.
    """
    schema = name.split(".", 1)[0]
    return [
        f"GRANT USAGE ON SCHEMA {database}.{schema} TO ROLE {role}",
        f"GRANT SELECT ON SEMANTIC VIEW {database}.{name} TO ROLE {role}",
    ]


def apply(env: dict[str, str], folder: Path = FOLDER) -> list[str]:
    """Create each view and let the reader role query it; return the views that failed.

    A grant that fails is logged, not counted: the reader is then refused, which is the safe side.
    """
    wanted = statements(folder)
    if not wanted:
        return []
    failed = []
    reader = env.get("DBT_READER_ROLE") or environments.current().reader_role
    connection = connect(env)
    try:
        cursor = connection.cursor()  # type: ignore[attr-defined]
        for name, sql in wanted.items():
            try:
                cursor.execute(sql)
                LOG.info("semantic view %s created", name)
                for grant in grants(view_name(sql), env["SNOWFLAKE_DATABASE"], reader):
                    try:
                        cursor.execute(grant)
                    except Exception as error:  # noqa: BLE001 - the reader stays out
                        LOG.warning("%s: %s", grant, str(error)[:120])
            except Exception as error:  # noqa: BLE001 - report each failure, carry on
                LOG.error("semantic view %s failed: %s", name, str(error)[:300])
                failed.append(name)
    finally:
        connection.close()  # type: ignore[attr-defined]
    return failed


def main() -> int:
    """Create the views with the environment's login; exit 1 if any failed."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    return 1 if apply(dict(os.environ)) else 0


if __name__ == "__main__":
    raise SystemExit(main())
