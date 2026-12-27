"""Write the model reference in docs/ from the model SQL, the feeds and the rules.

The hand-written guides in docs/ explain how the pieces fit. This script writes the part that
must never drift from the code: one section per dimension and fact (kind, feed, key, links,
columns, rules, who reads it), the reports and semantic models that read them, and an index::

    python generate_docs.py

It reads files only and needs PyYAML. Run it after changing a model, then commit docs/.
"""

from __future__ import annotations

import ast
import collections
import datetime
import logging
import re
import subprocess
import sys
from pathlib import Path

import yaml

LOG = logging.getLogger("generate_docs")
PROJECT = Path(__file__).resolve().parent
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
import uk_spelling  # noqa: E402

MODELS = (
    PROJECT / "models"
)  # the residual project; layout.model_files covers all of them
DOCS = PROJECT / "docs"
SKIPPED_FOLDERS = {"reporting", "demo"}
KINDS = {
    "fact_model": "Fact",
    "type1_dimension": "Type 1 dimension",
    "history_dimension": "Type 2 dimension",
}
KIND_TEXT = {
    "Fact": "one row per grain, merged on its key",
    "Type 1 dimension": "one current row per record, overwritten when the record changes",
    "Type 2 dimension": "one row per version, so facts find the version in force at event time",
    "Table": "built by its own SQL, not from one of the three shapes",
    "History table": "every version of each record, kept by the SCD2 materialisation; never rebuilt",
    "Staging view": "the feed with its column names and types fixed, before history is kept",
}
INDEX_PREVIEW = 4


def balanced(text: str, start: int) -> str:
    """The bracketed text starting at ``start`` (a ``[``), brackets included."""
    depth, quote = 0, ""
    for i in range(start, len(text)):
        ch = text[i]
        if quote:
            quote = "" if ch == quote else quote
        elif ch in "'\"":
            quote = ch
        elif ch in "[(":
            depth += 1
        elif ch in "])":
            depth -= 1
            if depth == 0:
                return text[start : i + 1]
    return ""


def argument(text: str, name: str) -> list | None:
    """Parse the ``name=[...]`` argument of a macro call into Python values."""
    found = re.search(rf"\b{name}=\[", text)
    if not found:
        return None
    block = balanced(text, found.end() - 1)
    block = re.sub(r"\btrue\b", "True", block)
    block = re.sub(r"\bfalse\b", "False", block)
    try:
        return list(ast.literal_eval(block))
    except (ValueError, SyntaxError):
        return [(n, "") for n in re.findall(r"^\s*\('(\w+)',", block, re.M)]


def positional(text: str) -> tuple[str, tuple[str, str], str, list[str]] | None:
    """The macro, feed, key and id columns of a model that uses a standard shape."""
    pattern = (
        r"(fact_model|type1_dimension|history_dimension)\(\s*"
        r"(?:ref\('\w+'\),\s*)?feed\('(\w+)', '(\w+)'\),\s*'(\w+)',\s*(\[[^\]]*\])"
    )
    found = re.search(pattern, text)
    if not found:
        return None
    return (
        found.group(1),
        (found.group(2), found.group(3)),
        found.group(4),
        ast.literal_eval(found.group(5)),
    )


def title(name: str) -> str:
    """A readable name: ``fact_order_return`` becomes ``order return``."""
    words = re.sub(r"__.*", "", name).split("_", 1)[-1].replace("_", " ")
    return uk_spelling.fix_text(words)


def folder_of(path: Path) -> str:
    """The folder a model is grouped under: its own, or its project's when it sits in a project's ``models``."""
    if path.parent.name != "models":
        return path.parent.name
    return layout.project_of(path).removeprefix("sectors_")


def parts_of(path: Path) -> tuple[str, ...]:
    """The project and the folders below it, as the path read before the projects were split."""
    for root in layout.model_roots():
        if root in path.parents:
            rest = path.relative_to(root).parts
            return rest if root == MODELS else (layout.project_of(path), *rest)
    return path.parts


def yml_for(path: Path) -> Path:
    """The yml file beside a model that describes it: ``_<folder>.yml``."""
    return path.parent / f"_{folder_of(path)}.yml"


class Model:
    """What the documentation says about one model."""

    def __init__(self, path: Path) -> None:
        """Read the model's SQL."""
        text = path.read_text(encoding="utf-8")
        self.name = path.stem
        self.folder = folder_of(path)
        self.path = path
        self.materialized = (re.search(r"materialized='(\w+)'", text) or [0, "view"])[1]
        parsed = positional(text)
        self.macro = parsed[0] if parsed else ""
        self.kind = KINDS.get(self.macro, "Table")
        if self.name.startswith("ods_"):
            self.kind = "History table"
        elif self.name.startswith("stg_"):
            self.kind = "Staging view"
        history = re.search(r"history_dimension\(\s*ref\('(\w+)'\)", text)
        self.history = history.group(1) if history else ""
        self.feed = parsed[1] if parsed else None
        self.key = parsed[2] if parsed else ""
        self.ids = parsed[3] if parsed else []
        self.left_out: list[str] = []
        if self.kind == "Staging view":
            used = re.search(r"feed\('(\w+)', '(\w+)'\)", text)
            self.feed = (used.group(1), used.group(2)) if used else None
            keys = re.search(r"'?key_columns'?\s*[=:]\s*\[([^\]]*)\]", text)
            self.ids = (
                [k.lower() for k in re.findall(r"'(\w+)'", keys.group(1))]
                if keys
                else []
            )
            left = re.search(r"'?exclude_cols'?\s*[=:]\s*\[([^\]]*)\]", text)
            self.left_out = (
                [c.lower() for c in re.findall(r"'(\w+)'", left.group(1))]
                if left
                else []
            )
        self.links = argument(text, "links") or []
        self.self_links = argument(text, "self_links") or []
        self.date_keys = argument(text, "date_keys") or []
        self.time_keys = argument(text, "time_keys") or []
        self.calculated = argument(text, "calculated") or []
        header = [
            line[3:].strip() for line in text.splitlines() if line.startswith("-- ")
        ]
        self.comment = " ".join(header)
        self.rules: dict = {}
        self.reads: set[str] = set()
        self.read_by: set[str] = set()
        self.reports: set[str] = set()
        self.description = ""
        self.column_text: dict[str, str] = {}
        self.refs = sorted(
            set(
                re.findall(
                    r"(?:ref|live|current_keys|as_now|document_heads)\('(\w+)'[^)]*\)",
                    text,
                )
            )
        )


def load_models() -> dict[str, Model]:
    """Every dimension and fact, with its rules from the folder's yml."""
    found: dict[str, Model] = {}
    for path in layout.model_files("*.sql"):
        if SKIPPED_FOLDERS & set(parts_of(path)):
            continue
        if layout.project_of(path) in {"data_quality", "metadata"}:
            continue
        found[path.stem] = Model(path)
    attach_yml(found)
    for model in found.values():
        for link in model.links:
            if link.get("model"):
                model.reads.add(link["model"])
                if link["model"] in found:
                    found[link["model"]].read_by.add(model.name)
    return found


def default_name(value: str) -> str:
    """A name as it reads unset: ``env_var('X', 'DB')`` becomes ``DB``."""
    return re.sub(r"\{\{\s*env_var\('\w+',\s*'(\w+)'\)\s*\}\}", r"\1", value)


def feed_columns() -> dict[tuple[str, str], tuple[str, list[tuple[str, str]]]]:
    """``(domain, table) -> (schema, [(column, type)])`` from sources.yml."""
    spec = yaml.safe_load(layout.feeds_file().read_text("utf-8"))
    found = {}
    for source in spec["sources"]:
        for table in source["tables"]:
            found[(source["name"], table["name"])] = (
                f"{default_name(source['database'])}.{source['schema']}.{table['name']}",
                [(c["name"], c["data_type"]) for c in table["columns"]],
            )
    return found


def report_reads(models: dict[str, Model]) -> list[dict]:
    """The reports (reporting models) and the models each one reads."""
    reports = []
    names = (
        set(models)
        | {p.stem for p in layout.project_models("metadata").glob("*.sql")}
        | {p.stem for p in layout.project_models("data_quality").glob("*.sql")}
    )
    for path in sorted(layout.project_models("reporting").rglob("*.sql")):
        text = path.read_text(encoding="utf-8")
        kind = re.search(r"materialized=\(?'(\w+)'", text)
        reads = sorted(
            set(
                re.findall(
                    r"(?:ref|live|current_keys|as_now|document_heads)\('(\w+)'[^)]*\)",
                    text,
                )
            )
            & names
        )
        source = re.search(r"-- From (\S+)", text)
        reports.append(
            {
                "name": path.stem,
                "area": path.parent.name,
                "kind": {"dynamic_table": "dynamic table", "view": "view"}.get(
                    kind.group(1) if kind else "view", "table"
                ),
                "reads": reads,
                "origin": source.group(1) if source else "",
            }
        )
        for read in reads:
            if read in models:
                models[read].reports.add(path.stem)
    return reports


def cell(text: object) -> str:
    """Make text safe inside a table cell."""
    return str(text).replace("|", "\\|").replace("\n", " ")


def link_row(link: dict) -> str:
    """One line of the links table."""
    target = link.get("model") or "(nothing supplies it yet)"
    how = ", ".join(link.get("ids", []))
    if link.get("match"):
        how = ", ".join(f"{t} = feed {f}" for t, f in link["match"])
    note = []
    if link.get("history"):
        note.append("version in force at event time")
    if link.get("fact"):
        note.append("a fact, key built from its grain")
    if link.get("model") and link.get("domain"):
        note.append(f"domain `{link['domain']}`")
    return (
        f"| `{link['column']}` | `{target}` | {cell(how)} | {cell('; '.join(note))} |"
    )


def attach_yml(found: dict[str, Model]) -> None:
    """Add each model's rules and descriptions from its folder's yml."""
    for yml in layout.model_files("_*.yml"):
        for entry in (yaml.safe_load(yml.read_text("utf-8")) or {}).get("models", []):
            model = found.get(entry["name"])
            if model is None:
                continue
            model.rules = ((entry.get("config") or {}).get("meta") or {}).get("dq", {})
            model.description = (entry.get("description") or "").strip()
            model.column_text = {
                c["name"]: (c.get("description") or "").strip()
                for c in entry.get("columns", [])
                if c.get("description")
            }


def describe(model: Model) -> str:
    """The sentence that opens a model's section."""
    what = KIND_TEXT[model.kind]
    if model.description:
        return model.description
    if model.comment:
        return model.comment
    return f"{model.kind} of {title(model.name)}: {what}."


def model_section(model: Model, feeds: dict) -> list[str]:
    """The markdown for one model."""
    lines = [f"### {model.name}", "", describe(model), ""]
    schema, columns = feeds.get(model.feed, ("", [])) if model.feed else ("", [])
    facts = [
        ("Kind", f"{model.kind} ({KIND_TEXT[model.kind]})"),
        ("Materialisation", model.materialized),
    ]
    if model.feed:
        facts.append(("Feed", f"`{schema}`"))
    if model.key:
        grain = "grain" if model.kind == "Fact" else "business key"
        facts.append(("Key", f"`{model.key}`, a hash of the {grain}"))
        facts.append((grain.capitalize(), ", ".join(f"`{i}`" for i in model.ids)))
    if model.history:
        facts.append(("History table", f"`{model.history}`"))
    elif model.kind == "History table":
        facts.append(("Reads", ", ".join(f"`{r}`" for r in model.refs)))
    if model.kind == "Staging view":
        facts.append(("Business key", ", ".join(f"`{i}`" for i in model.ids)))
        facts.append(
            ("Left out of history", ", ".join(f"`{c}`" for c in model.left_out))
        )
    if model.kind == "Type 2 dimension":
        entity = model.key[:-4]
        facts.append(
            ("Durable key", f"`{entity}_durable_key`, the same for every version")
        )
    rules = model.rules
    if rules.get("freshness"):
        facts.append(("Freshness column", f"`{rules['freshness']['column']}`"))
    for label, rows in (
        ("Reports reading it", model.reports),
        ("Joined from", model.read_by),
        ("Joins to", model.reads),
    ):
        if rows:
            facts.append((label, ", ".join(f"`{r}`" for r in sorted(rows))))
    lines += ["| | |", "| --- | --- |"]
    lines += [f"| {k} | {cell(v)} |" for k, v in facts] + [""]
    if model.links or model.self_links:
        lines += [
            "Links (every link finds a row: the record, or the unknown member `-1`):",
            "",
        ]
        lines += [
            "| Column | Points to | Matched on feed columns | Notes |",
            "| --- | --- | --- | --- |",
        ]
        lines += [link_row(link) for link in model.links]
        lines += [
            f"| `{c}` | `{model.name}` (durable key) | {cell(', '.join(i))} | parent or manager |"
            for c, i in model.self_links
        ] + [""]
    derived = [f"`{c}`" for c, _ in model.date_keys + model.time_keys]
    derived += [f"`{n}`" for n, _ in model.calculated]
    if derived:
        lines += [f"Derived columns: {', '.join(derived)}.", ""]
    checks = [
        f"{label}: {', '.join(f'`{c}`' for c in rules[name])}"
        for label, name in (
            ("must be filled", "required"),
            ("zero or more", "non_negative"),
            ("not in the future", "not_future"),
        )
        if rules.get(name)
    ]
    checks += [f"`{a}` not after `{b}`" for a, b in rules.get("ordered", [])]
    checks += [
        f"`{c}` one of {', '.join(v)}" for c, v in rules.get("accepted", {}).items()
    ]
    if checks:
        lines += [
            "Quality rules (warnings, from `meta.dq`): " + "; ".join(checks) + ".",
            "",
        ]
    if columns:
        produced = [model.key] if model.key else []
        produced += [link["column"] for link in model.links]
        produced += [c for c, _ in model.self_links]
        produced += [c for c, _ in model.date_keys + model.time_keys]
        produced += [n for n, _ in model.calculated]
        if model.kind == "Fact":
            produced.append("has_unresolved_link")
        lines += ["<details><summary>Columns</summary>", ""]
        lines += ["| Column | Type | Role |", "| --- | --- | --- |"]
        lines += [f"| `{c}` | derived | added by the model |" for c in produced]
        for name, kind in columns:
            role = "business key" if name in model.ids else ""
            if name in rules.get("required", []) and not role:
                role = "must be filled"
            lines.append(f"| `{name}` | {cell(kind)} | {role} |")
        lines += ["", "</details>", ""]
    return lines


def stamp() -> str:
    """The ``Last updated`` line: today's date and the commit the code is at."""
    try:
        sha = subprocess.run(  # noqa: S603
            ["git", "-C", str(PROJECT), "rev-parse", "--short", "HEAD"],  # noqa: S607
            capture_output=True,
            text=True,
            check=True,
        ).stdout.strip()
    except (OSError, subprocess.CalledProcessError):
        sha = "unknown"
    today = datetime.datetime.now(datetime.UTC).date()
    return f"Last updated: {today} · commit {sha}"


def write(path: Path, lines: list[str]) -> None:
    """Write a markdown file with Unix line endings and a date and commit line."""
    path.parent.mkdir(parents=True, exist_ok=True)
    lines = [lines[0], "", stamp(), *lines[1:]]
    path.write_text("\n".join(lines).rstrip() + "\n", encoding="utf-8", newline="\n")


def write_models(models: dict[str, Model], feeds: dict) -> None:
    """One file per domain, and an index of everything."""
    by_folder: dict[str, list[Model]] = collections.defaultdict(list)
    for model in models.values():
        by_folder[model.folder].append(model)
    index = [
        "# Model reference",
        "",
        "Generated by `generate_docs.py` from the model SQL, `sources.yml` and the `meta.dq` rules. Do not edit by hand.",
        "How the models fit together is in [using-together.md](../using-together.md).",
        "",
        "| Domain | Dimensions | Facts and bridges | Models |",
        "| --- | --- | --- | --- |",
    ]
    for folder, items in sorted(by_folder.items()):
        dims = sum(m.name.startswith("dim_") for m in items)
        facts = sum(m.name.startswith(("fact_", "bridge_")) for m in items)
        index.append(
            f"| [{folder}]({folder}.md) | {dims} | {facts} | "
            + ", ".join(f"`{m.name}`" for m in items[:INDEX_PREVIEW])
            + (" ..." if len(items) > INDEX_PREVIEW else "")
            + " |"
        )
        page = [
            f"# {folder.replace('_', ' ').capitalize()} models",
            "",
            f"{len(items)} models. Back to the [index](index.md).",
            "",
        ]
        for model in items:
            page += model_section(model, feeds)
        write(DOCS / "models" / f"{folder}.md", page)
    write(DOCS / "models" / "index.md", index)


def write_reports(reports: list[dict]) -> None:
    """The reports and what each reads, grouped by area."""
    page = [
        "# Reports and what they read",
        "",
        "Generated by `generate_docs.py`. Each report is a dynamic table (a view on DuckDB or when the target is not Snowflake) or a view",
        "over the models listed. Use the `Reads` column to find the facts a report needs before changing them.",
        "",
    ]
    by_area: dict[str, list[dict]] = collections.defaultdict(list)
    for report in reports:
        by_area[report["area"]].append(report)
    for area, items in sorted(by_area.items()):
        page += [
            f"## {area.replace('_', ' ').capitalize()}",
            "",
            "| Report | Kind | Reads |",
            "| --- | --- | --- |",
        ]
        page += [
            f"| `{r['name']}` | {r['kind']} | {', '.join(f'`{x}`' for x in r['reads'])} |"
            for r in items
        ]
        page.append("")
    semantic = sorted((PROJECT / "semantic_models").glob("*.yaml"))
    page += ["## Semantic models", "", "| File | Description |", "| --- | --- |"]
    for path in semantic:
        spec = yaml.safe_load(path.read_text("utf-8"))
        page.append(f"| `{path.name}` | {cell(spec.get('description', ''))} |")
    write(DOCS / "reports.md", page)


def main() -> int:
    """Write every generated page."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    models = load_models()
    feeds = feed_columns()
    reports = report_reads(models)
    write_models(models, feeds)
    write_reports(reports)
    LOG.info("%d models, %d reports documented in %s", len(models), len(reports), DOCS)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
