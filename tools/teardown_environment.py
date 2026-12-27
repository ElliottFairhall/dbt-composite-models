"""Remove an environment of environments.yml from an account: its database and its prefixed roles.

    python tools/teardown_environment.py -c <connection> --env dev            # list what would go, change nothing
    python tools/teardown_environment.py -c <connection> --env dev --apply    # remove it

The default environment is never removed by this: it is what the committed scripts and the pipeline build into. A
removed database can be brought back with ``UNDROP`` within the retention period; roles cannot.
"""

from __future__ import annotations

import argparse
import logging
import sys

import environments
import snowflake_session

LOG = logging.getLogger("teardown_environment")


def plan(env: environments.Environment, existing_roles: list[str]) -> list[str]:
    """What removing an environment drops: its database and, when they carry its prefix, its roles.

    Raises:
        SystemExit: for the default environment.
    """
    if env.name == environments.default().name:
        msg = f"{env.name} is the default environment: remove it by hand if you mean to"
        raise SystemExit(msg)
    statements = [f"DROP DATABASE IF EXISTS {env.database}"]
    if env.role_prefix:
        statements += [
            f"DROP ROLE IF EXISTS {r}"
            for r in sorted(existing_roles)
            if r.startswith(env.role_prefix)
        ]
    return statements


def main() -> int:
    """List what would go, or remove it."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    parser = argparse.ArgumentParser(description=(__doc__ or "").splitlines()[0])
    parser.add_argument("-c", "--connection", required=True)
    parser.add_argument("--env", required=True)
    parser.add_argument("--apply", action="store_true", help="remove what is listed")
    args = parser.parse_args()
    session = snowflake_session.open_session(args.connection)
    found = (
        {k.lower(): v for k, v in row.items()} for row in session.query("show roles")
    )
    statements = plan(environments.current(args.env), [str(r["name"]) for r in found])
    failed = 0
    for statement in statements:
        LOG.info("%s;", statement)
        if not args.apply:
            continue
        try:
            session.execute(statement)
        except snowflake_session.DeployError as error:
            failed += 1
            LOG.error("  failed: %s", " ".join(str(error).split())[:200])
    LOG.info(
        "%s",
        "nothing removed (add --apply)"
        if not args.apply
        else f"{len(statements) - failed} removed, {failed} failed",
    )
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
