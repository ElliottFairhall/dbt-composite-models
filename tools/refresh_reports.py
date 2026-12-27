"""Refresh the reports that are empty, before the reporting project is built.

A report that dbt leaves unchanged keeps its old contents until its next scheduled refresh, which can
be a day away. When the facts under it were loaded since, the report is empty and its ``has_rows`` test
warns although nothing is wrong. Refreshing the empty ones first makes the test measure the data.
"""

from __future__ import annotations

import logging

import semantic_views

LOG = logging.getLogger(__name__)

SHOW = "SHOW DYNAMIC TABLES IN DATABASE {database}"


def empty_reports(rows: list[dict]) -> list[str]:
    """The qualified names of the active dynamic tables that hold no rows.

    Args:
        rows: the rows of ``SHOW DYNAMIC TABLES``, as dictionaries.

    Returns:
        Quoted ``database.schema.name`` strings, ready for ``ALTER DYNAMIC TABLE``.
    """
    return [
        f'"{r["database_name"]}"."{r["schema_name"]}"."{r["name"]}"'
        for r in rows
        if str(r.get("scheduling_state", "")).upper() == "ACTIVE" and not r.get("rows")
    ]


def refresh_empty(env: dict[str, str]) -> int:
    """Refresh every empty report in the deployment's database; a failure is logged, not raised.

    Args:
        env: the deployment's environment.

    Returns:
        How many reports were refreshed.
    """
    connection = semantic_views.connect(env)
    done = 0
    try:
        cursor = connection.cursor()  # type: ignore[attr-defined]
        cursor.execute(SHOW.format(database=env["SNOWFLAKE_DATABASE"]))
        names = [c[0] for c in cursor.description]
        shown = [dict(zip(names, row, strict=False)) for row in cursor.fetchall()]
        for name in empty_reports(shown):
            try:
                cursor.execute(f"ALTER DYNAMIC TABLE {name} REFRESH")
                done += 1
            except Exception as error:  # noqa: BLE001 - one report must not stop the others
                LOG.warning("could not refresh %s: %s", name, str(error)[:120])
    finally:
        connection.close()  # type: ignore[attr-defined]
    LOG.info("refreshed %d empty reports", done)
    return done
