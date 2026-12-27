"""The environments the composite models are deployed to: names, roles and schedules in one place.

    python tools/environments.py list
    python tools/environments.py render --env dev --out folder     # the setup scripts, nothing run
    python tools/environments.py apply -c <connection> --env dev          # run them (create-if-missing and create-or-alter)

``dbt_composite/environments.yml`` is the only file that names a database, a role prefix, a warehouse or
a schedule; the generators, the publishing tool and the pipeline all read it through this module.
"""

from __future__ import annotations

import argparse
import logging
import os
import re
import sys
from dataclasses import dataclass
from pathlib import Path

import composite_layout as layout
import snowflake_session
import yaml

CODEBASE = layout.ROOT
CONFIG = layout.RESIDUAL / "environments.yml"
ENV_VARIABLE = "COMPOSITE_ENVIRONMENT"
NAME = re.compile(r"^[A-Z][A-Z0-9_]*$")
LOG = logging.getLogger("environments")


@dataclass(frozen=True)
class Environment:
    """One deployment target."""

    name: str
    database: str
    feed_database: str = "DBT_FEEDS_DB"
    role_prefix: str = ""
    warehouse: str = "COMPUTE_WH"
    schedule: str | None = None

    def role(self, name: str) -> str:
        """A role's name in this environment."""
        return f"{self.role_prefix}{name}"

    @property
    def dbt_role(self) -> str:
        """The role dbt builds as."""
        return self.role("DBT_ROLE")

    @property
    def admin_role(self) -> str:
        """The role that reads and writes every domain in the clear."""
        return self.role("DATA_PLATFORM_ADMIN")

    @property
    def reader_role(self) -> str:
        """The role that reads the reports and nothing else."""
        return self.role("DBT_COMPOSITE_READER")

    @property
    def is_default_naming(self) -> bool:
        """True when roles carry no prefix, as in a single-environment account."""
        return not self.role_prefix

    def snowflake_defaults(self) -> dict[str, str]:
        """The values a Snowflake profile falls back on."""
        return {
            "SNOWFLAKE_ROLE": self.dbt_role,
            "SNOWFLAKE_WAREHOUSE": self.warehouse,
            "SNOWFLAKE_DATABASE": self.database,
            "SNOWFLAKE_SCHEMA": "DBT_COMPOSITE",
        }


def _check(name: str, entry: dict[str, object]) -> Environment:
    """Build one environment, refusing names that cannot be identifiers."""
    env = Environment(name=name, **entry)  # type: ignore[arg-type]
    for label, value in (
        ("database", env.database),
        ("feed_database", env.feed_database),
        ("warehouse", env.warehouse),
    ):
        if not NAME.match(value):
            msg = (
                f"environment {name}: {label} {value!r} is not an upper-case identifier"
            )
            raise ValueError(msg)
    if env.role_prefix and not NAME.match(env.role_prefix):
        msg = f"environment {name}: role_prefix {env.role_prefix!r} is not an upper-case identifier"
        raise ValueError(msg)
    return env


def load(path: Path = CONFIG) -> tuple[str, dict[str, Environment]]:
    """The default environment's name and every environment."""
    data = yaml.safe_load(path.read_text("utf-8"))
    found = {n: _check(n, e or {}) for n, e in data["environments"].items()}
    if data["default"] not in found:
        msg = f"default environment {data['default']!r} is not defined"
        raise ValueError(msg)
    return data["default"], found


def default(path: Path = CONFIG) -> Environment:
    """The default environment, whatever COMPOSITE_ENVIRONMENT says: what the committed scripts are written for."""
    name, found = load(path)
    return found[name]


def current(name: str | None = None, path: Path = CONFIG) -> Environment:
    """The environment named, else the one in COMPOSITE_ENVIRONMENT, else the default."""
    default, found = load(path)
    chosen = name or os.environ.get(ENV_VARIABLE) or default
    if chosen not in found:
        msg = f"no environment {chosen!r}; defined: {', '.join(found)}"
        raise SystemExit(msg)
    return found[chosen]


def tokens(env: Environment) -> dict[str, str]:
    """The placeholders of the setup templates and what they become."""
    prefix = f"'{env.role_prefix}' || " if env.role_prefix else ""
    return {
        "@DATABASE@": env.database,
        "@FEED_DATABASE@": env.feed_database,
        "@DBT_ROLE@": env.dbt_role,
        "@ADMIN_ROLE@": env.admin_role,
        "@READER_ROLE@": env.reader_role,
        "@WAREHOUSE@": env.warehouse,
        "@PREFIX_CONCAT@": prefix,
    }


def fill(text: str, env: Environment) -> str:
    """A template with its placeholders replaced."""
    for token, value in tokens(env).items():
        text = text.replace(token, value)
    return text


SETUP = layout.RESIDUAL / "deploy" / "setup"


def bootstrap(env: Environment) -> str:
    """The dbt role of an environment whose roles are prefixed; an unprefixed one comes from the account bootstrap."""
    if env.is_default_naming:
        return ""
    return (
        f"-- The dbt role of environment {env.name}. Its access to the feeds is granted separately.\n"
        # The feed database may not exist yet: the grants below need it, and it is created again, harmlessly, later.
        "USE ROLE SYSADMIN;\n"
        f"CREATE DATABASE IF NOT EXISTS {env.feed_database};\n\n"
        "USE ROLE SECURITYADMIN;\n\n"
        f"CREATE ROLE IF NOT EXISTS {env.dbt_role} COMMENT = 'Builds the composite models in {env.database}';\n"
        f"GRANT ROLE {env.dbt_role} TO ROLE SYSADMIN;\n"
        f"GRANT USAGE ON WAREHOUSE {env.warehouse} TO ROLE {env.dbt_role};\n"
        f"GRANT USAGE ON ALL SCHEMAS IN DATABASE {env.feed_database} TO ROLE {env.dbt_role};\n"
        f"GRANT USAGE ON FUTURE SCHEMAS IN DATABASE {env.feed_database} TO ROLE {env.dbt_role};\n"
        f"GRANT SELECT ON ALL TABLES IN DATABASE {env.feed_database} TO ROLE {env.dbt_role};\n"
        f"GRANT SELECT ON FUTURE TABLES IN DATABASE {env.feed_database} TO ROLE {env.dbt_role};\n"
        "-- The history lock and run log (created by dbt_composite/deploy/bootstrap.sql).\n"
        f"GRANT USAGE ON DATABASE ADMIN_DB TO ROLE {env.dbt_role};\n"
        f"GRANT USAGE ON SCHEMA ADMIN_DB.OBSERVABILITY TO ROLE {env.dbt_role};\n"
        "GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE ADMIN_DB.OBSERVABILITY.SCD2_LOCK"
        f" TO ROLE {env.dbt_role};\n"
        "GRANT SELECT, INSERT ON TABLE ADMIN_DB.OBSERVABILITY.SCD2_RUN_LOG"
        f" TO ROLE {env.dbt_role};\n"
    )


def render_setup(env: Environment) -> dict[str, str]:
    """The scripts that prepare an environment, in the order to run them, and its task graph last.

    The two generators sit beside the models, so they are imported here, not at the top.
    """
    sys.path.insert(0, str(layout.RESIDUAL))
    import generate_roles  # noqa: PLC0415
    import generate_tasks  # noqa: PLC0415

    def template(name: str) -> str:
        return fill((SETUP / name).read_text("utf-8"), env)

    return {
        "01_roles_dbt.sql": bootstrap(env),
        "02_sandbox.sql": template("V02006__DBT_COMPOSITE_SANDBOX.sql"),
        "03_domain_roles.sql": generate_roles.script(env),
        "04_tags.sql": template("V02007__DBT_COMPOSITE_GOVERNANCE_TAGS.sql"),
        "05_masking.sql": template("V02008__DBT_COMPOSITE_MASKING_POLICIES.sql"),
        "06_reader_role.sql": template("reader_role.sql"),
        "07_tasks.sql": generate_tasks.render(
            layout.build_order(), layout.project_reads(), env
        ),
    }


def apply(env: Environment, connection: str, with_tasks: bool = False) -> int:
    """Run the setup scripts on Snowflake; returns how many failed.

    Args:
        env: the environment to set up.
        connection: the name of a Snowflake connection.
        with_tasks: also create the task graph.

    Returns:
        The number of scripts that failed.
    """
    session = snowflake_session.open_session(connection)
    failed = 0
    for name, text in render_setup(env).items():
        if not text.strip() or (name.startswith("07") and not with_tasks):
            continue
        try:
            session.execute(text)
            LOG.info("%s: ok", name)
        except snowflake_session.DeployError as error:
            failed += 1
            LOG.info("%s: FAILED", name)
            LOG.error("%s", str(error)[-600:])
    return failed


def main() -> int:
    """List, render or apply."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    parser = argparse.ArgumentParser(description="The composite environments")
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("list")
    render = sub.add_parser(
        "render", help="write one environment's scripts to a folder, running nothing"
    )
    render.add_argument("--env")
    render.add_argument("--out", required=True)
    run = sub.add_parser("apply", help="run one environment's setup scripts")
    run.add_argument("-c", "--connection", required=True)
    run.add_argument("--env")
    run.add_argument(
        "--with-tasks",
        action="store_true",
        help="also create the task graph (publish the projects first)",
    )
    args = parser.parse_args()
    if args.command == "list":
        name, found = load()
        for key, env in found.items():
            LOG.info(
                "%s%s: %s, roles %s*",
                key,
                " (default)" if key == name else "",
                env.database,
                env.role_prefix,
            )
    elif args.command == "render":
        Path(args.out).mkdir(parents=True, exist_ok=True)
        for file, text in render_setup(current(args.env)).items():
            (Path(args.out) / file).write_text(text, "utf-8")
            LOG.info("wrote %s", file)
    else:
        return 1 if apply(current(args.env), args.connection, args.with_tasks) else 0
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
