"""Where the composite models live, now that they are split into projects.

``dbt_composite`` is the project that still holds what has not been split off, and the
tooling and documents for all of it. Each project that has been split off is a folder under
``composite_projects``. Anything that reads the models, seeds or feeds asks here, so it keeps
working as more projects move.
"""

from __future__ import annotations

import json
import re
from collections.abc import Iterator
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
FOLDERS = ("composite_core", "dbt_scd2", "dbt_composite", "composite_projects")


def solutions_folder(root: Path) -> Path:
    """The folder that holds the model folders.

    The private codebase keeps them under ``solutions/``. The public repository
    keeps them at its root, so the same scripts work in both.

    Args:
        root: the folder that holds ``tools/``.

    Returns:
        ``root / "solutions"`` when it holds the models, otherwise ``root``.
    """
    below = root / "solutions"
    return below if (below / "dbt_composite").is_dir() else root


SOLUTIONS = solutions_folder(ROOT)
RESIDUAL = SOLUTIONS / "dbt_composite"
PROJECTS = SOLUTIONS / "composite_projects"
RESIDUAL_NAME = "composite"
FEEDS_PROJECT = "feeds"
SECTORS = "sectors"
PARTS_IN_A_DOMAIN_FILE = 3  # models, <domain>, file
PARTS_IN_A_SECTOR_FILE = 4  # models, sectors, <sector>, file


def split_projects() -> list[Path]:
    """The folders of the projects that have been split off, by name."""
    return sorted(
        p
        for p in PROJECTS.glob("*")
        if (p / "models").is_dir() or (p / "seeds").is_dir()
    )


def model_roots() -> list[Path]:
    """Every folder that holds models: the residual project's, then each split project's."""
    return [RESIDUAL / "models", *(p / "models" for p in split_projects())]


def seed_roots() -> list[Path]:
    """Every folder that holds seeds."""
    return [RESIDUAL / "seeds", *(p / "seeds" for p in split_projects())]


def model_files(pattern: str = "*.sql") -> Iterator[Path]:
    """Every model (or other) file matching a pattern, across all projects."""
    for root in model_roots():
        if root.exists():
            yield from sorted(root.rglob(pattern))


def project_models(name: str) -> Path:
    """The folder that holds one project's models, wherever the project lives."""
    if (PROJECTS / name / "models").is_dir():
        return PROJECTS / name / "models"
    if name.startswith(f"{SECTORS}_"):
        return RESIDUAL / "models" / SECTORS / name.removeprefix(f"{SECTORS}_")
    return RESIDUAL / "models" / name


OPS_AREAS = {"metadata", "data_quality", RESIDUAL_NAME}
STAGING_PREFIXES = ("stg_", "ods_", "demo_")


def schema_of(area: str, name: str, report_folder: str = "") -> str:
    """The Snowflake schema a model or seed lands in, as ``composite_core/macros/schemas.sql`` puts it.

    Args:
        area: the project that owns it.
        name: the model's name.
        report_folder: for a report, the folder under the reporting project's models.
    """
    if area in OPS_AREAS:
        return "OPS"
    if area == "reporting":
        return f"{report_folder.upper()}_RPT"
    if name.startswith(STAGING_PREFIXES):
        return f"{area.upper()}_STG"
    return area.upper()


def schemas() -> dict[str, str]:
    """Every model and seed by name, with the Snowflake schema it lands in."""
    found: dict[str, str] = {}
    for path in model_files("*.sql"):
        area = project_of(path)
        folder = path.parent.name if area == "reporting" else ""
        found[path.stem] = schema_of(area, path.stem, folder)
    for root in seed_roots():
        for path in sorted(root.rglob("*.csv")) if root.exists() else []:
            found[path.stem] = schema_of(project_of(path), path.stem)
    return found


PERSON_KEYS = (
    "owner",
    "approved_by",
    "created_by",
    "changed_by",
)  # all point at dim_employee


# how a fact's SQL declares which dimension a key belongs to
DECLARED_KEY = re.compile(r"'column':\s*'(\w+)',\s*'model':\s*'(dim_\w+)'")


def _dimension_for(key: str, dims: set[str], area: str) -> str | None:
    """The dimension an undeclared key points at: the longest ending of its name that one is called.

    A domain's own version (``dim_ad_account__marketing`` in marketing) comes before the plain name.
    """
    if key.endswith(PERSON_KEYS):
        return "dim_employee"
    parts = key.split("_")
    for start in range(len(parts)):
        name = "dim_" + "_".join(parts[start:])
        for found in (f"{name}__{area}", name):
            if found in dims:
                return found
    return None


def _dimensions_used(sql: str, dims: set[str], area: str) -> set[str]:
    """The dimensions one fact or bridge keys to: what it declares, else what its key names say."""
    declared = dict(DECLARED_KEY.findall(sql))
    keys = set(re.findall(r"\b([a-z0-9_]+)_key\b", sql.lower()))
    undeclared = {k for k in keys if f"{k}_key" not in declared}
    guessed = {_dimension_for(k, dims, area) for k in undeclared}
    return {d for d in declared.values() if d in dims} | {d for d in guessed if d}


def conformed_dimensions() -> list[tuple[str, str, str]]:
    """``(domain schema, dimension, owning schema)``: what each domain's facts use and another schema holds.

    A domain's schema gets a view of each, so its facts are never there without their dimensions. A dimension
    is used when a fact or bridge declares it, or has a key named after it.
    """
    where = schemas()
    dims = {name for name in where if name.startswith("dim_")}
    used: dict[str, set[str]] = {}
    for path in model_files("*.sql"):
        area = project_of(path)
        if not path.stem.startswith(("fact_", "bridge_")) or area in OPS_AREAS | {
            "demo"
        }:
            continue
        found = _dimensions_used(path.read_text("utf-8"), dims, area)
        used.setdefault(area, set()).update(found)
    return sorted(
        (area.upper(), dim, where[dim])
        for area, names in used.items()
        for dim in names
        if where[dim] != area.upper()
    )


def feeds_file() -> Path:
    """The file that declares every feed table: the contract the integration layer meets."""
    split = PROJECTS / FEEDS_PROJECT / "models" / "sources.yml"
    return split if split.exists() else RESIDUAL / "models" / "sources.yml"


def project_of(path: Path) -> str:
    """The project a file belongs to; a sector extension is a project of its own."""
    path = path.resolve()
    if PROJECTS in path.parents:
        return path.relative_to(PROJECTS).parts[0]
    parts = path.relative_to(RESIDUAL).parts
    if parts[0] != "models" or len(parts) < PARTS_IN_A_DOMAIN_FILE:
        return RESIDUAL_NAME
    if parts[1] == SECTORS and len(parts) >= PARTS_IN_A_SECTOR_FILE:
        return f"{SECTORS}_{parts[2]}"
    return parts[1]


def build_order() -> list[str]:
    """The split projects in the order they must be built, from ``order.yml`` (written by generate_projects.py)."""
    path = PROJECTS / "order.yml"
    if not path.exists():
        return []
    return list(yaml.safe_load(path.read_text("utf-8"))["order"])


def composed_nodes(work: Path) -> dict[str, dict]:
    """The nodes of every project's manifest in one dictionary, as if it were still one project.

    Each project's last ``parse`` (or other command that writes a manifest) is read from ``target`` for the
    residual project and ``target_<project>`` for the rest. A node's file path is given as it was before the
    split (``models/<project>/...``), and a dependency on a published source is pointed at the model behind it, so
    code that walks the graph does not have to know about projects.
    """
    nodes: dict[str, dict] = {}
    for manifest in sorted(work.glob("target*/manifest.json")):
        folder = manifest.parent.name
        project = (
            RESIDUAL_NAME if folder == "target" else folder.removeprefix("target_")
        )
        for key, node in json.loads(manifest.read_text("utf-8"))["nodes"].items():
            if project != RESIDUAL_NAME and node.get("original_file_path"):
                home = (
                    f"{SECTORS}/{project.removeprefix(f'{SECTORS}_')}"
                    if project.startswith(f"{SECTORS}_")
                    else project
                )
                node["original_file_path"] = f"models/{home}/" + node[
                    "original_file_path"
                ].removeprefix("models/")
            node["project"] = project
            nodes[key] = node
    by_name = {
        n["name"]: key
        for key, n in nodes.items()
        if n["resource_type"] in {"model", "seed"}
    }
    for node in nodes.values():
        deps = node.get("depends_on", {}).get("nodes", [])
        node["depends_on"] = {
            **node.get("depends_on", {}),
            "nodes": [
                by_name.get(d.rsplit(".", 1)[-1], d)
                if ".pub_" in d and d.startswith("source.")
                else d
                for d in deps
            ],
        }
    return nodes


def composed_sources(work: Path) -> dict[str, dict]:
    """The feed sources of every project's manifest in one dictionary, keyed ``<source>.<table>``.

    The sources that publish another project's tables (``pub_*``) are left out.
    """
    found: dict[str, dict] = {}
    for manifest in sorted(work.glob("target*/manifest.json")):
        for source in json.loads(manifest.read_text("utf-8"))["sources"].values():
            if not source["source_name"].startswith("pub_"):
                found.setdefault(f"{source['source_name']}.{source['name']}", source)
    return found


def project_reads() -> dict[str, set[str]]:
    """For each split project, the projects whose models or seeds it reads, from ``order.yml``."""
    path = PROJECTS / "order.yml"
    if not path.exists():
        return {}
    reads = yaml.safe_load(path.read_text("utf-8")).get("reads", {})
    return {name: set(needs) for name, needs in reads.items()}


def canonical(path: str) -> str:
    """Name a file as the private codebase does, with ``solutions/`` in front.

    ``dbt_plan`` works out what a change reaches from these names. In the
    public layout the model folders are at the root, so the prefix is added.

    Args:
        path: a file path relative to the folder that holds ``tools/``.

    Returns:
        The path as it would be named in the private codebase.
    """
    if SOLUTIONS == ROOT and path.split("/", 1)[0] in FOLDERS:
        return f"solutions/{path}"
    return path
