"""Which dbt projects a change reaches, and which a failure holds up.

The models are separate projects that read each other's published tables. Given the files that changed, the
projects to build are those the files belong to and every project that reads one of them, directly or through
another. A failed project holds up the projects that read it and nothing else.

Pure functions on names and paths, so they can be tested without dbt: ``dbt_pipeline.py`` supplies the build
order and the reads from ``order.yml``.
"""

from __future__ import annotations

from collections.abc import Iterable
from pathlib import PurePosixPath

RESIDUAL = "composite"
PROJECTS_DIR = "composite_projects"
# Anything here can change every project, so everything is built.
SHARED_FOLDERS = ("composite_core", "dbt_scd2")
SHARED_FILES = {
    "dbt_project.yml",
    "profiles.yml",
    "packages.yml",
    "package-lock.yml",
    "requirements-dbt.txt",
    "dbt_pipeline.py",
    "dbt_plan.py",
}
# In dbt_composite only these hold dbt code (the project-wide tests and the feed-less leftovers).
RESIDUAL_FOLDERS = ("tests", "models", "seeds", "semantic_models")
CODE_SUFFIXES = {".sql", ".yml", ".yaml", ".csv", ".py"}
FEW_PARTS = 2  # solutions/<folder>/<file>: a file directly in a folder


def _in_projects_dir(parts: tuple[str, ...], projects: Iterable[str]) -> str | None:
    """A file under composite_projects: its project, or everything for the build order file."""
    if len(parts) > FEW_PARTS + 1 and parts[2] in set(projects):
        return parts[2]
    return "*" if parts[-1] == "order.yml" else None


def _in_residual(parts: tuple[str, ...]) -> str | None:
    """A file under dbt_composite: the project-wide tests, or everything for the shared settings."""
    if parts[-1] in SHARED_FILES:
        return "*"
    code = (
        parts[2] in RESIDUAL_FOLDERS and PurePosixPath(*parts).suffix in CODE_SUFFIXES
    )
    return RESIDUAL if code else None


def project_of(path: str, projects: Iterable[str]) -> str | None:
    """The project a changed file belongs to, ``"*"`` when it can change all of them, ``None`` when it changes none.

    Args:
        path: the file, relative to the codebase folder (``solutions/...`` or ``tools/...``).
        projects: the names of the split projects.
    """
    parts = PurePosixPath(path).parts
    if len(parts) < FEW_PARTS or parts[0] not in {"solutions", "tools"}:
        return None
    if parts[0] == "tools":
        return "*" if parts[-1] in SHARED_FILES else None
    if parts[1] in SHARED_FOLDERS:
        return "*"
    if parts[1] == PROJECTS_DIR:
        return _in_projects_dir(parts, projects)
    if parts[1] == "dbt_composite" and len(parts) > FEW_PARTS:
        return _in_residual(parts)
    return None


def downstream(start: Iterable[str], reads: dict[str, set[str]]) -> set[str]:
    """The projects that read any of ``start``, directly or through others, and ``start`` itself."""
    found = set(start)
    grew = True
    while grew:
        grew = False
        for project, needs in reads.items():
            if project not in found and needs & found:
                found.add(project)
                grew = True
    return found


def to_build(
    files: Iterable[str] | None, order: list[str], reads: dict[str, set[str]]
) -> list[str]:
    """The projects to build, in build order, for a set of changed files.

    Args:
        files: the changed files; ``None`` when there is nothing to compare with, which builds everything.
        order: the split projects in build order.
        reads: for each split project, the projects it reads.

    Returns:
        The names in order, the project-wide tests (``composite``) last; empty when nothing changed a project.
    """
    everything = [*order, RESIDUAL]
    if files is None:
        return everything
    hits = {hit for f in files if (hit := project_of(f, order)) is not None}
    if "*" in hits:
        return everything
    if not hits:
        return []
    affected = downstream(hits - {RESIDUAL}, reads) | {RESIDUAL}
    return [p for p in everything if p in affected]


def with_upstream(projects: Iterable[str], reads: dict[str, set[str]]) -> set[str]:
    """``projects`` and everything they read, directly or through others: what an empty database needs."""
    found = set(projects)
    waiting = list(found)
    while waiting:
        for needed in reads.get(waiting.pop(), set()) - found:
            found.add(needed)
            waiting.append(needed)
    return found


def held_up(failed: Iterable[str], reads: dict[str, set[str]]) -> set[str]:
    """The projects that cannot be built because a project they read failed (not the failed ones themselves)."""
    failed = set(failed)
    return downstream(failed, reads) - failed
