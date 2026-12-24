"""Document every report: its purpose, grain and columns, in the model yml and in ``docs/reports/``.

A report is a SQL query. Its columns are read from that SQL by ``report_docs.py``; what the report
is for, and the columns that identify one row, are written by hand in ``docs/report_notes.yml``.
This script joins the two and writes:

* the report's description and column descriptions into the reporting project's model yml, so dbt
  writes them to Snowflake as table and column comments (``persist_docs``); and
* one page per area in ``docs/reports/``, with a table of every column and how it is calculated.

The text for a report's description and its columns is replaced on each run, so change the notes
file or the SQL, not the yml::

    python generate_report_docs.py
"""

from __future__ import annotations

import logging
import sys
from pathlib import Path

import generate_comments as comments
import generate_docs as docs
import report_docs
import uk_spelling
import yaml

LOG = logging.getLogger("generate_report_docs")
NOTES = docs.DOCS / "report_notes.yml"
PAGES = docs.DOCS / "reports"
COMPOSITE = docs.PROJECT.parent / "composite_projects"
EXPRESSION_LIMIT = 160


def load_notes() -> dict[str, dict]:
    """What each report is for, from ``docs/report_notes.yml``."""
    return yaml.safe_load(NOTES.read_text("utf-8")) or {}


def upstream_descriptions() -> dict[str, dict[str, str]]:
    """The column descriptions of every model outside the reporting project, by model."""
    found: dict[str, dict[str, str]] = {}
    for path in sorted(COMPOSITE.glob("*/models/**/*.yml")):
        if "reporting" in path.relative_to(COMPOSITE).parts[:1]:
            continue
        spec = yaml.safe_load(path.read_text("utf-8")) or {}
        for model in spec.get("models") or []:
            found[model["name"]] = {
                str(c["name"]).lower(): c["description"]
                for c in model.get("columns") or []
                if c.get("description")
            }
    return found


def kind_of(name: str) -> str:
    """How the report is built, from its name."""
    if name.startswith("dt_"):
        return "Dynamic table"
    if name.startswith("snap_"):
        return "Snapshot table"
    return "View"


def abbreviated(sql: str) -> str:
    """A calculation on one line, cut when it is long."""
    text = " ".join(sql.split())
    if len(text) <= EXPRESSION_LIMIT:
        return text
    return text[: EXPRESSION_LIMIT - 3].rstrip() + "..."


def column_text(
    report: report_docs.Report,
    column: report_docs.Column,
    upstream: dict[str, dict[str, str]],
    override: dict[str, str],
) -> str:
    """What a column means: the note, the calculation in words, or its source's description."""
    return uk_spelling.fix_text(_column_text(report, column, upstream, override))


def _column_text(
    report: report_docs.Report,
    column: report_docs.Column,
    upstream: dict[str, dict[str, str]],
    override: dict[str, str],
) -> str:
    """The meaning before the spelling is corrected."""
    name = column.name.lower()
    if name in override:
        return override[name]
    if column.passthrough:
        for source in report.reads:
            text = upstream.get(source, {}).get(name)
            if text:
                return text
        return report_docs.sentence(report_docs.humanise(column.name))
    if column.meaning:
        return column.meaning
    return f"Calculated as {abbreviated(column.expression)}."


def grain_text(note: dict) -> str:
    """The grain as a sentence fragment."""
    if note.get("grain"):
        return "one row per " + ", ".join(note["grain"])
    return note["grain_text"][:1].lower() + note["grain_text"][1:].rstrip(".")


def model_text(report: report_docs.Report, note: dict) -> str:
    """The report's table comment."""
    reads = ", ".join(report.reads) or "no models"
    text = (
        f"{note['purpose'].rstrip('.')}. Grain: {grain_text(note)}. "
        f"{kind_of(report.name)} in the reporting project; reads {reads}."
    )
    return comments.safe(text)


def rewrite_entry(
    lines: list[str], model: str, text: str, columns: list[tuple[str, str]]
) -> None:
    """Replace one model's description and column list in a yml file's lines."""
    start, end = comments.block_bounds(lines, model) or (0, 0)
    if end == 0:
        raise ValueError(f"{model} is not in its yml file")
    body = lines[start + 1 : end]
    kept: list[str] = []
    skipping = False
    for line in body:
        if line.startswith("    description:"):
            continue
        if line == "    columns:":
            skipping = True
            continue
        if skipping and (line.startswith("      ") or not line.strip()):
            continue
        skipping = False
        kept.append(line)
    fresh = [f"    description: {comments.quote(text)}"]
    if columns:
        fresh.append("    columns:")
        for name, meaning in columns:
            fresh += [
                f"      - name: {name}",
                f"        description: {comments.quote(comments.safe(meaning))}",
            ]
    lines[start + 1 : end] = fresh + kept


def column_rows(
    report: report_docs.Report, note: dict, upstream: dict[str, dict[str, str]]
) -> list[tuple[str, str, str, str]]:
    """``(name, kind, meaning, calculation)`` for each column."""
    key = {g.lower() for g in note.get("grain", [])}
    override = {k.lower(): v for k, v in (note.get("columns") or {}).items()}
    calculations = {k.lower(): v for k, v in (note.get("calculations") or {}).items()}
    rows = []
    for column in report.columns:
        meaning = column_text(report, column, upstream, override)
        if column.name.lower() in key:
            kind = "Key"
        elif column.measure:
            kind = "Measure"
        else:
            kind = "Attribute"
        how = "Passed through" if column.passthrough else abbreviated(column.expression)
        how = calculations.get(column.name.lower(), how)
        rows.append((column.name.lower(), kind, meaning, how))
    return rows


def cell(text: str) -> str:
    """Text safe inside a markdown table cell."""
    return text.replace("|", "\\|").replace("\n", " ")


def report_section(
    report: report_docs.Report, note: dict, rows: list[tuple[str, str, str, str]]
) -> list[str]:
    """The page text for one report."""
    reads = ", ".join(f"`{r}`" for r in report.reads) or "none"
    page = [
        f"### `{report.name}`",
        "",
        note["purpose"],
        "",
        f"- **Built as:** {kind_of(report.name).lower()}",
        f"- **Grain:** {grain_text(note)}",
        f"- **Reads:** {reads}",
        "",
    ]
    if report.note:
        page += [f"> The SQL {report.note}; the table lists the columns it names.", ""]
    page += [
        "| Column | Role | Meaning | Calculation |",
        "| --- | --- | --- | --- |",
    ]
    for name, kind, meaning, how in rows:
        calc = how if how == "Passed through" else f"`{cell(how.replace('`', ''))}`"
        page.append(f"| `{name}` | {kind} | {cell(meaning)} | {calc} |")
    page.append("")
    return page


def area_page(area: str, sections: list[list[str]], count: int) -> list[str]:
    """One area's page."""
    name = area.replace("_", " ")
    head = [
        f"# Reports: {name}",
        "",
        f"Generated by `generate_report_docs.py` from each report's SQL and `docs/report_notes.yml`. "
        f"This area has {count} report{'s' if count != 1 else ''}.",
        "",
        "**Role** says how a column is used: *Key* columns together identify one row (the grain), "
        "*Measure* columns are aggregated figures, and *Attribute* columns describe the row. "
        "The calculation is the SQL as written; the meaning puts it in words.",
        "",
    ]
    return head + [line for section in sections for line in section]


def index_page(areas: dict[str, list[str]], purposes: dict[str, str]) -> list[str]:
    """The index of every report."""
    page = [
        "# Report catalogue",
        "",
        "Generated by `generate_report_docs.py`. Every report in the reporting project, with its purpose. "
        "Open the area page for its grain, the models it reads and a definition of every column.",
        "",
    ]
    for area, names in sorted(areas.items()):
        label = area.replace("_", " ")
        page += [
            f"## {label.capitalize()}",
            "",
            "| Report | Purpose |",
            "| --- | --- |",
        ]
        page += [f"| [`{n}`]({area}.md#{n}) | {cell(purposes[n])} |" for n in names]
        page.append("")
    return page


def render() -> tuple[dict[Path, str], dict[Path, list[str]]]:
    """The text of every file the generator writes, without writing any.

    Returns:
        The yml files with their new descriptions, and the report pages as lines before
        the date and commit line is added.

    Raises:
        LookupError: when a report has no note in ``report_notes.yml``.
    """
    notes, upstream = load_notes(), upstream_descriptions()
    paths = report_docs.reports()
    missing = [p.stem for p in paths if p.stem not in notes]
    if missing:
        raise LookupError(f"no note in {NOTES.name} for: {', '.join(missing)}")
    per_file: dict[Path, list[tuple[str, str, list[tuple[str, str]]]]] = {}
    sections: dict[str, list[list[str]]] = {}
    names: dict[str, list[str]] = {}
    for path in paths:
        report, note = report_docs.read(path), notes[path.stem]
        rows = column_rows(report, note, upstream)
        yml = docs.yml_for(path)
        per_file.setdefault(yml, []).append(
            (report.name, model_text(report, note), [(n, m) for n, _, m, _ in rows])
        )
        area = path.parent.name
        sections.setdefault(area, []).append(report_section(report, note, rows))
        names.setdefault(area, []).append(report.name)
    ymls: dict[Path, str] = {}
    for yml, edits in per_file.items():
        lines = yml.read_text("utf-8").splitlines()
        for model, text, columns in edits:
            rewrite_entry(lines, model, text, columns)
        ymls[yml] = "\n".join(lines) + "\n"
    pages = {
        PAGES / f"{area}.md": area_page(area, parts, len(parts))
        for area, parts in sections.items()
    }
    purposes = {n: notes[n]["purpose"] for n in notes}
    pages[PAGES / "README.md"] = index_page(names, purposes)
    return ymls, pages


def main() -> int:
    """Write the yml descriptions and the report pages."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    try:
        ymls, pages = render()
    except LookupError as error:
        LOG.error("%s", error)
        return 1
    for yml, text in ymls.items():
        yml.write_text(text, encoding="utf-8", newline="\n")
    for path, lines in pages.items():
        docs.write(path, lines)
    LOG.info(
        "%d reports documented in %d areas",
        len(report_docs.reports()),
        len(pages) - 1,
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
