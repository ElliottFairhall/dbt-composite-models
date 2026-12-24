"""Write the mapping documents, data dictionary and business glossary in docs/.

Everything is derived from the model SQL, ``sources.yml``, the ``meta.dq`` rules and the
original table scripts in ``sql_scripts/30_MODELS_DB`` (whose column comments give the
descriptions)::

    python generate_mappings.py

It reads files only. Run ``generate_docs.py`` as well when models change.
"""

from __future__ import annotations

import collections
import csv
import functools
import logging
import re
import sys
from pathlib import Path

import generate_docs as docs
import uk_spelling
import yaml
from special_columns import CURATED_TEXT, SPECIAL_COLUMNS

LOG = logging.getLogger("generate_mappings")
LEGACY_ROOT = docs.PROJECT.parents[1] / "sql_scripts" / "30_MODELS_DB"
MAPPING = docs.DOCS / "mapping"
DICTIONARY = docs.DOCS / "dictionary"
LOAD_METADATA = {
    "load_timestamp",
    "source_system",
    "batch_id",
    "record_created_timestamp",
    "record_updated_timestamp",
}
MANUAL_LEGACY = {
    "dq_metrics": ("METADATA", "DATA_QUALITY_METRICS"),
    "dim_web_event": ("MARKETING", "DIM_GA4_EVENT"),
    "dim_web_page": ("MARKETING", "DIM_GA4_PAGE"),
    "fact_web_event": ("MARKETING", "FACT_GA4_EVENT"),
    "fact_web_session": ("MARKETING", "FACT_GA4_SESSION"),
}
KEY_ROLES = {"key", "link", "durable key"}
MIN_SHARED = 3  # a column name used in this many models is a common attribute
STANDARD_FIELDS = (
    "model",
    "column",
    "type",
    "role",
    "source",
    "rule",
    "legacy_column",
    "legacy_type",
    "legacy_note",
    "description",
    "description_from",
    "quality_rules",
)
ACRONYMS = {
    "ap": "Accounts payable: money the business owes suppliers.",
    "ar": "Accounts receivable: money customers owe the business.",
    "arr": "Annual recurring revenue: recurring revenue normalised to a year.",
    "cac": "Customer acquisition cost: spend to win one customer.",
    "csat": "Customer satisfaction score from a survey.",
    "cpc": "Cost per click.",
    "cpm": "Cost per thousand impressions.",
    "ctr": "Click-through rate: clicks divided by impressions.",
    "dora": "DevOps Research and Assessment delivery metrics: deployment frequency, lead time, change failure rate, recovery time.",
    "fte": "Full-time equivalent.",
    "ga4": "Google Analytics 4, the web and app analytics source.",
    "gl": "General ledger: the book of accounts.",
    "ltv": "Customer lifetime value: expected revenue from a customer over the relationship.",
    "mrr": "Monthly recurring revenue.",
    "nps": "Net promoter score from a survey.",
    "po": "Purchase order.",
    "pos": "Point of sale.",
    "roas": "Return on ad spend: revenue divided by advertising cost.",
    "sku": "Stock-keeping unit: one sellable product variant.",
    "sla": "Service level agreement: a promised response or resolution time.",
    "utm": "Urchin tracking module: campaign tags on a link (source, medium, campaign).",
}
FIXED_TEXT = {
    "is_deleted": "True when the source has deleted the row. The row is kept; totals and current lists leave it out.",
    "has_unresolved_link": "True while a linked record had not arrived; the row is read again on every later run until it does.",
    "effective_from": "Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it.",
    "effective_to": "End of the version's validity; 9999-12-31 on the unknown member.",
    "is_current": "True for the version in force now.",
    "effective_from_date": "Date the version became valid.",
    "effective_to_date": "Day before the version stopped being valid; null while current.",
    "md5_hash": "Change-detection hash of the version.",
    "load_timestamp": "When the row reached staging; picks the latest row and drives the freshness check.",
    "source_system": "The system the record came from.",
    "batch_id": "Identifier of the load batch.",
    "record_created_timestamp": "When the record was created.",
    "record_updated_timestamp": "When the record was last updated.",
}


def clean(text: str) -> str:
    """Collapse whitespace and Snowflake's doubled quotes."""
    return uk_spelling.fix_text(" ".join(text.replace("''", "'").split()))


def parse_legacy() -> dict[tuple[str, str], dict]:
    """The original tables: ``(SCHEMA, NAME) -> {comment, columns}``."""
    found: dict[tuple[str, str], dict] = {}
    pattern = re.compile(r"CREATE OR (?:ALTER|REPLACE) TABLE\s+\w+\.(\w+)\.(\w+)\s*\(")
    for path in sorted(LEGACY_ROOT.glob("*/V030__tables/*.sql")):
        text = path.read_text(encoding="utf-8")
        head = pattern.search(text)
        if not head:
            continue
        block = docs.balanced(text, head.end() - 1)
        columns = []
        for raw in block[1:-1].splitlines():
            line = raw.strip()
            if not line or line.startswith(("--", "CONSTRAINT")):
                continue
            col = re.match(
                r"([A-Z0-9_]+)\s+([A-Z_]+(?:\(\s*\d+\s*(?:,\s*\d+\s*)?\))?)(.*)", line
            )
            if not col:
                continue
            note = re.search(r"COMMENT\s+'((?:[^']|'')*)'", col.group(3))
            columns.append(
                (
                    col.group(1).lower(),
                    col.group(2).replace(" ", "").lower(),
                    clean(note.group(1)) if note else "",
                )
            )
        tail = re.search(
            r"COMMENT\s*=\s*'((?:[^']|'')*)'", text[head.end() + len(block) :]
        )
        found[(head.group(1), head.group(2))] = {
            "comment": clean(tail.group(1)) if tail else "",
            "columns": columns,
        }
    return found


def alias_columns(path: Path) -> list[tuple[str, str]]:
    """Columns of a hand-written model: the aliases of its last top-level select."""
    text = path.read_text(encoding="utf-8")
    starts = [m.start() for m in re.finditer(r"^select\b", text, re.M)]
    body = text[starts[-1] :] if starts else text
    found = []
    depth, previous, expression = 0, "", ""
    for line in body.splitlines():
        code = re.sub(r"'[^']*'|--.*$", "", line)
        depth += code.count("(") - code.count(")")
        expression += " " + code.strip()
        alias = re.search(r"\bas\s+(\w+),?\s*$", line)
        # inside brackets an `as` names a cast's type or a subquery's column, and after from or join a table
        named_table = previous.endswith(("from", "join")) or re.match(
            r"\s*(\w+\s+)?(from|join)\b", line
        )
        previous = code.strip().lower() or previous
        if alias and depth == 0 and not named_table:
            kind = re.search(
                r"cast\(.*\bas\s+([a-z_]+(?:\(\d+(?:,\s*\d+)?\))?)\s*\)", expression
            )
            found.append((alias.group(1), kind.group(1) if kind else ""))
        if depth == 0 and code.rstrip().endswith(","):
            expression = ""
    return found


SPECIAL_TEXT = {
    (m, c): text for m, cols in SPECIAL_COLUMNS.items() for c, _, text in cols
}


def explicit_columns(model: docs.Model) -> list[tuple[str, str]]:
    """Columns of a hand-written model: declared in special_columns.py, else read from its SQL."""
    if model.name in SPECIAL_COLUMNS:
        return [(c, k) for c, k, _ in SPECIAL_COLUMNS[model.name]]
    return alias_columns(model.path)


def special_models() -> list[docs.Model]:
    """The models in the metadata and data quality folders."""
    found = [
        docs.Model(path)
        for folder in ("metadata", "data_quality")
        for path in sorted(docs.layout.project_models(folder).glob("*.sql"))
    ]
    docs.attach_yml({m.name: m for m in found})
    return found


def event_ts(model: docs.Model) -> str:
    """The event time expression a fact uses to pick dimension versions."""
    found = re.search(r"event_ts='([^']*)'", model.path.read_text(encoding="utf-8"))
    return found.group(1) if found else ""


def order_by(model: docs.Model) -> str:
    """How the latest row of each record is chosen."""
    text = model.path.read_text(encoding="utf-8")
    found = re.search(r"\],\s*(?:'[^']*',\s*)?'([^']*(?:asc|desc)[^']*)'", text)
    return found.group(1) if found else ""


def link_rule(link: dict, at_event: bool) -> str:
    """How a link column is worked out."""
    if not link.get("model"):
        return "No model supplies this link yet, so it is always -1."
    if link.get("match"):
        pairs = ", ".join(f"{t} = feed {f}" for t, f in link["match"])
        return f"Join `{link['model']}` on {pairs}; -1 when no row matches."
    ids = ", ".join(link["ids"])
    if link.get("history"):
        when = "version in force at the event time" if at_event else "current version"
        return f"Hash of feed {ids} finds the `{link['model']}` {when}; -1 when it has not arrived."
    return f"Hash of feed {ids} matches `{link['model']}.{link['key']}`; -1 when it has not arrived."


def quality_by_column(model: docs.Model) -> dict[str, list[str]]:
    """The ``meta.dq`` rules that apply to each column."""
    rules, found = model.rules, collections.defaultdict(list)
    for c in rules.get("required", []):
        found[c].append("must be filled")
    for c in rules.get("non_negative", []):
        found[c].append("zero or more")
    for c in rules.get("not_future", []):
        found[c].append("not in the future")
    for a, b in rules.get("ordered", []):
        found[a].append(f"not after {b}")
        found[b].append(f"not before {a}")
    for c, values in rules.get("accepted", {}).items():
        found[c].append("one of " + ", ".join(values))
    return found


def produced_columns(model: docs.Model) -> list[dict]:
    """The columns the model adds, with how each is built."""
    ids = ", ".join(model.ids)
    at_event = bool(event_ts(model))
    out: list[dict] = []

    def add(name: str, kind: str, role: str, rule: str, text: str = "") -> None:
        out.append(
            {"column": name, "type": kind, "role": role, "rule": rule, "text": text}
        )

    title = docs.title(model.name)
    if model.key:
        how = {
            "Fact": f"md5 of the grain ({ids}); empty parts allowed.",
            "Type 2 dimension": "md5 of the version's row key and its valid_from.",
        }.get(model.kind, f"md5 of the business key ({ids}); -1 when any part is null.")
        add(
            model.key,
            "varchar",
            "key",
            how,
            f"Key of the {title}: a hash, not a number.",
        )
    if model.kind == "Type 2 dimension":
        entity = model.key[:-4]
        add(
            f"{entity}_durable_key",
            "varchar",
            "durable key",
            f"md5 of the business key ({ids}).",
            f"The same for every version of one {entity.replace('_', ' ')}.",
        )
        for column, kind, rule in (
            (
                "effective_from",
                "timestamp_ntz",
                "valid_from; the first version is opened back to 1900-01-01.",
            ),
            ("effective_to", "timestamp_ntz", "valid_to."),
            ("is_current", "boolean", "True for the open version."),
            ("effective_from_date", "date", "Date of valid_from."),
            ("effective_to_date", "date", "Day before valid_to; null while current."),
            ("md5_hash", "varchar", "The history table's hash_diff."),
        ):
            add(column, kind, "version", rule, FIXED_TEXT[column])
    for link in model.links:
        target = link.get("model") or "(nothing)"
        add(
            link["column"],
            "varchar",
            "link",
            link_rule(link, at_event),
            f"Key of the {docs.title(target)} this row refers to; -1 when the record has not arrived.",
        )
    for column, parent in model.self_links:
        add(
            column,
            "varchar",
            "link",
            f"Hash of feed {', '.join(parent)} gives the parent's durable key.",
            "Durable key of the parent or manager record in this same dimension.",
        )
    for column, source in model.date_keys:
        add(
            column,
            "integer",
            "date key",
            f"YYYYMMDD of feed {source}.",
            "Joins to dim_date.date_key.",
        )
    for column, source in model.time_keys:
        add(
            column,
            "integer",
            "time key",
            f"HHMMSS of feed {source}.",
            "Joins to dim_time.time_key.",
        )
    for name, expr in model.calculated:
        add(
            name,
            "expression",
            "calculated",
            clean(expr) or "See the model SQL.",
            f"Calculated: {clean(expr)}" if expr else "",
        )
    if model.kind == "Fact":
        add(
            "has_unresolved_link",
            "boolean",
            "flag",
            "True when any link found no record although its ID was present.",
            FIXED_TEXT["has_unresolved_link"],
        )
    return out


def feed_role(model: docs.Model, name: str) -> tuple[str, str]:
    """Role and description of a column that comes straight from the feed."""
    if name in model.ids:
        return (
            "business key",
            f"Business identifier; part of the key of the {docs.title(model.name)}.",
        )
    for link in model.links:
        if name in link.get("ids", []) or any(
            name == f for _, f in link.get("match", [])
        ):
            target = docs.title(link.get("model") or "record")
            return (
                "link source",
                f"Business identifier of the {target}; used to find `{link['column']}`.",
            )
    if name == "is_deleted":
        return "flag", FIXED_TEXT[name]
    if name in LOAD_METADATA:
        return "load metadata", FIXED_TEXT.get(name, "")
    return "attribute", ""


def find_original(
    model: docs.Model, feeds: dict, legacy: dict
) -> tuple[str, str] | None:
    """The key of the original table a model replaces, if there is one."""
    if model.name in MANUAL_LEGACY:
        return MANUAL_LEGACY[model.name]
    schema = feeds[model.feed][0].split(".")[1] if model.feed else model.folder.upper()
    name = re.sub(r"__.*", "", model.name).upper()
    for candidate in ((schema, name), (model.folder.upper(), name)):
        if candidate in legacy:
            return candidate
    return None


@functools.cache
def feed_text() -> dict[tuple[str, str], str]:
    """``(table, column) -> description`` written in sources.yml, for feeds with no original table."""
    spec = yaml.safe_load(docs.layout.feeds_file().read_text("utf-8"))
    return {
        (table["name"], column["name"]): " ".join(column["description"].split())
        for source in spec["sources"]
        for table in source["tables"]
        for column in table["columns"]
        if column.get("description")
    }


def model_rows(
    model: docs.Model, feeds: dict, legacy: dict
) -> tuple[list[dict], tuple[str, str] | None]:
    """Every mapping and dictionary row of one model, and its original table."""
    schema, columns = feeds.get(model.feed, ("", [])) if model.feed else ("", [])
    table = schema.rsplit(".", 1)[-1] if schema else ""
    key = find_original(model, feeds, legacy)
    original = legacy.get(key) if key else None
    old = {c[0]: c for c in original["columns"]} if original else {}
    quality = quality_by_column(model)
    rows = [{**p, "source": "derived"} for p in produced_columns(model)]
    if columns:
        for col, kind in columns:
            role, text = feed_role(model, col)
            rows.append(
                {
                    "column": col,
                    "type": kind,
                    "role": role,
                    "source": f"{table}.{col}",
                    "rule": "Passed through from the latest row."
                    if model.kind != "Type 2 dimension"
                    else "Passed through from the version's history row.",
                    "text": text,
                }
            )
    else:
        rows += [
            {
                "column": c,
                "type": k,
                "role": "derived",
                "source": "model SQL",
                "rule": "See the model SQL.",
                "text": SPECIAL_TEXT.get((model.name, c), ""),
            }
            for c, k in explicit_columns(model)
        ]
    for row in rows:
        match = old.get(row["column"])
        row["legacy_column"] = match[0].upper() if match else ""
        row["legacy_type"] = match[1] if match else ""
        if match and not row["type"]:
            row["type"] = match[1]
        row["legacy_note"] = legacy_note(row, match)
        ours = (model.name, row["column"]) in SPECIAL_TEXT
        row["description"] = (
            match[2] if match and match[2] and not ours else row["text"]
        )
        row["description_from"] = (
            "original comment"
            if match and match[2] and not ours
            else "generated"
            if row["text"]
            else "missing"
        )
        if (
            row["description_from"] == "missing"
            and (model.name, row["column"]) in CURATED_TEXT
        ):
            row["description"] = CURATED_TEXT[(model.name, row["column"])]
            row["description_from"] = "curated"
        written = feed_text().get((table, row["column"]), "")
        if (
            written
            and row["description_from"] != "original comment"
            and row["source"] != "derived"
            and row["role"] != "load metadata"
        ):
            row["description"], row["description_from"] = written, "feed"
        if row["description_from"] == "original comment" and row["role"] in KEY_ROLES:
            row["description"] += " Text hash in the composite models; -1 when unknown."
        edited = model.column_text.get(row["column"], "")
        if edited and edited != row["description"]:
            row["description"], row["description_from"] = edited, "model yml"
        row["quality_rules"] = "; ".join(quality.get(row["column"], []))
        row["model"] = model.name
    return rows, key


def legacy_note(row: dict, match: tuple | None) -> str:
    """How a column compares with the original table's."""
    if not match:
        return "new" if row["role"] != "load metadata" else "staging only"
    if row["role"] in {"key", "link", "durable key"}:
        return "was a number; now a text hash"
    same = match[1] == row["type"].replace(" ", "").lower() or not row["type"]
    return "same" if same else f"type was {match[1]}"


def write_csv(path: Path, header: list[str], rows: list[list[object]]) -> None:
    """Write a CSV that opens in Excel."""
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle, lineterminator="\n")
        writer.writerow(header)
        writer.writerows(rows)


def domain_pages(
    by_model: dict[str, list[dict]], models: dict[str, docs.Model]
) -> None:
    """One mapping page and one dictionary page per domain."""
    folders: dict[str, list[docs.Model]] = collections.defaultdict(list)
    for model in models.values():
        folders[model.folder].append(model)
    for folder, items in sorted(folders.items()):
        mapping = [
            f"# {folder.replace('_', ' ').capitalize()} source-to-target mapping",
            "",
            "Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).",
            "",
        ]
        dictionary = [
            f"# {folder.replace('_', ' ').capitalize()} data dictionary",
            "",
            "Each column with its type, meaning and rules. Back to the [dictionary index](README.md).",
            "",
        ]
        for model in items:
            rows = by_model[model.name]
            mapping += [
                f"## {model.name}",
                "",
                "| Target column | Type | Source | How | Original column | Compared with the original |",
                "| --- | --- | --- | --- | --- | --- |",
            ]
            mapping += [
                f"| `{r['column']}` | {docs.cell(r['type'])} | {docs.cell(r['source'])} | {docs.cell(r['rule'])} | "
                f"{docs.cell(r['legacy_column'])} | {r['legacy_note']} |"
                for r in rows
            ] + [""]
            dictionary += [
                f"## {model.name}",
                "",
                "| Column | Type | Role | Description | Rules |",
                "| --- | --- | --- | --- | --- |",
            ]
            dictionary += [
                f"| `{r['column']}` | {docs.cell(r['type'])} | {r['role']} | "
                f"{docs.cell(r['description'] or 'TODO: describe')} | {docs.cell(r['quality_rules'])} |"
                for r in rows
            ] + [""]
        docs.write(MAPPING / f"{folder}.md", mapping)
        docs.write(DICTIONARY / f"{folder}.md", dictionary)


def write_all_csv(by_model: dict[str, list[dict]]) -> None:
    """The two machine-readable files."""
    all_rows = [r for rows in by_model.values() for r in rows]
    write_csv(
        MAPPING / "source_to_target_mapping.csv",
        [
            "model",
            "column",
            "type",
            "role",
            "source",
            "rule",
            "legacy_column",
            "legacy_type",
            "legacy_note",
        ],
        [
            [
                r[f]
                for f in (
                    "model",
                    "column",
                    "type",
                    "role",
                    "source",
                    "rule",
                    "legacy_column",
                    "legacy_type",
                    "legacy_note",
                )
            ]
            for r in all_rows
        ],
    )
    write_csv(
        DICTIONARY / "data_dictionary.csv",
        [
            "model",
            "column",
            "type",
            "role",
            "description",
            "description_from",
            "quality_rules",
        ],
        [
            [
                r[f]
                for f in (
                    "model",
                    "column",
                    "type",
                    "role",
                    "description",
                    "description_from",
                    "quality_rules",
                )
            ]
            for r in all_rows
        ],
    )


def feed_page(models: dict[str, docs.Model], feeds: dict, reports: list[dict]) -> None:
    """Which models read each feed, and which reports read those."""
    readers: dict[tuple[str, str], list[str]] = collections.defaultdict(list)
    for model in models.values():
        if model.feed:
            readers[model.feed].append(model.name)
    lines = [
        "# Feed to model mapping",
        "",
        "Every staging feed, the models that read it and the reports that read those models. Integrations load the feeds; "
        "nothing else is an interface. Back to the [mapping index](README.md).",
        "",
        "| Feed | Models reading it | Columns | Reports downstream |",
        "| --- | --- | --- | --- |",
    ]
    lineage: list[list[object]] = []
    for feed, (fqn, columns) in sorted(feeds.items(), key=lambda kv: kv[1][0]):
        names = sorted(readers.get(feed, []))
        down = sorted({r["name"] for r in reports if set(r["reads"]) & set(names)})
        lines.append(
            f"| `{fqn}` | {', '.join(f'`{n}`' for n in names) or 'none'} | {len(columns)} | {len(down)} |"
        )
        for n in names or [""]:
            found = sorted({r["name"] for r in reports if n in r["reads"]}) or [""]
            lineage.extend([fqn, n, r] for r in found)
    docs.write(MAPPING / "feed-to-model.md", lines)
    write_csv(MAPPING / "lineage.csv", ["feed", "model", "report"], lineage)


def legacy_page(
    by_model: dict[str, list[dict]],
    keys: dict[str, tuple[str, str] | None],
    legacy: dict,
) -> None:
    """Each original table, the model that replaces it and what was not carried over."""
    replaced = {key: name for name, key in keys.items() if key}
    lines = [
        "# Original table to model mapping",
        "",
        "Each table in `sql_scripts/30_MODELS_DB` and the dbt model that replaces it. Columns not carried over are listed so "
        "nothing disappears unnoticed. Back to the [mapping index](README.md).",
        "",
        "Tables shown as *not rebuilt*: the three `MARKETING` customer tables duplicate their `CUSTOMERS` namesakes, which are "
        "rebuilt (the report that read `MARKETING.FACT_CUSTOMER_TOUCHPOINT` now reads the `customers` one); "
        "`ETL_BATCH_LOG`, `SEMANTIC_MODEL_REGISTRY` and the table governance tables are operational and have no feed. "
        "TODO: verify each decision with the owner.",
        "",
        "| Original table | New model | Original columns | Carried | Not carried |",
        "| --- | --- | --- | --- | --- |",
    ]
    csv_rows = []
    for (schema, name), table in sorted(legacy.items()):
        model = replaced.get((schema, name))
        old = [c[0] for c in table["columns"]]
        if model:
            mine = {r["column"] for r in by_model[model]}
            missing = [c for c in old if c not in mine]
            lines.append(
                f"| `{schema}.{name}` | `{model}` | {len(old)} | {len(old) - len(missing)} | "
                f"{', '.join(f'`{c}`' for c in missing) or 'none'} |"
            )
            csv_rows.append(
                [
                    f"{schema}.{name}",
                    model,
                    len(old),
                    len(old) - len(missing),
                    " ".join(missing),
                ]
            )
        else:
            lines.append(f"| `{schema}.{name}` | not rebuilt | {len(old)} | 0 | all |")
            csv_rows.append([f"{schema}.{name}", "", len(old), 0, "all"])
    docs.write(MAPPING / "legacy-to-composite.md", lines)
    write_csv(
        MAPPING / "legacy_to_composite.csv",
        ["original_table", "model", "original_columns", "carried", "not_carried"],
        csv_rows,
    )


def index_pages(models: dict[str, docs.Model]) -> None:
    """The two index pages."""
    domains = sorted({m.folder for m in models.values()})
    links = "\n".join(f"- [{d}]({d}.md)" for d in domains)
    docs.write(
        MAPPING / "README.md",
        [
            "# Mapping documents",
            "",
            "How data maps from the feeds to the models, and from the original tables to the models.",
            "",
            "| Document | Answers |",
            "| --- | --- |",
            "| [feed-to-model.md](feed-to-model.md) | Which models read each feed, and which reports sit downstream |",
            "| [legacy-to-composite.md](legacy-to-composite.md) | Which model replaces each original table, and which columns were not carried |",
            "| `source_to_target_mapping.csv` | Every target column with its source, rule and original column (one row each) |",
            "| `lineage.csv` | Feed to model to report, one row per path |",
            "| `legacy_to_composite.csv` | The original-table mapping as data |",
            "",
            "Column-level mapping per domain:",
            "",
            links,
            "",
            "**Reading a row.** *Source* is the feed table and column, `derived` when dbt works it out, or `model SQL` for models written "
            "by hand. *Compared with the original* says whether the column is `same`, `new`, was a number and is now a text hash, or "
            "changed type. The original column is matched by name, so a renamed column shows as new.",
            "",
            "Generated by `generate_mappings.py`; do not edit by hand. The CSV files carry no date line: see the commit.",
        ],
    )
    docs.write(
        DICTIONARY / "README.md",
        [
            "# Data dictionary",
            "",
            "Every column of every dimension, fact and metadata model: type, role, description and quality rules.",
            "",
            "Per domain:",
            "",
            links,
            "",
            "The same content as one file is in `data_dictionary.csv`.",
            "",
            "**Where descriptions come from.** *original comment* is the column comment in the original table script. *generated* is a "
            "standard sentence for columns dbt adds (keys, links, version columns). *curated* is a description written for a column the original left blank, drafted from its name and so needing an owner to confirm it. *feed* is the description written for the column in `models/sources.yml`, for feeds that have no original table. *model yml* is a description someone edited in the yml. *missing* is shown as `TODO: describe` and needs an owner. "
            "Report output columns are not in the dictionary; `docs/reports.md` lists what each report reads.",
            "",
            "Generated by `generate_mappings.py`; do not edit by hand.",
        ],
    )


def glossary_page(
    models: dict[str, docs.Model], by_model: dict[str, list[dict]], legacy: dict
) -> None:
    """The business glossary: domains, entities, common attributes and acronyms."""
    lines = [
        "# Business glossary",
        "",
        "Terms for the business, taken from the original table comments where they exist. Definitions marked *generated* "
        "were not written by the business and need an owner. The technical terms are in [glossary.md](glossary.md).",
        "",
        "## Domains",
        "",
        "| Domain | Purpose |",
        "| --- | --- |",
    ]
    for folder in sorted({m.folder for m in models.values()}):
        readme = LEGACY_ROOT / folder.upper() / "README.md"
        purpose = ""
        if readme.exists():
            found = re.search(
                r"\*\*Purpose\*\*:\s*(.+)", readme.read_text(encoding="utf-8")
            )
            purpose = clean(found.group(1)) if found else ""
        lines.append(
            f"| {folder.replace('_', ' ')} | {docs.cell(purpose or 'TODO: describe')} |"
        )
    lines += ["", "## Entities", "", "| Term | Kind | Meaning |", "| --- | --- | --- |"]
    for model in sorted(models.values(), key=lambda m: docs.title(m.name)):
        if model.kind in {"History table", "Staging view"}:
            continue
        schema = (
            model.feed and docs.feed_columns().get(model.feed, ("",))[0].split(".")[1]
        )
        original = legacy.get(
            (schema or model.folder.upper(), re.sub(r"__.*", "", model.name).upper())
        )
        meaning = (
            original["comment"]
            if original and original["comment"]
            else f"{docs.describe(model)} (generated)"
        )
        lines.append(
            f"| {docs.title(model.name)} (`{model.name}`) | {model.kind} | {docs.cell(meaning)} |"
        )
    shared: dict[str, collections.Counter] = collections.defaultdict(
        collections.Counter
    )
    users: dict[str, set[str]] = collections.defaultdict(set)
    for name, rows in by_model.items():
        for r in rows:
            if r["description_from"] == "original comment":
                shared[r["column"]][r["description"]] += 1
            users[r["column"]].add(name)
    lines += [
        "",
        "## Common attributes",
        "",
        f"Columns used by at least {MIN_SHARED} models.",
        "",
        "| Column | Meaning | Models |",
        "| --- | --- | --- |",
    ]
    for column, count in sorted(users.items(), key=lambda kv: (-len(kv[1]), kv[0])):
        if len(count) >= MIN_SHARED and column in shared:
            lines.append(
                f"| `{column}` | {docs.cell(shared[column].most_common(1)[0][0])} | {len(count)} |"
            )
    tokens = {t for m in models.values() for t in m.name.split("_")}
    tokens |= {
        t for rows in by_model.values() for r in rows for t in r["column"].split("_")
    }
    lines += [
        "",
        "## Acronyms and measures",
        "",
        "Standard industry meanings, listed only where the term appears in a model or column name. "
        "TODO: verify each matches your business definition.",
        "",
        "| Term | Meaning |",
        "| --- | --- |",
    ]
    lines += [
        f"| {t.upper()} | {ACRONYMS[t]} |" for t in sorted(ACRONYMS) if t in tokens
    ]
    docs.write(docs.DOCS / "glossary-business.md", lines)


def main() -> int:
    """Write the mapping, dictionary and glossary pages."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    models = docs.load_models()
    models.update({m.name: m for m in special_models()})
    feeds = docs.feed_columns()
    legacy = parse_legacy()
    reports = docs.report_reads(models)
    by_model: dict[str, list[dict]] = {}
    keys: dict[str, tuple[str, str] | None] = {}
    for model in models.values():
        if model.kind in {"History table", "Staging view"}:
            continue
        by_model[model.name], keys[model.name] = model_rows(model, feeds, legacy)
    shown = {k: v for k, v in models.items() if k in by_model}
    domain_pages(by_model, shown)
    write_all_csv(by_model)
    feed_page(shown, feeds, reports)
    legacy_page(by_model, keys, legacy)
    index_pages(shown)
    glossary_page(shown, by_model, legacy)
    LOG.info(
        "%d models, %d columns, %d original tables",
        len(by_model),
        sum(map(len, by_model.values())),
        len(legacy),
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
