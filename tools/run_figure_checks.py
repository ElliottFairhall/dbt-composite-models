"""Run every hand-worked figure check, several at a time.

    python tools/run_figure_checks.py                # all of them, four at once
    python tools/run_figure_checks.py -j 2           # two at once
    python tools/run_figure_checks.py orders sales   # only those whose name contains a word

Each ``dbt_composite/run_*check.py`` builds the models on DuckDB from cases written by hand and compares
the reports with figures worked out on paper. A new script is found by its name, so nothing is listed here. The
reporting check is left out because ``dbt_pipeline.py check`` already runs it. Exit status 1 when any check fails.
"""

from __future__ import annotations

import argparse
import logging
import shutil
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import composite_layout as layout

LOG = logging.getLogger("figure_checks")
FOLDER = layout.RESIDUAL
ALREADY_RUN = {"run_reporting_check.py"}  # part of dbt_pipeline.py check
NEEDS_ACCOUNT = {"run_trial_check.py"}  # reads the models built on the trial account
TAIL = 25  # lines of a failing check's output shown
LIMIT = 3600  # seconds one check may take


def find(words: list[str], *, trial: bool = False) -> list[Path]:
    """The check scripts, longest first so the slow ones start early.

    Args:
        words: keep only scripts whose name contains one of these; empty keeps all.
        trial: include the check that needs a Snowflake connection called ``trial``.

    Returns:
        The paths of the scripts to run.
    """
    scripts = [
        p
        for p in sorted(FOLDER.glob("run_*check.py"))
        if p.name not in ALREADY_RUN
        and (trial or p.name not in NEEDS_ACCOUNT)
        and (not words or any(w in p.name for w in words))
    ]
    return sorted(scripts, key=lambda p: -p.stat().st_size)


def install_packages() -> None:
    """Install the dbt packages once, before the checks start, so parallel scripts do not each try.

    A fresh clone has none; the checks cannot build a model without ``dbt_utils``.
    """
    if (FOLDER / "dbt_packages" / "dbt_utils").exists():
        return
    LOG.info("Installing the dbt packages")
    dbt = shutil.which("dbt", path=str(Path(sys.executable).parent)) or "dbt"
    done = subprocess.run(  # noqa: S603
        [dbt, "deps", "--project-dir", str(FOLDER), "--profiles-dir", str(FOLDER)],
        check=False,
        capture_output=True,
        text=True,
    )
    if done.returncode:
        LOG.error(done.stdout[-2000:] + done.stderr[-2000:])
        raise SystemExit("dbt deps failed: no check can run without the packages")


def run_one(script: Path) -> tuple[str, bool, float, str]:
    """Run one script and return its name, whether it passed, seconds taken and its output."""
    started = time.monotonic()
    try:
        done = subprocess.run(  # noqa: S603
            [sys.executable, script.name],
            cwd=FOLDER,
            check=False,
            capture_output=True,
            text=True,
            timeout=LIMIT,
        )
        passed, output = done.returncode == 0, done.stdout + done.stderr
    except subprocess.TimeoutExpired:
        passed, output = False, f"stopped after {LIMIT} seconds"
    return script.name, passed, time.monotonic() - started, output


def main() -> int:
    """Run the checks and report which failed."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    parser = argparse.ArgumentParser(description=(__doc__ or "").splitlines()[0])
    parser.add_argument(
        "words", nargs="*", help="only scripts whose name has one of these"
    )
    parser.add_argument(
        "--trial",
        action="store_true",
        help="also run the check that reads the trial account (needs the connection)",
    )
    parser.add_argument("-j", "--jobs", type=int, default=4, help="checks at once")
    args = parser.parse_args()
    scripts = find(args.words, trial=args.trial)
    if not scripts:
        LOG.error("no check script matches")
        return 1
    install_packages()
    failed: list[str] = []
    started = time.monotonic()
    with ThreadPoolExecutor(max_workers=max(1, args.jobs)) as pool:
        for name, passed, seconds, output in pool.map(run_one, scripts):
            LOG.info("%-5s %6.0fs  %s", "ok" if passed else "FAIL", seconds, name)
            if not passed:
                failed.append(name)
                LOG.info("\n".join(output.splitlines()[-TAIL:]))
    LOG.info(
        "%d of %d checks passed in %.0f minutes",
        len(scripts) - len(failed),
        len(scripts),
        (time.monotonic() - started) / 60,
    )
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
