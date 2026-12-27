"""Run SQL on Snowflake with the Python connector.

The tools that tidy, move or tear down an environment use this. It reads the same
variables as the dbt profile (``SNOWFLAKE_ACCOUNT``, ``SNOWFLAKE_USER`` and a password
or a private key), or a named connection from the connector's own configuration file.

    SNOWFLAKE_ACCOUNT, SNOWFLAKE_USER        required without a named connection
    SNOWFLAKE_PRIVATE_KEY_PATH               key-pair login; otherwise SNOWFLAKE_PASSWORD
    SNOWFLAKE_ROLE, SNOWFLAKE_WAREHOUSE      optional

Each call opens a session of its own, so no statement can change the role or database
that the next one sees.
"""

from __future__ import annotations

import logging
import os
import time
from io import StringIO

LOG = logging.getLogger("snowflake_session")
ATTEMPTS = 3
TRANSIENT = ("timeout", "timed out", "connection reset", "service unavailable", "503")


class DeployError(RuntimeError):
    """A statement or a connection failed."""


def options(connection: str | None) -> dict[str, object]:
    """The connector arguments for a named connection, or for the environment.

    Args:
        connection: the name of a connection in the connector's configuration file.

    Returns:
        Keyword arguments for ``snowflake.connector.connect``.

    Raises:
        DeployError: when no connection is named and the account or user is missing.
    """
    chosen: dict[str, object] = {"server_session_keep_alive": False}
    if connection:
        chosen["connection_name"] = connection
        return chosen
    env = os.environ
    if not (env.get("SNOWFLAKE_ACCOUNT") and env.get("SNOWFLAKE_USER")):
        msg = "Name a connection with -c, or set SNOWFLAKE_ACCOUNT and SNOWFLAKE_USER."
        raise DeployError(msg)
    chosen["account"] = env["SNOWFLAKE_ACCOUNT"]
    chosen["user"] = env["SNOWFLAKE_USER"]
    if env.get("SNOWFLAKE_PRIVATE_KEY_PATH"):
        chosen["private_key_file"] = env["SNOWFLAKE_PRIVATE_KEY_PATH"]
    elif env.get("SNOWFLAKE_PASSWORD"):
        chosen["password"] = env["SNOWFLAKE_PASSWORD"]
    else:
        msg = "Set SNOWFLAKE_PRIVATE_KEY_PATH or SNOWFLAKE_PASSWORD."
        raise DeployError(msg)
    for name, key in (("SNOWFLAKE_ROLE", "role"), ("SNOWFLAKE_WAREHOUSE", "warehouse")):
        if env.get(name):
            chosen[key] = env[name]
    return chosen


def code_only(statement: str) -> str:
    """The statement without ``--`` comment lines, to tell an empty one from a real one.

    Args:
        statement: one statement as split from a script.

    Returns:
        The lines that are not comments.
    """
    return "\n".join(
        line for line in statement.splitlines() if not line.strip().startswith("--")
    )


class Session:
    """Runs statements, one session per call."""

    def __init__(self, connection: str | None) -> None:
        """Hold the connection arguments; nothing connects until a statement runs.

        Args:
            connection: the name of a connector connection, or None for the environment.
        """
        self.connection = connection

    def _run(self, sql: str) -> list[dict[str, object]]:
        """Run the statements in order and return the rows of the last one."""
        import snowflake.connector  # noqa: PLC0415 - only needed once a statement runs
        from snowflake.connector.util_text import split_statements  # noqa: PLC0415

        rows: list[dict[str, object]] = []
        with snowflake.connector.connect(**options(self.connection)) as session:
            cursor = session.cursor(snowflake.connector.DictCursor)
            for statement, _ in split_statements(
                StringIO(sql.lstrip("\ufeff")), remove_comments=False
            ):
                if code_only(statement).strip(" \t\r\n;"):
                    cursor.execute(statement)
                    rows = cursor.fetchall()
        return [{str(k).lower(): v for k, v in row.items()} for row in rows]

    def query(self, sql: str) -> list[dict[str, object]]:
        """Run the statements and return the rows of the last one.

        Args:
            sql: one or more statements.

        Returns:
            The rows, with lower-case column names.

        Raises:
            DeployError: when a statement fails, after retrying transient errors.
        """
        from snowflake.connector.errors import Error  # noqa: PLC0415

        for attempt in range(1, ATTEMPTS + 1):
            try:
                return self._run(sql)
            except Error as exc:
                transient = any(word in str(exc).lower() for word in TRANSIENT)
                if attempt == ATTEMPTS or not transient:
                    raise DeployError(str(exc)) from exc
                time.sleep(5 * attempt)
        raise DeployError("no attempt was made")

    def execute(self, sql: str) -> None:
        """Run statements whose rows are not needed.

        Args:
            sql: one or more statements.
        """
        self.query(sql)


def open_session(connection: str | None = None) -> Session:
    """Open a session factory for a named connection or the environment.

    Args:
        connection: the name of a connector connection, or None for the environment.

    Returns:
        A session that connects when it first runs a statement.
    """
    logging.getLogger("snowflake").setLevel(logging.CRITICAL)
    return Session(connection)
