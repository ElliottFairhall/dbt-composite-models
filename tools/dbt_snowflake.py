"""Publish a dbt solution as a dbt project object inside Snowflake.

A project object holds one folder and downloads nothing when it runs, so this
assembles that folder: the project, its installed packages, the macros it
borrows from another project, and a profile without any login. Then::

    python tools/dbt_snowflake.py composite -c <connection>
    EXECUTE DBT PROJECT DBT_COMPOSITE_DB.DBT_COMPOSITE.COMPOSITE ARGS = 'build';

The same statement can go in a task. Run ``dbt deps`` once before publishing.
"""

from __future__ import annotations

import argparse
import logging
import re
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass, field, replace
from pathlib import Path

import composite_layout as layout
import environments

SOLUTIONS = layout.SOLUTIONS
# The newest version Snowflake offers that matches what the projects are tested on.
DBT_VERSION = "1.12.3"
# Empty or sample feeds; give INTEGRATED_DB to read the real ones.
FEED_DATABASE = "DBT_FEEDS_DB"
FEED_DEFAULT = re.compile(r"(env_var\('DBT_FEED_DATABASE',\s*')\w+(')")
# What a project object has no use for.
LEFT_OUT = shutil.ignore_patterns(
    "target",
    "logs",
    "__pycache__",
    "integration_tests",
    "deploy",
    "docs",
    "profiles.yml",
    ".user.yml",
    "*.py",
    "*.duckdb",
)
PROFILE = """{profile}:
  target: snowflake
  outputs:
    snowflake:
      type: snowflake
      account: not used
      user: not used
      role: {role}
      warehouse: {warehouse}
      database: {database}
      schema: {schema}
      threads: 8
"""
LOG = logging.getLogger("dbt_snowflake")


@dataclass(frozen=True)
class Project:
    """One solution and where its project object lives."""

    folder: str
    profile: str
    database: str
    schema: str
    name: str
    # Folders borrowed from other projects: path inside this one -> source.
    borrowed: dict[str, str] = field(default_factory=dict)
    # Text of dbt_project.yml to change for running inside Snowflake.
    settings: dict[str, str] = field(default_factory=dict)

    @property
    def object_name(self) -> str:
        """The qualified name used by EXECUTE DBT PROJECT."""
        return f"{self.database}.{self.schema}.{self.name}"


PROJECTS = {
    "composite": Project(
        folder="dbt_composite",
        profile="composite",
        database="DBT_COMPOSITE_DB",
        schema="DBT_COMPOSITE",
        name="COMPOSITE",
        borrowed={
            "core/macros": "composite_core/macros",
            "core/generic": "composite_core/tests/generic",
            "scd2/macros": "dbt_scd2/macros",
            "scd2/generic": "dbt_scd2/tests/generic",
        },
        settings={
            "[../composite_core/macros, ../composite_core/tests/generic, ../dbt_scd2/macros, ../dbt_scd2/tests/generic]": (
                "[core/macros, core/generic, scd2/macros, scd2/generic]"
            ),
            # Read the feed tables, not the sample seeds.
            "demo_feeds: true ": "demo_feeds: false",
        },
    ),
    "scd2": Project(
        folder="dbt_scd2",
        profile="scd2_demo",
        database="DEMO_DB",
        schema="SCD2_DEMO",
        name="SCD2",
    ),
}


PACKAGES = "dbt_packages"


def split_project(name: str) -> Project:
    """A project split off from dbt_composite: its own folder, plus the shared macros and tests copied in."""
    return Project(
        folder=f"composite_projects/{name}",
        profile="composite",
        database="DBT_COMPOSITE_DB",
        schema="DBT_COMPOSITE",
        name=f"COMPOSITE_{name.upper()}",
        borrowed={
            "core/macros": "composite_core/macros",
            "core/generic": "composite_core/tests/generic",
            "scd2/macros": "dbt_scd2/macros",
            "scd2/generic": "dbt_scd2/tests/generic",
            PACKAGES: "dbt_composite/dbt_packages",
        },
        settings={
            "- ../../composite_core/macros": "- core/macros",
            "- ../../composite_core/tests/generic": "- core/generic",
            "- ../../dbt_scd2/macros": "- scd2/macros",
            "- ../../dbt_scd2/tests/generic": "- scd2/generic",
            "packages-install-path: ../../dbt_composite/dbt_packages": "packages-install-path: dbt_packages",
            "demo_feeds: true": "demo_feeds: false",
        },
    )


PROJECTS.update({name: split_project(name) for name in layout.build_order()})


def assemble(
    project: Project,
    out: Path,
    feed_database: str = FEED_DATABASE,
    env: environments.Environment | None = None,
) -> None:
    """Write the self-contained project folder.

    Args:
        project: Which solution.
        out: An empty or missing folder to fill.
        feed_database: Where the project reads its feeds by default.
        env: The environment it is published to: its database, roles and warehouse (the default when none).

    Raises:
        ValueError: If a setting to change is no longer in ``dbt_project.yml``.
    """
    env = env or environments.default()
    project = replace(project, database=env.database)
    shutil.copytree(
        SOLUTIONS / project.folder, out, ignore=LEFT_OUT, dirs_exist_ok=True
    )
    for inside, source in project.borrowed.items():
        # Installed packages are not in git: a fresh checkout has none until `dbt deps`. Publishing checks for
        # them (see main); assembling without them is fine for reading what would be published.
        if inside == PACKAGES and not (SOLUTIONS / source).is_dir():
            continue
        shutil.copytree(SOLUTIONS / source, out / inside, ignore=LEFT_OUT)
    config = out / "dbt_project.yml"
    text = config.read_text(encoding="utf-8")
    for old, new in project.settings.items():
        if old not in text:
            message = f"{config.name} no longer contains {old!r}"
            raise ValueError(message)
        text = text.replace(old, new)
    text = text.replace(
        "reader_role: DBT_COMPOSITE_READER", f"reader_role: {env.reader_role}"
    )
    config.write_text(text, encoding="utf-8")
    for path in out.rglob("*"):
        if path.suffix in (".sql", ".yml") and "dbt_packages" not in path.parts:
            body = path.read_text(encoding="utf-8")
            changed = FEED_DEFAULT.sub(rf"\g<1>{feed_database}\g<2>", body)
            if changed != body:
                path.write_text(changed, encoding="utf-8")
    profile = PROFILE.format(
        profile=project.profile,
        database=project.database,
        schema=project.schema,
        role=env.dbt_role,
        warehouse=env.warehouse,
    )
    (out / "profiles.yml").write_text(profile, encoding="utf-8")


def publish(project: Project, folder: Path, connection: str, database: str) -> int:
    """Create the project object, or add a new version of it, in ``database``."""
    command = [
        "snow",
        "dbt",
        "deploy",
        project.name,
        "--source",
        str(folder),
        "--database",
        database,
        "--schema",
        project.schema,
        "--dbt-version",
        DBT_VERSION,
        "-c",
        connection,
    ]
    return subprocess.run(command, check=False).returncode


def main() -> int:
    """Assemble and publish the named project."""
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("project", choices=PROJECTS)
    parser.add_argument("-c", "--connection", required=True)
    parser.add_argument("--feed-database")
    parser.add_argument(
        "--env",
        help="an environment of environments.yml (default: COMPOSITE_ENVIRONMENT, else the default)",
    )
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    env = environments.current(args.env)
    project = replace(PROJECTS[args.project], database=env.database)
    packages = project.borrowed.get(PACKAGES)
    if packages and not (SOLUTIONS / packages).is_dir():
        LOG.error("Install the packages first: dbt deps in dbt_composite.")
        return 1
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as work:
        folder = Path(work) / project.folder
        assemble(project, folder, args.feed_database or env.feed_database, env)
        code = publish(project, folder, args.connection, env.database)
    if not code:
        LOG.info("Run it: EXECUTE DBT PROJECT %s ARGS = 'build';", project.object_name)
    return code


if __name__ == "__main__":
    sys.exit(main())
