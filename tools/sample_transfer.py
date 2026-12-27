"""Load the sample data from the DuckDB file into Snowflake's feed tables.

No files to manage: rows go straight across. Snowflake stages
them for the bulk load, which ``write_pandas`` does and cleans up itself.
"""

from __future__ import annotations

import logging
from collections.abc import Callable
from pathlib import Path
from typing import Any

import duckdb
import sample_data

LOG = logging.getLogger("trial")
DATABASE = "DBT_FEEDS_DB"
SEMI_STRUCTURED = ("variant", "object", "array")
# Set as each row is written, like the merge procedures do.
WRITE_STAMPS = {"load_timestamp", "record_updated_timestamp", "stg_loaded_at"}
Confirm = Callable[[str], bool]


def connect(connection: str) -> Any:  # noqa: ANN401 - connector has no useful type
    """A session for a connection named in the Snowflake CLI configuration."""
    import snowflake.connector  # noqa: PLC0415 - only needed to talk to Snowflake

    return snowflake.connector.connect(connection_name=connection)


def write_frame(session: Any, frame: Any, target: str) -> None:  # noqa: ANN401
    """Bulk load a DataFrame into an existing table."""
    from snowflake.connector.pandas_tools import write_pandas  # noqa: PLC0415

    database, schema, table = target.split(".")
    write_pandas(
        session,
        frame,
        table_name=table,
        database=database,
        schema=schema,
        quote_identifiers=False,
    )


def tables() -> list[tuple[str, str, dict[str, str]]]:
    """``(schema, table, columns)`` for every table the file holds."""
    return [
        (*feed.split("."), columns) for feed, columns in sample_data.feeds().items()
    ]


def row_count(session: Any, target: str) -> int:  # noqa: ANN401
    """Rows in a Snowflake table; fails if the table is not there."""
    cursor = session.cursor()
    cursor.execute(f"SELECT COUNT(*) FROM {target}")  # noqa: S608
    return int(cursor.fetchone()[0])


def written(column: str, data_type: str) -> str:
    """The expression that loads one column.

    The time a row was written is the time of the load, as the merge procedures stamp
    it. History would otherwise ignore a reload as older than what it already holds.
    """
    if column in WRITE_STAMPS:
        return "CURRENT_TIMESTAMP()::TIMESTAMP_NTZ"
    return f"PARSE_JSON({column})" if data_type.lower() in SEMI_STRUCTURED else column


def load_table(
    session: Any,  # noqa: ANN401
    con: duckdb.DuckDBPyConnection,
    target: str,
    source: str,
    columns: dict[str, str],
) -> int:
    """Replace one table's rows in a single statement, via a temporary table."""
    as_text = ", ".join(f'CAST("{c}" AS VARCHAR) AS {c.upper()}' for c in columns)
    frame = con.execute(f"SELECT {as_text} FROM {source}").df()  # noqa: S608
    frame = frame.astype("string")
    database, schema, table = target.split(".")
    staging = f"{database}.{schema}.{table}_INCOMING"
    definition = ", ".join(f"{c.upper()} VARCHAR" for c in columns)
    cursor = session.cursor()
    cursor.execute(f"CREATE OR REPLACE TEMPORARY TABLE {staging} ({definition})")
    write_frame(session, frame, staging)
    values = ", ".join(written(c, t) for c, t in columns.items())
    names = ", ".join(columns)
    # One statement: the table is never left empty or half loaded.
    cursor.execute(
        f"INSERT OVERWRITE INTO {target} ({names}) SELECT {values} FROM {staging}"  # noqa: S608
    )
    cursor.execute(f"DROP TABLE {staging}")
    return len(frame)


def load(
    session: Any,  # noqa: ANN401
    path: Path,
    confirm: Confirm,
    database: str = DATABASE,
    *,
    only_missing: bool = False,
) -> bool:
    """Copy tables up. Asks first if any target already has rows.

    With ``only_missing`` the tables that already hold rows are left alone and nothing is
    asked: it fills the feeds of models added since the last load without touching the
    rest, so history is not restamped.
    """
    plan = [
        (f"{database}.{schema}.{table}".upper(), f"{schema}.{table}", columns)
        for schema, table, columns in tables()
    ]
    filled = [t for t, _, _ in plan if row_count(session, t)]
    if only_missing:
        plan = [step for step in plan if step[0] not in filled]
        LOG.info(
            "%d table(s) already hold rows and are left alone; %d to load",
            len(filled),
            len(plan),
        )
    else:
        question = f"Replace the rows in {len(filled)} table(s), such as {filled[:3]}?"
        if filled and not confirm(question):
            LOG.info("Nothing changed.")
            return False
    with duckdb.connect(str(path), read_only=True) as con:
        for target, source, columns in plan:
            rows = load_table(session, con, target, source, columns)
            LOG.info("loaded %7d rows into %s", rows, target)
    return True
