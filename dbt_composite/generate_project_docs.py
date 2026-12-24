"""Write a README.md for every dbt project in ``composite_projects/``.

Each README says what the project is for (``docs/projects.yml``, written by hand), then lists what
is in it, read from the models and their yml: each model with its kind, key or grain and what it
reads, which projects it depends on and which depend on it, and where to read more. Run::

    python generate_project_docs.py
"""

from __future__ import annotations

import logging
import sys
from pathlib import Path

import generate_docs as docs
import yaml

LOG = logging.getLogger("generate_project_docs")
layout = docs.layout
NOTES = docs.DOCS / "projects.yml"
SENTENCE_END = ". "
READS_SHOWN = 6
LISTED_KINDS = {"Fact", "Dimension", "Table", "History table", "Bridge"}


def load_notes() -> dict[str, dict]:
    """What each project is for, from ``docs/projects.yml``."""
    return yaml.safe_load(NOTES.read_text("utf-8")) or {}


def first_sentence(text: str) -> str:
    """The first sentence of a description."""
    head = " ".join(text.split()).split(SENTENCE_END)[0]
    return head.rstrip(".") + "."


def descriptions(root: Path) -> dict[str, tuple[str, int]]:
    """``{model: (description, number of columns documented)}`` from a project's yml."""
    found: dict[str, tuple[str, int]] = {}
    for path in sorted((root / "models").rglob("*.yml")):
        spec = yaml.safe_load(path.read_text("utf-8")) or {}
        for model in spec.get("models") or []:
            found[model["name"]] = (
                model.get("description", ""),
                len(model.get("columns") or []),
            )
    return found


def owners() -> dict[str, str]:
    """The project each model belongs to."""
    found: dict[str, str] = {}
    for root in sorted(p for p in layout.PROJECTS.iterdir() if p.is_dir()):
        for path in (root / "models").rglob("*.sql"):
            found[path.stem] = root.name
    return found


def key_text(model: docs.Model) -> str:
    """The grain of a fact or business key of a dimension."""
    if not model.ids:
        return ""
    label = "grain" if model.kind == "Fact" else "key"
    return f"{label}: {', '.join(model.ids)}"


def reads_text(model: docs.Model) -> str:
    """The models this one reads, cut when long."""
    linked = [link["model"] for link in model.links if link.get("model")]
    names = sorted({*model.refs, *linked} - {model.name})
    shown = ", ".join(f"`{n}`" for n in names[:READS_SHOWN])
    return shown + (" ..." if len(names) > READS_SHOWN else "")


def cell(text: str) -> str:
    """Text safe inside a table cell."""
    return text.replace("|", "\\|").replace("\n", " ")


def model_table(
    root: Path, described: dict[str, tuple[str, int]]
) -> tuple[list[str], int]:
    """The table of the project's own models, and how many staging views it has."""
    rows = [
        "| Model | Kind | What it holds | Key or grain | Reads |",
        "| --- | --- | --- | --- | --- |",
    ]
    staging = 0
    for path in sorted((root / "models").rglob("*.sql")):
        model = docs.Model(path)
        if model.kind == "Staging view":
            staging += 1
            continue
        text = first_sentence(described.get(model.name, ("", 0))[0] or model.comment)
        rows.append(
            f"| `{model.name}` | {model.kind} | {cell(text)} | {cell(key_text(model))} | {reads_text(model)} |"
        )
    return rows, staging


def page_link(project: str) -> str:
    """The generated model page for a project, when there is one."""
    for name in (project, project.removeprefix("sectors_")):
        if (docs.DOCS / "models" / f"{name}.md").exists():
            return f"../../dbt_composite/docs/models/{name}.md"
    return ""


def readme(
    project: str,
    note: dict,
    order: dict,
    described: dict[str, tuple[str, int]],
) -> list[str]:
    """The README for one project."""
    root = layout.PROJECTS / project
    models = sorted((root / "models").rglob("*.sql"))
    position = order["order"].index(project) + 1
    reads = order["reads"].get(project, [])
    used_by = sorted(p for p, r in order["reads"].items() if project in r)
    page = [
        f"# {project}",
        "",
        note["purpose"],
        "",
        f"**How it is used.** {note['use']}",
        "",
        "## At a glance",
        "",
        f"- **Models:** {len(models)} SQL files, {sum(1 for m in described.values() if m[1])} with their columns described",
        f"- **Build order:** {position} of {len(order['order'])}, after the projects it reads",
        f"- **Reads from:** {', '.join(f'`{r}`' for r in reads) or 'nothing outside the feeds'}",
        f"- **Read by:** {', '.join(f'`{u}`' for u in used_by) or 'no other project'}",
        "",
    ]
    if project == "reporting":
        page += [
            "## Reports",
            "",
            "The 176 reports are listed, with their purpose, grain and every column defined, in the "
            "[report catalogue](../../dbt_composite/docs/reports/README.md). Each report is a SQL file under "
            "`models/<area>/` with its description and columns in the area's yml file, which `generate_report_docs.py` writes "
            "from the SQL and `docs/report_notes.yml`.",
            "",
        ]
    elif not models:
        page += [
            "## What is here",
            "",
            "This project has no models: `models/sources.yml` declares the feeds. See the "
            "[feed contract](../../dbt_composite/docs/feed-contract.md).",
            "",
        ]
    else:
        table, staging = model_table(root, described)
        page += ["## Models", ""] + table + [""]
        if staging:
            page += [
                f"{staging} staging views (`stg_*`) read the feeds and give the models above clean, typed input; "
                "they are not listed.",
                "",
            ]
    link = page_link(project)
    page += [
        "## Build and test",
        "",
        "From `solutions/dbt_composite`, with the dbt environment active and the Snowflake connection variables set (see operations):",
        "",
        "```bash",
        f"dbt build --project-dir ../composite_projects/{project} --profiles-dir .",
        "```",
        "",
        "The whole platform is built in dependency order by `python tools/dbt_pipeline.py deploy`; "
        "see [operations](../../dbt_composite/docs/operations.md) for the options and the variables.",
        "",
        "## Read more",
        "",
        "- [Definitions](../../dbt_composite/docs/definitions.md): what each figure means and what checks it",
        "- [Architecture](../../dbt_composite/docs/architecture.md): how keys, links and history work",
        "- [Glossary](../../dbt_composite/docs/glossary-business.md): business terms",
    ]
    if link:
        page.append(f"- [Every column of every model in this project]({link})")
    page += [
        "- [Data dictionary](../../dbt_composite/docs/dictionary/README.md): types, roles and descriptions as CSV",
        "",
        "Generated by `generate_project_docs.py` from `docs/projects.yml` and the models. Edit those, not this file.",
        "",
    ]
    return page


def render() -> dict[Path, str]:
    """The text of every project README, without writing any.

    Returns:
        The README path of each project and its text.

    Raises:
        LookupError: when a project has no entry in ``projects.yml``.
    """
    notes = load_notes()
    order = yaml.safe_load((layout.PROJECTS / "order.yml").read_text("utf-8"))
    roots = sorted(
        p.name for p in layout.PROJECTS.iterdir() if (p / "dbt_project.yml").exists()
    )
    missing = [p for p in roots if p not in notes]
    if missing:
        raise LookupError(f"no entry in {NOTES.name} for: {', '.join(missing)}")
    found = {}
    for project in roots:
        root = layout.PROJECTS / project
        text = "\n".join(readme(project, notes[project], order, descriptions(root)))
        found[root / "README.md"] = text.rstrip() + "\n"
    return found


def main() -> int:
    """Write every project's README."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    try:
        found = render()
    except LookupError as error:
        LOG.error("%s", error)
        return 1
    for path, text in found.items():
        path.write_text(text, encoding="utf-8", newline="\n")
    LOG.info("%d project READMEs written", len(found))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
