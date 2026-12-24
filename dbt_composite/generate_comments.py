"""Put table and column descriptions into the model yml, so dbt writes them to Snowflake.

``persist_docs`` (set in ``dbt_project.yml``) turns each ``description:`` in a model's yml into a
Snowflake table or column comment. This script fills the descriptions that are missing, from the
same text as the data dictionary: the original table comment where there is one, a standard
sentence for columns dbt adds. It never overwrites a description that is already there, so after
the first run the yml is the place to improve a description::

    python generate_comments.py

Then run ``generate_docs.py`` and ``generate_mappings.py`` so the documents show the same text.
"""

from __future__ import annotations

import json
import logging
import re
import sys
from pathlib import Path

import generate_docs as docs
import generate_mappings as gm

LOG = logging.getLogger("generate_comments")
KIND_LABEL = {"Table": "table built by its own SQL"}


def safe(text: str) -> str:
    """A description that dbt will not try to run as Jinja."""
    return re.sub(r"[{}]", "", " ".join(text.split()))


def table_comment(model: docs.Model, original: str, feeds: dict) -> str:
    """A model's table comment: what it is, then how dbt builds it."""
    base = original or model.comment or f"{docs.title(model.name).capitalize()}."
    parts = [f"dbt composite model: {KIND_LABEL.get(model.kind, model.kind)}"]
    if model.key:
        how = "grain" if model.kind == "Fact" else "business key"
        parts.append(f"key {model.key} is a hash of the {how} ({', '.join(model.ids)})")
    if model.feed:
        parts.append(f"feed {feeds[model.feed][0]}")
    return safe(f"{base.rstrip('.')}. " + "; ".join(parts) + ".")


def block_bounds(lines: list[str], model: str) -> tuple[int, int] | None:
    """First and last line index of a model's entry in a yml file."""
    start = next(
        (i for i, line in enumerate(lines) if line.rstrip() == f"  - name: {model}"),
        None,
    )
    if start is None:
        return None
    end = next(
        (i for i in range(start + 1, len(lines)) if re.match(r"  - name: ", lines[i])),
        len(lines),
    )
    while end > start + 1 and not lines[end - 1].strip():
        end -= 1
    return start, end


def quote(text: str) -> str:
    """A YAML double-quoted string."""
    return json.dumps(text, ensure_ascii=False)


def add_description(
    lines: list[str], model: str, table: str, columns: list[tuple[str, str]]
) -> int:
    """Add missing descriptions to one model's entry; return how many were added."""
    bounds = block_bounds(lines, model)
    if bounds is None:
        lines += ["", f"  - name: {model}"]
        bounds = block_bounds(lines, model)
    assert bounds is not None
    added = 0
    start, end = bounds
    if not any(line.startswith("    description:") for line in lines[start:end]):
        lines.insert(start + 1, f"    description: {quote(table)}")
        added += 1
        end += 1
    if columns and not any(line == "    columns:" for line in lines[start:end]):
        lines.insert(end, "    columns:")
        end += 1
    for name, text in columns:
        _, end = block_bounds(lines, model) or (0, end)
        entry = next(
            (
                i
                for i in range(start, end)
                if lines[i].rstrip() == f"      - name: {name}"
            ),
            None,
        )
        if entry is None:
            lines[end:end] = [
                f"      - name: {name}",
                f"        description: {quote(text)}",
            ]
            added += 1
            continue
        last = next(
            (i for i in range(entry + 1, end) if lines[i].startswith("      - name:")),
            end,
        )
        if not any(
            line.startswith("        description:") for line in lines[entry:last]
        ):
            lines.insert(entry + 1, f"        description: {quote(text)}")
            added += 1
    return added


def patch_file(path: Path, edits: list[tuple[str, str, list[tuple[str, str]]]]) -> int:
    """Apply a list of ``(model, table comment, columns)`` edits to one yml file."""
    lines = (
        path.read_text(encoding="utf-8").splitlines()
        if path.exists()
        else ["version: 2", "", "models:"]
    )
    added = sum(add_description(lines, m, t, c) for m, t, c in edits)
    path.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    return added


def report_comment(path: Path) -> str:
    """A report's table comment: its original comment, or what it reads."""
    text = path.read_text(encoding="utf-8")
    origin = re.search(r"-- From (\S+)", text)
    original = ""
    if origin and (docs.PROJECT.parents[1] / origin.group(1)).exists():
        source = (docs.PROJECT.parents[1] / origin.group(1)).read_text(encoding="utf-8")
        found = re.search(r"COMMENT\s*=\s*'((?:[^']|'')*)'", source)
        original = gm.clean(found.group(1)) if found else ""
    refs = sorted(set(re.findall(r"ref\('(\w+)'\)", text)))
    reads = ", ".join(refs) or "its models"
    base = original or f"Report over {reads}."
    return safe(f"{base.rstrip('.')}. dbt report; reads {reads}.")


def main() -> int:
    """Fill the descriptions."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    models = docs.load_models()
    models.update({m.name: m for m in gm.special_models()})
    feeds, legacy = docs.feed_columns(), gm.parse_legacy()
    per_file: dict[Path, list] = {}
    for model in models.values():
        if model.kind == "History table":
            yml = docs.yml_for(model.path)
            text = safe(
                f"History of the {docs.title(model.name)}: every version of each record, kept by the SCD2 "
                f"materialisation and never rebuilt. dbt composite model: history table; reads {', '.join(model.refs)}."
            )
            per_file.setdefault(yml, []).append((model.name, text, []))
            continue
        if model.kind == "Staging view":
            continue
        rows, key = gm.model_rows(model, feeds, legacy)
        original = legacy[key]["comment"] if key else ""
        columns = [
            (r["column"], safe(r["description"])) for r in rows if r["description"]
        ]
        # Columns a table passes straight through are not in the rows: take their curated text.
        listed = {r["column"] for r in rows}
        columns += [
            (column, safe(text))
            for (name, column), text in gm.CURATED_TEXT.items()
            if name == model.name and column not in listed
        ]
        yml = docs.yml_for(model.path)
        per_file.setdefault(yml, []).append(
            (model.name, table_comment(model, original, feeds), columns)
        )
    total = sum(patch_file(path, edits) for path, edits in per_file.items())
    areas: dict[Path, list] = {}
    for path in sorted(docs.layout.project_models("reporting").rglob("*.sql")):
        yml = docs.yml_for(path)
        areas.setdefault(yml, []).append((path.stem, report_comment(path), []))
    total += sum(patch_file(path, edits) for path, edits in areas.items())
    LOG.info("%d descriptions added in %d yml files", total, len(per_file) + len(areas))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
