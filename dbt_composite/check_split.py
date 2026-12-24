"""Show what splitting dbt_composite into one project per domain needs, and check the rules.

    python check_split.py            # plan: layers, the surface each project must publish, what is wrong
    python check_split.py --check    # same, and exit 1 if any rule is broken

Parses the project itself (every domain on, reports included) unless ``--manifest`` names one.
See docs/split-plan.md and split.py.
"""

from __future__ import annotations

import argparse
import logging
import sys
from collections import Counter
from pathlib import Path

import split
from run_scenarios import PROJECT, Run

LOG = logging.getLogger("check_split")
LIST_LIMIT = 6  # a project that reads more than this many others is shown as (many)


def parse() -> Path:
    """Parse the project with every domain and the reports on; return the manifest."""
    run = Run(split=True, demo_feeds=False, domains=None, reporting=True)
    if not run.dbt("parse", 1):
        raise SystemExit("dbt parse failed")
    return run.work / "target" / "manifest.json"


def report(manifest: Path) -> split.Findings:
    """Print the plan and return the findings."""
    nodes = split.load(manifest)
    found = split.reads(nodes)
    deps = split.graph(found)
    models = Counter(
        p
        for n in nodes.values()
        if n["resource_type"] == "model"
        and (p := split.project_of(n["original_file_path"]))
    )
    for p in models:
        deps.setdefault(p, set())
    findings = split.judge(nodes, PROJECT / split.MODELS)
    try:
        depth = split.layers(deps)
    except ValueError as exc:
        LOG.error("%s", exc)
        depth = {}
    surface = split.surface([r for r in found if not r.is_test])
    LOG.info("%d projects, %d models", len(models), sum(models.values()))
    for p in sorted(depth, key=lambda x: (depth[x], x)):
        LOG.info(
            "layer %d  %-28s %3d models  reads %-2d  publishes %2d  %s",
            depth[p],
            p,
            models.get(p, 0),
            len(deps[p]),
            len(surface.get(p, ())),
            ",".join(sorted(deps[p])) if len(deps[p]) < LIST_LIMIT else "(many)",
        )
    tests = [r for r in found if r.is_test]
    LOG.info(
        "model reads across projects: %d; tests across projects: %d",
        len(found) - len(tests),
        len(tests),
    )
    LOG.info(
        "to publish: %d models in total; to name in sources: %d reads",
        sum(len(v) for v in surface.values()),
        len(found) - len(tests),
    )
    for title, rows in (
        ("loops", findings.loops),
        ("reads of an unpublished model", findings.unpublished),
        ("published without an enforced contract", findings.uncontracted),
    ):
        LOG.info("%s: %d", title, len(rows))
        for row in rows[:5]:
            LOG.info("    %s", row)
    return findings


def main() -> int:
    """Print the plan; with ``--check`` fail when a rule is broken."""
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--manifest", type=Path)
    args = parser.parse_args()
    findings = report(args.manifest or parse())
    if args.check and findings.count():
        LOG.error("%d rule breaks", findings.count())
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
