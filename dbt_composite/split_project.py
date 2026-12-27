"""Move domain folders out of dbt_composite into projects of their own.

    python split_project.py demo reference_data data_quality shared feeds     # move these
    python split_project.py --dry-run orders                                  # say what would change

For each project named, in one pass:

* ``models/<domain>`` becomes ``../composite_projects/<project>/models`` (``models/sectors/<s>`` becomes the
  project ``sectors_<s>``, ``models/sources.yml`` the project ``feeds``, the reference seeds join
  ``reference_data`` and the sample seeds ``demo``), moved with ``git mv`` so the history follows;
* every ``ref('x')`` of a model that now lives in another project becomes ``source('pub_<owner>', 'x')``;
  in the shared macros, which do not know their project, ``ref`` becomes ``pub()``, which decides when it renders;
* ``public.yml`` in each project lists the models other projects read.

Then run ``generate_projects.py``: it writes each project's ``dbt_project.yml`` and the source files. Run this
script once per layer, bottom first; a project can move once everything it reads has moved.
"""

from __future__ import annotations

import argparse
import logging
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(
    0,
    str(
        next(
            p / "tools"
            for p in Path(__file__).resolve().parents
            if (p / "tools").is_dir()
        )
    ),
)
import composite_layout as layout  # noqa: E402

LOG = logging.getLogger("split_project")
PUB = "pub_"
STATIC_REF = re.compile(r"""\bref\(\s*(['"])([A-Za-z0-9_]+)\1\s*\)""")
DYNAMIC_REF = re.compile(r"""\bref\(\s*([A-Za-z_][A-Za-z0-9_.\[\]]*)\s*\)""")
TEXT_SUFFIXES = {".sql", ".yml", ".yaml"}


def owners() -> dict[str, str]:
    """The project that owns each model and seed, from the files wherever they are now."""
    found: dict[str, str] = {}
    for path in layout.model_files("*.sql"):
        found[path.stem] = layout.project_of(path)
    for root in layout.seed_roots():
        for path in sorted(root.rglob("*.csv")) if root.exists() else []:
            reference = "reference" in path.relative_to(root).parts
            found[path.stem] = (
                layout.project_of(path)
                if root != layout.RESIDUAL / "seeds"
                else ("reference_data" if reference else "demo")
            )
    return found


def rewrite(text: str, mine: str | None, who: dict[str, str], moved: set[str]) -> str:
    """Point reads of another project's model at its source.

    Args:
        text: the file.
        mine: the project the file belongs to; ``None`` for the shared macros.
        who: which project owns each model.
        moved: the projects that now live in their own folders; only reads of these change.
    """
    if mine is None:
        out = STATIC_REF.sub(lambda m: f"pub('{m.group(2)}')", text)
        return DYNAMIC_REF.sub(lambda m: f"pub({m.group(1)})", out)

    def static(match: re.Match[str]) -> str:
        name = match.group(2)
        owner = who.get(name)
        if owner is None or owner == mine or owner not in moved:
            return match.group(0)
        return f"source('{PUB}{owner}', '{name}')"

    out = STATIC_REF.sub(static, text)
    # In a yml flow mapping a comma ends the value, so a source() read there has to be quoted.
    return re.sub(r"""(\bto:\s*)(source\('[^']*',\s*'[^']*'\))""", r'\1"\2"', out)


def git(*args: str) -> None:
    """Run git in the repository."""
    subprocess.run(["git", "-C", str(HERE), *args], check=True)  # noqa: S603, S607


def plan_moves(projects: list[str]) -> list[tuple[Path, Path]]:
    """What moves where: (from, to) for each folder or file."""
    moves: list[tuple[Path, Path]] = []
    for project in projects:
        target = layout.PROJECTS / project
        if project == layout.FEEDS_PROJECT:
            moves.append(
                (layout.RESIDUAL / "models/sources.yml", target / "models/sources.yml")
            )
        elif project.startswith(f"{layout.SECTORS}_"):
            sector = project.removeprefix(f"{layout.SECTORS}_")
            moves.append(
                (layout.RESIDUAL / "models/sectors" / sector, target / "models")
            )
        else:
            moves.append((layout.RESIDUAL / "models" / project, target / "models"))
        if project == "reference_data":
            moves.append((layout.RESIDUAL / "seeds/reference", target / "seeds"))
        if project == "demo":
            moves += [
                (seed, target / "seeds" / seed.name)
                for seed in sorted((layout.RESIDUAL / "seeds").glob("*"))
                if seed.is_file()
            ]
    return moves


def files_to_rewrite(core: Path) -> list[tuple[Path, str | None]]:
    """Every text file that can read a model, with the project it belongs to."""
    found: list[tuple[Path, str | None]] = []
    for root in layout.model_roots():
        found += [
            (path, layout.project_of(path))
            for path in (sorted(root.rglob("*")) if root.exists() else [])
            if path.suffix in TEXT_SUFFIXES and path.name != "sources.yml"
        ]
    found += [
        (path, layout.RESIDUAL_NAME)
        for path in sorted((layout.RESIDUAL / "tests").rglob("*.sql"))
    ]
    found += [(p, None) for p in sorted(core.rglob("*.sql")) if p.name != "pub.sql"]
    return found


SWITCH = {
    "shared": "customer"
}  # the name a project's switch goes by in `domains`, where it is not its own
READ_SOURCE = re.compile(r"source\('pub_(\w+)'")


def gate_singular_tests() -> int:
    """Give each singular test that reads other projects a switch, so it goes off with them.

    A test of a model that is switched off used to drop out by itself; one that reads a published table
    cannot know, so it says which projects it needs: ``config(enabled=projects_on('customer'))``.
    """
    changed = 0
    for path in sorted((layout.RESIDUAL / "tests").glob("*.sql")):
        text = path.read_text("utf-8")
        names = sorted(
            {SWITCH.get(p, p) for p in READ_SOURCE.findall(text)}
            - {"demo", "data_quality", "feeds"}
        )
        if (
            not names
            or "projects_on(" in text
            or re.search(r"config\([^)]*enabled=", text)
        ):
            continue
        gate = "enabled=projects_on(" + ", ".join(f"'{n}'" for n in names) + ")"
        if "config(" in text:
            text = re.sub(r"config\(", f"config({gate}, ", text, count=1)
        else:
            text = "{{ config(" + gate + ") }}\n\n" + text
        path.write_text(text, "utf-8")
        changed += 1
    return changed


def main() -> int:
    """Move the named projects and rewrite what reads them."""
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("projects", nargs="+")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    before = owners()
    moves = plan_moves(args.projects)
    for source, target in moves:
        if not source.exists() and target.exists():
            LOG.info("already moved: %s", target.relative_to(layout.SOLUTIONS))
            continue
        if not source.exists():
            raise SystemExit(f"{source} does not exist")
        LOG.info(
            "move %s -> %s",
            source.relative_to(layout.SOLUTIONS),
            target.relative_to(layout.SOLUTIONS),
        )
        if not args.dry_run:
            target.parent.mkdir(parents=True, exist_ok=True)
            git("mv", str(source), str(target))
    if args.dry_run:
        return 0
    who = owners()
    moved = {p.name for p in layout.split_projects()} | set(args.projects)
    for name, owner in before.items():
        if who.get(name) != owner and owner not in args.projects:
            LOG.warning("%s changed owner from %s to %s", name, owner, who.get(name))
    changed = 0
    for path, mine in files_to_rewrite(layout.SOLUTIONS / "composite_core/macros"):
        text = path.read_text("utf-8")
        new = rewrite(text, mine, who, moved)
        if new != text:
            path.write_text(new, "utf-8")
            changed += 1
    LOG.info("%d singular tests gated", gate_singular_tests())
    LOG.info("%d files rewritten; now run generate_projects.py", changed)
    return 0


if __name__ == "__main__":
    sys.exit(main())
