"""Build Snowflake semantic views from the dbt models, so people can ask questions of them in plain words.

A semantic view tells Snowflake (and Cortex Analyst) which tables to join, which columns to group by
and which figures to add up. This script reads what the dbt project already says, so nothing is
written twice:

* the models of a domain and the dimensions their links point to (``generate_docs.py``);
* each column's type, role and description (the data dictionary, ``docs/dictionary``);
* the links, which become the joins.

Per fact it adds a row count, and a total for each money column (a number with two decimals that is
not a price or a rate). Ratios are left as columns, because they cannot be added.

    python generate_semantic_views.py                 # write semantic_views/<domain>.sql
    python generate_semantic_views.py --domain finance
"""

from __future__ import annotations

import argparse
import csv
import logging
import re
import sys
from dataclasses import dataclass, field

import generate_docs as docs

LOG = logging.getLogger("generate_semantic_views")
OUT = docs.PROJECT / "semantic_views"
DICTIONARY = docs.DOCS / "dictionary" / "data_dictionary.csv"
COMMENT_LIMIT = 400
MONEY_SCALE = 2
NOT_MONEY = ("price", "rate", "percent", "pct", "ratio", "margin", "factor", "weight")
SKIPPED_ROLES = {
    "load metadata",
    "link source",
    "version",
    "durable key",
    "date key",
    "time key",
    "flag",
}
TYPE = re.compile(r"^(\w+)(?:\((\d+)(?:,(\d+))?\))?$")
RESERVED = {"order", "group", "table", "user", "check", "column", "case", "union"}
DOMAINS = {
    name: [name]
    for name in (
        "customer_service",
        "customers",
        "email_marketing",
        "engineering",
        "finance",
        "marketing",
        "orders",
        "paid_media",
        "payments",
        "product_analytics",
        "products",
        "recruiting",
        "risk_compliance",
        "sales_crm",
        "subscriptions",
        "supply_chain",
        "work_management",
        "workforce",
        "shared",
        "reference_data",
    )
}
# Views other views import dimensions from: they hold dimensions only, and import nothing that imports them.
BASES = ("shared", "reference_data", "products")


@dataclass
class Column:
    """One column of a logical table, from the dictionary."""

    name: str
    sql_type: str
    role: str
    description: str


@dataclass
class Table:
    """A model as a logical table of the semantic view."""

    alias: str
    model: docs.Model
    columns: list[Column] = field(default_factory=list)
    source: str | None = None  # the domain whose view it is imported from, if any

    @property
    def schema(self) -> str:
        """The schema the model is built in."""
        return self.model.folder.upper()


def comment(text: str) -> str:
    """A SQL string for a comment: one line, quotes doubled, cut when long."""
    text = " ".join(text.split())
    if len(text) > COMMENT_LIMIT:
        text = text[: COMMENT_LIMIT - 3].rstrip() + "..."
    return "'" + text.replace("'", "''") + "'"


def kind_of(column: Column) -> str:
    """``dimension``, ``fact`` or ``skip`` for a column."""
    match = TYPE.match(column.sql_type.lower())
    base, scale = (match.group(1), match.group(3)) if match else (column.sql_type, None)
    if column.role == "key":
        return "skip"
    if column.role in SKIPPED_ROLES or column.role == "link":
        return "skip"
    if base in {"number", "integer", "float", "double", "decimal", "numeric", "bigint"}:
        return "fact"
    if base in {"varchar", "text", "string", "boolean", "date"} or base.startswith(
        "timestamp"
    ):
        return "dimension"
    return "skip" if scale is None and base == "variant" else "dimension"


def is_money(column: Column) -> bool:
    """A two-decimal number that is not a price or a rate."""
    match = TYPE.match(column.sql_type.lower())
    if not match or match.group(1) not in {"number", "decimal", "numeric"}:
        return False
    if (match.group(3) or "0") != str(MONEY_SCALE):
        return False
    return not any(word in column.name for word in NOT_MONEY)


def load_dictionary() -> dict[str, list[Column]]:
    """The data dictionary, by model."""
    found: dict[str, list[Column]] = {}
    with DICTIONARY.open(encoding="utf-8-sig", newline="") as handle:
        for row in csv.DictReader(handle):
            found.setdefault(row["model"], []).append(
                Column(row["column"], row["type"], row["role"], row["description"])
            )
    return found


def alias_of(model: docs.Model, taken: set[str]) -> str:
    """A short name for a model: its name without ``fact_`` or ``dim_``."""
    short = re.sub(r"^(fact|dim)_", "", model.name)
    short = re.sub(r"__.*", "", short)
    if short in taken or short in RESERVED:
        return f"{short}_{model.name.split('_')[0]}"
    return short


def owner_of(model: docs.Model) -> str | None:
    """The base domain whose view holds a model's dimension, if there is one."""
    for base in BASES:
        if model.folder in DOMAINS[base]:
            return base
    return None


def collect(
    domain: str, models: dict[str, docs.Model], imports: bool = True
) -> dict[str, Table]:
    """The domain's facts and dimensions, and the dimensions the facts link to.

    A dimension that lives in a base view other than the domain's own is marked as imported from
    it, under the alias it has there, when ``imports`` is on and the alias is free.
    """
    dictionary = load_dictionary()
    tables: dict[str, Table] = {}
    taken: set[str] = set()

    def add(model: docs.Model) -> None:
        if model.name in tables or not model.key:
            return
        source = owner_of(model)
        if imports and source and source != domain:
            alias = alias_of(model, set())
            if alias not in taken:
                taken.add(alias)
                tables[model.name] = Table(
                    alias, model, dictionary.get(model.name, []), source
                )
                return
        alias = alias_of(model, taken)
        taken.add(alias)
        tables[model.name] = Table(alias, model, dictionary.get(model.name, []))

    own = [m for m in models.values() if m.folder in DOMAINS[domain]]
    for model in sorted(own, key=lambda m: m.name):
        if model.kind in {"Fact", "Type 1 dimension", "Type 2 dimension"}:
            add(model)
    for model in list(tables.values()):
        if model.model.kind != "Fact":
            continue
        for link in model.model.links:
            target = models.get(link.get("model", ""))
            if target is not None and target.kind in {
                "Type 1 dimension",
                "Type 2 dimension",
            }:
                add(target)
    return tables


def imports_clause(tables: dict[str, Table]) -> list[str]:
    """One line for each base view the domain imports dimensions from."""
    wanted: dict[str, list[str]] = {}
    for table in tables.values():
        if table.source:
            wanted.setdefault(table.source, []).append(f"{table.alias}.*")
    return [
        f"    {s.upper()}.{s.upper()}_SEMANTIC_VIEW DIMENSIONS ({', '.join(sorted(a))})"
        for s, a in sorted(wanted.items())
    ]


def table_clause(table: Table) -> str:
    """One line of the TABLES clause."""
    model = table.model
    text = (model.description or model.comment or docs.title(model.name)).split(
        " dbt composite model:"
    )[0]
    return (
        f"    {table.alias} AS {table.schema}.{model.name.upper()}\n"
        f"        PRIMARY KEY ({model.key})\n"
        f"        COMMENT = {comment(text)}"
    )


def relationships(tables: dict[str, Table]) -> list[str]:
    """One relationship per link from a fact to a dimension in the view."""
    found = []
    for table in tables.values():
        if table.model.kind != "Fact":
            continue
        for link in table.model.links:
            target = tables.get(link.get("model", ""))
            have = {c.name for c in table.columns}
            if target is None or link["column"] not in have:
                continue
            name = f"{table.alias}_{link['column'].removesuffix('_key')}"
            found.append(
                f"    {name} AS {table.alias} ({link['column']}) REFERENCES {target.alias}"
            )
    return found


def fact_lines(tables: dict[str, Table]) -> tuple[list[str], list[str], list[str]]:
    """The FACTS, DIMENSIONS and METRICS clauses."""
    facts: list[str] = []
    dimensions: list[str] = []
    metrics: list[str] = []
    for table in tables.values():
        if table.source:
            continue
        a = table.alias
        for column in table.columns:
            kind = kind_of(column)
            note = comment(column.description or docs.title(column.name))
            if kind == "fact":
                facts.append(f"    {a}.{column.name} AS {column.name} COMMENT = {note}")
            elif kind == "dimension":
                dimensions.append(
                    f"    {a}.{column.name} AS {column.name} COMMENT = {note}"
                )
        if table.model.kind != "Fact":
            continue
        metrics.append(
            f"    {a}.{a}_rows AS COUNT({a}.{table.model.key}) "
            f"COMMENT = {comment('Number of rows in ' + docs.title(table.model.name))}"
        )
        metrics += [
            f"    {a}.total_{c.name} AS SUM({a}.{c.name}) COMMENT = "
            f"{comment('Total of ' + (c.description or c.name))}"
            for c in table.columns
            if kind_of(c) == "fact" and is_money(c)
        ]
    return facts, dimensions, metrics


def build(domain: str, models: dict[str, docs.Model]) -> str:
    """The CREATE SEMANTIC VIEW statement for a domain."""
    tables = collect(domain, models)
    facts, dimensions, metrics = fact_lines(tables)
    own = [table_clause(t) for t in tables.values() if not t.source]
    clauses = [
        ("IMPORTS", imports_clause(tables)),
        ("TABLES", own),
        ("RELATIONSHIPS", relationships(tables)),
        ("FACTS", facts),
        ("DIMENSIONS", dimensions),
        ("METRICS", metrics),
    ]
    parts = [f"{n} (\n" + ",\n".join(lines) + "\n  )" for n, lines in clauses if lines]
    header = (
        f"-- Semantic view for the {domain} domain. Generated by generate_semantic_views.py from the\n"
        f"-- dbt models and the data dictionary; change those, not this file.\n"
        f"-- A semantic view holds no data, so it is replaced whole each run.\n"
    )
    return (
        header
        + f"CREATE OR REPLACE SEMANTIC VIEW {domain.upper()}.{domain.upper()}_SEMANTIC_VIEW  -- noqa: PRS\n  "
        + "\n  ".join(parts)
        + f"\n  COMMENT = {comment('Ask questions of the ' + domain.replace('_', ' ') + '.')};\n"
    )


def main() -> int:
    """Write the semantic view SQL for each domain."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    parser = argparse.ArgumentParser(description="Generate semantic views.")
    parser.add_argument("--domain", choices=sorted(DOMAINS))
    wanted = (
        [parser.parse_args().domain] if parser.parse_args().domain else sorted(DOMAINS)
    )
    models = docs.load_models()
    OUT.mkdir(exist_ok=True)
    for domain in wanted:
        text = build(domain, models)
        (OUT / f"{domain}.sql").write_text(text, encoding="utf-8", newline="\n")
        LOG.info("%s: %d lines", domain, text.count("\n"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
