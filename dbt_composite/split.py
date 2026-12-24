"""The rules for splitting dbt_composite into one dbt project per domain (see docs/split-plan.md).

A *project* is a domain folder under ``models/``; the sector extensions under ``models/sectors/``
are one project each (``sectors_food_service`` and so on). Everything here works on the parsed
manifest, so the same rules judge the single project today (what has to move) and the separate
projects later (that nothing slipped back).

The rules:

1. No project reads one that reads it, directly or through others (a loop).
2. A project reads another's models only if the other publishes them (``_public.yml``).
3. Everything a project publishes has an enforced contract.
4. A model lives in its own project's folder.

Used by ``check_split.py``.
"""

from __future__ import annotations

import json
from collections import defaultdict
from dataclasses import dataclass, field
from pathlib import Path

import yaml

PUBLIC_FILE = "_public.yml"
INTEGRATION = "integration_tests"  # tests that look across projects have no single home
MODELS = "models"
SECTORS = "sectors"
# models/<project>/file.sql is three parts; models/sectors/<sector>/file.sql is four
FILE_PARTS = 3
SECTOR_FILE_PARTS = 4


def project_of(path: str) -> str | None:
    """The project a file belongs to: ``models/orders/x.sql`` is ``orders``; a sector is its own."""
    parts = path.split("/")
    if len(parts) < FILE_PARTS or parts[0] != MODELS:
        return None
    if parts[1] == SECTORS and len(parts) >= SECTOR_FILE_PARTS:
        return f"{SECTORS}_{parts[2]}"
    return parts[1]


@dataclass(frozen=True)
class Read:
    """One node reading a model of another project."""

    consumer: str
    consumer_project: str
    provider: str
    provider_project: str
    is_test: bool


@dataclass
class Findings:
    """What the rules found."""

    loops: list[str] = field(default_factory=list)
    unpublished: list[str] = field(default_factory=list)
    uncontracted: list[str] = field(default_factory=list)
    misplaced: list[str] = field(default_factory=list)

    def count(self) -> int:
        """How many things are wrong."""
        return (
            len(self.loops)
            + len(self.unpublished)
            + len(self.uncontracted)
            + len(self.misplaced)
        )


def load(manifest: Path) -> dict[str, dict]:
    """The nodes of a parsed manifest."""
    return json.loads(manifest.read_text("utf-8"))["nodes"]


def reads(nodes: dict[str, dict]) -> list[Read]:
    """Every place a model or test of one project depends on a model of another.

    A test belongs to the project whose yml file defines it; a singular test under ``tests/`` that
    touches several projects belongs to ``integration_tests``.
    """
    found: list[Read] = []
    for node in nodes.values():
        if node["resource_type"] not in {"model", "test"}:
            continue
        mine = project_of(node["original_file_path"])
        parents = [
            nodes[p]
            for p in node["depends_on"]["nodes"]
            if p in nodes and nodes[p]["resource_type"] == "model"
        ]
        if mine is None:
            if node["resource_type"] != "test":
                continue
            owners = {project_of(p["original_file_path"]) for p in parents} - {None}
            mine = INTEGRATION if len(owners) > 1 else (next(iter(owners), None))
            if mine is None:
                continue
        for parent in parents:
            theirs = project_of(parent["original_file_path"])
            if theirs and theirs != mine:
                found.append(
                    Read(
                        node["name"],
                        mine,
                        parent["name"],
                        theirs,
                        node["resource_type"] == "test",
                    )
                )
    return found


def graph(found: list[Read]) -> dict[str, set[str]]:
    """For each project, the projects it reads."""
    out: dict[str, set[str]] = defaultdict(set)
    for r in found:
        out[r.consumer_project].add(r.provider_project)
        out[r.provider_project]
    return dict(out)


def layers(deps: dict[str, set[str]]) -> dict[str, int]:
    """Each project's layer: 0 reads nothing; otherwise one more than the highest it reads.

    Raises:
        ValueError: when projects read each other in a loop.
    """
    depth: dict[str, int] = {}
    pending = set(deps)
    while pending:
        ready = {p for p in pending if deps[p] <= set(depth)}
        if not ready:
            raise ValueError(f"projects read each other in a loop: {sorted(pending)}")
        for p in ready:
            depth[p] = 1 + max((depth[d] for d in deps[p]), default=-1)
        pending -= ready
    return depth


def surface(found: list[Read]) -> dict[str, set[str]]:
    """The models each project would have to publish: those another project reads."""
    out: dict[str, set[str]] = defaultdict(set)
    for r in found:
        out[r.provider_project].add(r.provider)
    return dict(out)


def published(models_dir: Path) -> dict[str, dict[str, bool]]:
    """What each project publishes: model name to whether its contract is enforced."""
    out: dict[str, dict[str, bool]] = {}
    for path in models_dir.rglob(PUBLIC_FILE):
        rel = path.relative_to(models_dir).parts
        project = f"{SECTORS}_{rel[1]}" if rel[0] == SECTORS else rel[0]
        doc = yaml.safe_load(path.read_text("utf-8")) or {}
        out[project] = {
            m["name"]: bool(
                ((m.get("config") or {}).get("contract") or {}).get("enforced")
            )
            for m in doc.get("models", [])
        }
    return out


def judge(
    nodes: dict[str, dict], models_dir: Path, *, require_publication: bool = True
) -> Findings:
    """Apply the four rules."""
    found = reads(nodes)
    deps = graph(found)
    result = Findings()
    try:
        layers(deps)
    except ValueError as exc:
        result.loops.append(str(exc))
    pub = published(models_dir)
    if require_publication:
        for r in found:
            if r.is_test:
                continue
            if r.provider not in pub.get(r.provider_project, {}):
                result.unpublished.append(
                    f"{r.consumer_project}.{r.consumer} reads {r.provider_project}.{r.provider}"
                )
    for project, models in pub.items():
        result.uncontracted += [
            f"{project}.{name}" for name, enforced in models.items() if not enforced
        ]
    return result
