"""The dbt stages of CI: run what changed, not everything.

``check`` needs no Snowflake account: it checks the model conventions, rehearses a deployment on
DuckDB, then runs the reports on made-up rows. ``deploy`` runs the same build on Snowflake::

    python tools/dbt_pipeline.py check [--base REF]
    python tools/dbt_pipeline.py deploy [--full]

What runs is decided by what changed (``dbt_plan.py``):

    nothing that any project is made of            dbt is skipped
    the shared macros, settings or this pipeline   every project
    anything else                                  the changed projects, what reads them, the project-wide tests

The models are split into projects (``composite_projects``), built one at a time into the same database in
the order ``order.yml`` gives. A project that fails holds up only the projects that read it; the others still build,
and the stage fails. ``check`` starts from an empty database, so it also builds what the changed projects read.
``deploy`` compares with the commit of the last successful deployment, recorded in the target database, so a failed
run is picked up next time.

The rehearsal and the deployment create the feed tables from the ``feeds`` project's ``sources.yml``
(``create_feed_tables``) and then run ``dbt build``. The reports are written in Snowflake SQL, so
the rehearsal leaves them out of the build and ``run_reporting_check.py`` translates and runs them.
Install ``dbt_composite/requirements-dbt.txt``.

``deploy`` reads the environment:

    SNOWFLAKE_ACCOUNT, SNOWFLAKE_USER   required
    SNOWFLAKE_PRIVATE_KEY_PATH          key-pair login; otherwise SNOWFLAKE_PASSWORD
    DBT_FEED_DATABASE                   where the feeds are (default DBT_FEEDS_DB, empty test
                                        tables; INTEGRATED_DB reads the real ones)
    SNOWFLAKE_ROLE, SNOWFLAKE_WAREHOUSE, SNOWFLAKE_DATABASE, SNOWFLAKE_SCHEMA   see profiles.yml
"""

from __future__ import annotations

import argparse
import logging
import os
import re
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path

import composite_layout as layout
import dbt_plan
import environments
import refresh_reports
import semantic_views

LOG = logging.getLogger("dbt_pipeline")
CODEBASE = layout.ROOT
PROJECT = layout.RESIDUAL
TEST_FEEDS = "DBT_FEEDS_DB"
REAL_FEEDS = "INTEGRATED_DB"
REPORTING = "reporting"  # the project of reports, built last
VARS = "{demo_feeds: false}"  # read the feed tables, never the sample seeds
REHEARSAL_VARS = "{demo_feeds: false, reporting: false}"  # reports are Snowflake SQL
# A change to one of these can alter any model without state:modified seeing it.
FULL_TRIGGERS = {
    "dbt_project.yml",
    "profiles.yml",
    "packages.yml",
    "package-lock.yml",
    "requirements-dbt.txt",
    "dbt_pipeline.py",
}


@dataclass
class Changes:
    """What differs from the commit being compared with."""

    base: str | None  # None means there is nothing to compare with
    files: list[str]

    @property
    def scope(self) -> str:
        """``full``, ``changed`` or ``skip``."""
        if self.base is None or any(Path(f).name in FULL_TRIGGERS for f in self.files):
            return "full"
        return "changed" if self.files else "skip"


def git(*args: str) -> str | None:
    """Run git in the codebase.

    Args:
        args: the git command and its arguments.

    Returns:
        Its output, or None when it fails.
    """
    result = subprocess.run(  # noqa: S603
        ["git", "-C", str(CODEBASE), *args],  # noqa: S607
        capture_output=True,
        text=True,
        check=False,
    )
    return None if result.returncode else result.stdout


def changes_since(ref: str | None) -> Changes:
    """The dbt files that differ from a commit, including uncommitted and new ones.

    Args:
        ref: the commit to compare with.

    Returns:
        The changes; without a usable commit, one that asks for everything.
    """
    if (
        not ref
        or set(ref) == {"0"}
        or git("cat-file", "-e", f"{ref}^{{commit}}") is None
    ):
        return Changes(None, [])
    below = layout.SOLUTIONS.relative_to(CODEBASE).as_posix()
    folders = list(layout.FOLDERS) if below == "." else [below]
    paths = ["--", *folders, "tools/dbt_pipeline.py", "tools/dbt_plan.py"]
    listed = (git("diff", "--name-only", "--relative", ref, *paths) or "") + (
        git("ls-files", "--others", "--exclude-standard", *paths) or ""
    )
    files = [
        layout.canonical(f)
        for f in listed.split()
        if not f.endswith(".md") and "/docs/" not in f
    ]
    return Changes(ref, sorted(set(files)))


def tool(name: str) -> str:
    """Find a command installed beside this Python, or on the path.

    Args:
        name: the command, such as ``dbt``.

    Returns:
        Its full path.

    Raises:
        SystemExit: when it is not installed.
    """
    found = shutil.which(name, path=str(Path(sys.executable).parent))
    found = found or shutil.which(name)
    if not found:
        requirements = PROJECT / "requirements-dbt.txt"
        LOG.error("%s is not installed: pip install -r %s", name, requirements)
        raise SystemExit(1)
    return found


def run(command: list[str], env: dict[str, str], cwd: Path = PROJECT) -> str:
    """Run one command, show its output and stop the pipeline if it fails.

    Args:
        command: the program and its arguments.
        env: the environment to run it in.
        cwd: the folder to run it in.

    Returns:
        What it printed.

    Raises:
        SystemExit: with the command's exit code when it fails.
    """
    LOG.info("> %s %s", Path(command[0]).stem, " ".join(command[1:]))
    lines = []
    with subprocess.Popen(  # noqa: S603
        command,
        cwd=cwd,
        env=env,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        encoding="utf-8",
        errors="replace",
    ) as process:
        for line in process.stdout or []:
            sys.stdout.write(line)
            lines.append(line)
    if process.returncode:
        raise SystemExit(process.returncode)
    return "".join(lines)


def dbt_args(target: str, dbt_vars: str) -> list[str]:
    """The options every dbt command in one stage shares.

    Args:
        target: the profile target.
        dbt_vars: the variables.

    Returns:
        The command line options.
    """
    return ["--profiles-dir", str(PROJECT), "--target", target, "--vars", dbt_vars]


def projects() -> list[tuple[str, Path]]:
    """Every dbt project in the order they build: the split ones, then what is left in dbt_composite."""
    split = [(n, layout.PROJECTS / n) for n in layout.build_order()]
    return [*split, (layout.RESIDUAL_NAME, PROJECT)]


def plan(changes: Changes) -> list[str]:
    """The projects a change reaches, in build order; the project-wide tests (``composite``) last."""
    files = None if changes.scope == "full" else changes.files
    return dbt_plan.to_build(files, layout.build_order(), layout.project_reads())


def owns_feeds(target: str) -> bool:
    """Whether this run may create the test feed tables.

    An environment with prefixed roles shares its account, and so the feed database, with the unprefixed one, which
    owns the tables. Its role can only read them. A local rehearsal builds its own database.
    """
    return target == "dev" or environments.current().is_default_naming


def sample_options(env: dict[str, str], dbt_vars: str) -> list[str]:
    """Options that leave out the freshness checks when the feeds are samples.

    Sample feeds are loaded once, so their age says nothing about a pipeline. Against the real feeds
    the checks stay on.

    Args:
        env: the environment; ``DBT_FEED_DATABASE`` says which feeds are read.
        dbt_vars: the variables of the stage, a ``{...}`` mapping.

    Returns:
        Extra options for ``dbt build``; none for the real feeds.
    """
    if env["DBT_FEED_DATABASE"].upper() == REAL_FEEDS:
        return []
    off = dbt_vars.rstrip("}") + ", dq_check_freshness: false}"
    return ["--vars", off, "--exclude", "test_name:recency"]


def build(
    target: str,
    env: dict[str, str],
    wanted: list[str],
    dbt_vars: str = VARS,
    target_path: str | None = None,
) -> None:
    """Create the test feed tables when they are asked for, then build and test each wanted project in order.

    A project that fails holds up the projects that read it, directly or through others; the rest still build.
    The stage fails at the end, so a deployment with a failure is not recorded and is picked up next time.

    Args:
        target: the profile target.
        env: the environment to run dbt in; ``DBT_FEED_DATABASE`` picks the feeds.
        wanted: the projects to build.
        dbt_vars: the variables to build with.
        target_path: a folder for dbt's artifacts, one subfolder per project; ``target/`` in each when not given.

    Raises:
        SystemExit: when a project failed, after the others have built.
    """
    dbt = tool("dbt")

    def common(name: str) -> list[str]:
        shared = dbt_args(target, dbt_vars)
        return shared + (
            ["--target-path", f"{target_path}/{name}"] if target_path else []
        )

    if env["DBT_FEED_DATABASE"].upper() != REAL_FEEDS and owns_feeds(target):
        feeds = layout.PROJECTS / layout.FEEDS_PROJECT
        run([dbt, "run-operation", "create_feed_tables", *common("feeds")], env, feeds)
    reads = layout.project_reads()
    failed: list[str] = []
    skipped: list[str] = []
    for name, folder in projects():
        if name not in wanted:
            continue
        # the project-wide tests read every project, so any failure holds them up
        held = name == layout.RESIDUAL_NAME or name in dbt_plan.held_up(failed, reads)
        if failed and held:
            LOG.info("== %s: skipped, it reads a project that failed", name)
            skipped.append(name)
            continue
        LOG.info("== %s", name)
        if name == REPORTING and target != "dev":
            refresh_reports.refresh_empty(env)
        try:
            run(
                [dbt, "build", *common(name), *sample_options(env, dbt_vars)],
                env,
                folder,
            )
        except SystemExit:
            LOG.error("== %s failed", name)
            failed.append(name)
    if failed:
        held_text = ", ".join(skipped) or "nothing"
        LOG.error("Failed: %s. Held up: %s.", ", ".join(failed), held_text)
        raise SystemExit(1)


def rehearse(work: Path, wanted: list[str]) -> None:
    """Check conventions, build the wanted projects on DuckDB and run the reports.

    Args:
        work: an empty folder for databases and artifacts.
        wanted: the projects a change reaches; what they read is built too, as the database starts empty.
    """
    dbt = tool("dbt")
    env = {**os.environ, "COMPOSITE_DB_DIR": str(work)}
    env["DBT_FEED_DATABASE"] = TEST_FEEDS
    run([dbt, "deps", "--profiles-dir", str(PROJECT)], env)
    for _, folder in projects():
        run([dbt, "parse", "--profiles-dir", str(PROJECT)], env, folder)
    run([tool("dbt-bouncer"), "run"], env)
    needed = dbt_plan.with_upstream(wanted, layout.project_reads())
    if layout.RESIDUAL_NAME in wanted:  # the project-wide tests read every project
        needed |= set(layout.build_order())
    chosen = [name for name, _ in projects() if name in needed]
    build("dev", env, chosen, REHEARSAL_VARS, str(work / "target"))
    # It builds its own database from made-up rows, reading the default feeds.
    run(
        [sys.executable, "run_reporting_check.py"],
        with_python_on_path(dict(os.environ)),
    )


def with_python_on_path(env: dict[str, str]) -> dict[str, str]:
    """Let the commands this one starts find ``dbt`` beside the Python that runs it.

    Args:
        env: the environment to pass on.

    Returns:
        A copy whose ``PATH`` starts with this Python's folder, so an environment
        that was not activated still works.
    """
    here = str(Path(sys.executable).parent)
    return {**env, "PATH": os.pathsep.join([here, env.get("PATH", "")])}


def scd2_scenarios() -> None:
    """Run the history materialisation's scenarios on DuckDB, in a copy of its folder."""
    project = layout.SOLUTIONS / "dbt_scd2"
    ignore = shutil.ignore_patterns("target", "logs", "*.duckdb*", ".user.yml")
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as work:
        copy = Path(work) / project.name
        shutil.copytree(project, copy, ignore=ignore)
        run(
            [sys.executable, str(copy / "run_scenarios.py")],
            with_python_on_path(dict(os.environ)),
            copy,
        )


def check(base: str | None) -> None:
    """Everything that needs no Snowflake account, for what changed.

    Args:
        base: the commit to compare with; None checks everything.
    """
    changes = changes_since(base)
    LOG.info("check: %s (%d changed files)", changes.scope, len(changes.files))
    if changes.scope == "full" or any("/dbt_scd2/" in f for f in changes.files):
        if (CODEBASE / "tools" / "check_codebase.py").is_file():
            codebase = [sys.executable, "tools/check_codebase.py", "--dbt"]
            run(codebase, dict(os.environ), CODEBASE)
        else:
            scd2_scenarios()
    if changes.scope == "skip":
        LOG.info("No dbt change since %s: nothing to check.", changes.base)
        return
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as work:
        rehearse(Path(work), plan(changes))


def last_deployment(target: str, env: dict[str, str]) -> str | None:
    """The commit of the last successful deployment to these feeds.

    Args:
        target: the profile target.
        env: the environment to run dbt in.

    Returns:
        The commit, or None when there is none or it read other feeds.
    """
    command = [tool("dbt"), "run-operation", "last_deployment"]
    printed = run(command + dbt_args(target, VARS), env)
    found = re.search(r"LAST_DEPLOYMENT=([0-9a-f]{40})\|(\w+)", printed)
    if not found or found[2].upper() != env["DBT_FEED_DATABASE"].upper():
        return None
    return found[1]


def snowflake_env(target: str | None) -> tuple[str, dict[str, str]]:
    """The target and environment a deployment runs with.

    Args:
        target: a profile target to use instead of Snowflake, such as ``dev``.

    Returns:
        The target and the environment.

    Raises:
        SystemExit: when the account or login is missing.
    """
    env = dict(os.environ)
    env["DBT_FEED_DATABASE"] = (
        env.get("DBT_FEED_DATABASE") or environments.current().feed_database
    )
    if target:
        return target, env
    key_pair = bool(env.get("SNOWFLAKE_PRIVATE_KEY_PATH"))
    needed = ["SNOWFLAKE_ACCOUNT", "SNOWFLAKE_USER"]
    needed += [] if key_pair else ["SNOWFLAKE_PASSWORD"]
    missing = [name for name in needed if not env.get(name)]
    if missing:
        LOG.error("Set %s to deploy.", ", ".join(missing))
        raise SystemExit(1)
    chosen = environments.current()
    for name, value in chosen.snowflake_defaults().items():
        env[name] = env.get(name) or value
    return "snowflake_key" if key_pair else "snowflake", env


def create_semantic_views(target: str, env: dict[str, str]) -> None:
    """Create the semantic views over the built tables; a view that fails fails the stage.

    Args:
        target: the profile target; DuckDB has no semantic views.
        env: the deployment's environment.

    Raises:
        SystemExit: when a view could not be created.
    """
    if target == "dev":
        return
    failed = semantic_views.apply(env)
    if failed:
        LOG.error("Semantic views failed: %s", ", ".join(failed))
        raise SystemExit(1)


def deploy(full: bool, target: str | None = None) -> None:
    """Build what changed since the last successful deployment, then record this one.

    Args:
        full: build everything, whatever was deployed before.
        target: a profile target to use instead of Snowflake.
    """
    target, env = snowflake_env(target)
    dbt = tool("dbt")
    run([dbt, "deps", "--profiles-dir", str(PROJECT)], env)
    changes = changes_since(None if full else last_deployment(target, env))
    LOG.info("deploy: %s (%d changed files)", changes.scope, len(changes.files))
    if changes.scope == "skip":
        LOG.info("Nothing to deploy since %s.", changes.base)
        create_semantic_views(target, env)
        return
    dbt_vars = REHEARSAL_VARS if target == "dev" else VARS
    wanted = plan(changes)
    LOG.info("deploy: building %d projects: %s", len(wanted), ", ".join(wanted))
    build(target, env, wanted, dbt_vars)
    create_semantic_views(target, env)
    head = (git("rev-parse", "HEAD") or "").strip()
    record = [
        dbt,
        "run-operation",
        "record_deployment",
        "--args",
        f"{{commit: {head}}}",
    ]
    run(record + dbt_args(target, dbt_vars), env)


def main() -> int:
    """Run the stage named on the command line.

    Returns:
        0 when the stage passes; a failing command exits with its own code.
    """
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("stage", choices=["check", "deploy"])
    parser.add_argument("--base", default=os.environ.get("DBT_BASE_REF"))
    parser.add_argument("--full", action="store_true", help="run everything")
    parser.add_argument("--target", help="deploy to this profile target instead")
    args = parser.parse_args()
    if args.stage == "check":
        check(None if args.full else args.base)
    else:
        deploy(args.full, args.target)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
