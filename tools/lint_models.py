"""Lint the SQL of the composite projects, with their Jinja rendered by dbt.

    python tools/lint_models.py                 # every project; exit 1 on any finding
    python tools/lint_models.py orders payments # some projects
    python tools/lint_models.py --base REF      # the projects whose files changed since a commit
    python tools/lint_models.py --fix orders    # let sqlfluff rewrite what it can, in the source files

The rules are in ``composite_core/sqlfluff.cfg``. Several macros read the columns of what they select
from, so the one-project copy is built on DuckDB first (empty feeds are enough) and every project is then
rendered against that database. Needs ``sqlfluff-templater-dbt`` (dbt_composite/requirements-dbt.txt).
"""

from __future__ import annotations

import argparse
import json
import logging
import os
import shutil
import subprocess
import sys
import tempfile
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import classification_check
import composite_layout as layout
import dbt_plan
from dbt_pipeline import changes_since

LOG = logging.getLogger("lint_models")
RULES = layout.SOLUTIONS / "composite_core" / "sqlfluff.cfg"
VARS = "{demo_feeds: false, reporting: false}"
SHOWN = 200  # findings listed before the counts
JOBS = 4  # sqlfluff uses one core, so this takes about four cores of the machine
# written by generate_projects.py: they change with every new model and hold no SQL to lint
GENERATED = {
    "conformed_list.sql",
    "classification_list.sql",
    "order.yml",
    "dbt_project.yml",
    "_published.yml",
}


def tool(name: str) -> str:
    """A command installed beside this Python."""
    return str(Path(sys.executable).parent / name)


def prepare(work: Path) -> dict[str, str]:
    """Build the one-project copy on DuckDB, so that every relation a macro looks at exists.

    Returns:
        The environment the lint runs in.

    Raises:
        SystemExit: when the build fails.
    """
    env = {
        **os.environ,
        "COMPOSITE_DB_DIR": str(work),
        "DBT_SEND_ANONYMOUS_USAGE_STATS": "false",
    }
    env["DBT_FEED_DATABASE"] = "DBT_FEEDS_DB"
    flat = work / "flat"
    subprocess.run(  # noqa: S603
        [sys.executable, str(layout.RESIDUAL / "flatten.py"), str(flat)],
        check=True,
        env=env,
    )
    common = [
        "--project-dir",
        str(flat),
        "--profiles-dir",
        str(layout.RESIDUAL),
        "--vars",
        VARS,
    ]
    common += ["--target-path", str(work / "target"), "--log-path", str(work / "logs")]
    for command in (["run-operation", "create_feed_tables"], ["seed"], ["run"]):
        done = subprocess.run(  # noqa: S603
            [tool("dbt"), *command, *common],
            check=False,
            env=env,
            capture_output=True,
            text=True,
        )
        if done.returncode:
            LOG.error(done.stdout[-3000:])
            raise SystemExit(1)
    return env


def config_for(project: Path, work: Path) -> Path:
    """The lint rules plus where dbt finds this project."""
    path = work / f"{project.name}.cfg"
    path.write_text(
        RULES.read_text("utf-8")
        + f"\n[sqlfluff:templater:dbt]\nproject_dir = {project}\nprofiles_dir = {layout.RESIDUAL}\ntarget = dev\n"
        # read by the templater as --vars: the feed tables, not the sample seeds
        "\n[sqlfluff:templater:dbt:context]\ndemo_feeds = False\n",
        "utf-8",
    )
    return path


def lint(project: Path, work: Path, env: dict[str, str], *, fix: bool) -> list[str]:
    """One project's findings, as ``file:line code description``; with ``fix``, rewrite first.

    Raises:
        SystemExit: when sqlfluff itself fails.
    """
    base = ["--config", str(config_for(project, work)), "--ignore-local-config"]
    models = str(project / "models")
    # DuckDB lets one process open a file for writing, so each project works on its own copy of the databases
    own = work / f"db_{project.name}"
    own.mkdir()
    for database in work.glob("*.duckdb"):
        shutil.copy2(database, own / database.name)
    env = {
        **env,
        "COMPOSITE_DB_DIR": str(own),
        "DBT_TARGET_PATH": str(work / f"t_{project.name}"),
        "DBT_LOG_PATH": str(work / f"logs_{project.name}"),
    }
    if fix:
        subprocess.run(  # noqa: S603
            [tool("sqlfluff"), "fix", models, *base],
            check=False,
            env=env,
            capture_output=True,
            cwd=project,
        )
    done = subprocess.run(  # noqa: S603
        [tool("sqlfluff"), "lint", models, *base, "--format", "json"],
        check=False,
        env=env,
        capture_output=True,
        text=True,
        cwd=project,
    )
    if "Skipped file" in done.stderr or not done.stdout.startswith("["):
        LOG.error(
            "%s: sqlfluff could not read every file\n%s",
            project.name,
            done.stderr[-2000:],
        )
        raise SystemExit(1)
    return [
        f"{Path(f['filepath']).name}:{v['start_line_no']} {v['code']} {v['description']}"
        for f in json.loads(done.stdout)
        for v in f["violations"]
    ]


def linted(project: Path, work: Path, env: dict[str, str], *, fix: bool) -> list[str]:
    """Lint one project, then remove its copy of the databases."""
    try:
        return lint(project, work, env, fix=fix)
    finally:
        shutil.rmtree(work / f"db_{project.name}", ignore_errors=True)


def changed_since(base: str) -> list[str] | None:
    """The projects with files changed since a commit; ``None`` for all of them.

    All of them when there is nothing to compare with, or when the shared macros or rules changed. Files that
    ``generate_projects.py`` writes (the model lists, build order, published lists and project settings) change
    whenever a model is added and hold no SQL, so they do not count: the SQL of a project is linted when its own
    files change.
    """
    changes = changes_since(base or None)
    if changes.base is None:
        return None
    files = [f for f in changes.files if Path(f).name not in GENERATED]
    hits = {dbt_plan.project_of(f, layout.build_order()) for f in files} - {None}
    return None if "*" in hits else sorted(str(h) for h in hits)


def main() -> int:
    """Lint the named projects, or all of them."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    parser = argparse.ArgumentParser(description=(__doc__ or "").splitlines()[0])
    parser.add_argument("projects", nargs="*")
    parser.add_argument("--fix", action="store_true")
    parser.add_argument(
        "--base", help="only the projects changed since this commit; empty lints all"
    )
    parser.add_argument(
        "-j",
        "--jobs",
        type=int,
        default=JOBS,
        help=f"projects linted at once (default {JOBS}: about a quarter of a 16-thread machine)",
    )
    args = parser.parse_args()
    wanted = args.projects or None
    if args.base is not None and not args.projects:
        wanted = changed_since(args.base)
        if wanted == []:
            LOG.info("No project changed since %s: nothing to lint.", args.base)
            return 0
    chosen = [p for p in layout.split_projects() if wanted is None or p.name in wanted]
    findings: list[str] = []
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
        work = Path(folder)
        env = prepare(work)
        # the build holds every model, so the personal columns nobody has classified show up here
        undecided = [
            c for db in work.glob("*.duckdb") for c in classification_check.check(db)
        ]
        if not list(work.glob("*.duckdb")):
            raise SystemExit("no database was built to check the classification on")
        for name in undecided:
            LOG.info("unclassified personal column: %s", name)
        # the sample-data project is switched off against the feed tables, so there is nothing to render
        todo = [
            p for p in chosen if p.name != "demo" and any((p / "models").rglob("*.sql"))
        ]
        with ThreadPoolExecutor(max_workers=max(1, args.jobs)) as pool:
            results = pool.map(lambda p: linted(p, work, env, fix=args.fix), todo)
            for project, found in zip(todo, results, strict=True):
                LOG.info("%-30s %d findings", project.name, len(found))
                findings += [f"{project.name}/{line}" for line in found]
    for line in findings[:SHOWN]:
        LOG.info("%s", line)
    counts = Counter(line.split(" ")[1] for line in findings)
    LOG.info(
        "%d findings in %d projects: %s",
        len(findings),
        len(chosen),
        dict(counts.most_common()),
    )
    LOG.info("%d personal-looking columns without a classification", len(undecided))
    return 1 if findings or undecided else 0


if __name__ == "__main__":
    raise SystemExit(main())
