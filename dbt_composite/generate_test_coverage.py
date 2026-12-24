"""Write docs/testing-coverage.md: what tests each model, and what does not.

Run after adding a model or a check::

    python generate_test_coverage.py

Needs dbt-core and dbt-duckdb, like the check scripts. A model counts as compared with
expected values when a ``check()`` call in a check script names it. That does not mean
every column is compared. The trial account column is kept by hand in ``TRIAL``.
"""

from __future__ import annotations

import ast
import collections
import logging
import re
from collections.abc import Iterator
from pathlib import Path
from typing import Any

from run_all_domains import models as tested_models
from run_scenarios import Run, layout

LOG = logging.getLogger("generate_test_coverage")
PROJECT = Path(__file__).resolve().parent
OUTPUT = PROJECT / "docs" / "testing-coverage.md"
SCRIPTS = (
    "accounting",
    "operations",
    "scenarios",
    "quality",
    "reports",
    "identity",
    "attribution",
    "payments",
    "forecast_windows",
    "finance_forecast",
    "cash_forecast",
    "revenue_forecast",
    "forecast_snapshot",
    "figures",
    "customer_figures",
    "marketing_figures",
    "product_figures",
    "currency_figures",
    "analytics_figures",
    "hiring_support_figures",
    "finance_analytics_figures",
    "product_analytics_figures",
    "ledger_figures",
    "sales_figures",
    "supply_chain_figures",
    "workforce_figures",
    "recruiting_figures",
    "subscriptions_figures",
    "product_activity_figures",
    "reference_figures",
    "metadata_figures",
    "edge_rows",
)
# Models whose figures were reconciled by query on the trial account, 12 to 14 December 2026.
TRIAL = {
    "bridge_customer_identity",
    "bridge_customer_match",
    "dim_ad_account__paid_media",
    "dim_customer",
    "dim_employee",
    "dim_opportunity",
    "dim_product",
    "dim_subscription",
    "dim_time",
    "dt_campaign_performance",
    "dt_chargeback_summary",
    "dt_creative_performance",
    "dt_daily_location_sales",
    "dt_fulfillment_performance",
    "fact_fx_rate_daily",
    "dt_paid_media_campaign_daily",
    "dt_paid_media_performance_daily",
    "dt_payment_gateway_metrics",
    "dt_revenue_daily",
    "fact_ad_performance_daily__paid_media",
    "fact_ap_bill",
    "fact_ar_invoice",
    "fact_email_campaign_daily",
    "fact_general_ledger",
    "fact_gl_period_balance",
    "fact_headcount_monthly",
    "fact_inventory_balance_monthly",
    "fact_inventory_transaction",
    "fact_order",
    "fact_order_return",
    "fact_order_to_cash_cycle",
    "fact_payment",
    "fact_payment_dispute",
    "fact_payment_transaction",
    "fact_purchase_order_match",
    "fact_quota_attainment",
    "fact_revenue_retention_monthly",
    "fact_sales_quota",
    "fact_subscription_mrr_movement",
    "snap_forecast",
    "vw_attribution_by_month",
    "vw_cash_forecast",
    "vw_finance_forecast_accuracy",
    "vw_finance_forecast_period",
    "vw_finance_outturn",
    "vw_order_attribution",
    "vw_paid_media_platform_summary",
    "vw_revenue_forecast",
    "vw_session_customer",
}
LEVELS = {
    "values": "Compared with expected values",
    "lineage": "Feeds a compared result",
    "build": "Builds and passes data tests only",
}
Node = dict[str, Any]


def manifest() -> dict[str, Node]:
    """Parse the whole project and return the manifest's nodes."""
    run = Run(demo_feeds=False, domains=None, reporting=True)
    if not run.dbt("parse", 1):
        raise RuntimeError(run.output)
    nodes: dict[str, Node] = layout.composed_nodes(run.work)
    return nodes


def strings(
    node: ast.AST, assigned: dict[str, list[ast.expr]], seen: set[str]
) -> Iterator[str]:
    """Every string inside an expression, following names to what was assigned."""
    for part in ast.walk(node):
        if isinstance(part, ast.Constant) and isinstance(part.value, str):
            yield part.value
        elif isinstance(part, ast.Name) and part.id in assigned and part.id not in seen:
            seen.add(part.id)
            for value in assigned[part.id]:
                yield from strings(value, assigned, seen)


def named_in_checks(script: Path, models: set[str]) -> set[str]:
    """The models that a ``check()`` call in the script names."""
    tree = ast.parse(script.read_text(encoding="utf-8"))
    assigned: dict[str, list[ast.expr]] = collections.defaultdict(list)
    for node in ast.walk(tree):
        if isinstance(node, ast.Assign):
            for target in node.targets:
                if isinstance(target, ast.Name):
                    assigned[target.id].append(node.value)
    found: set[str] = set()
    for node in ast.walk(tree):
        if isinstance(node, ast.Call) and getattr(node.func, "id", "") == "check":
            text = " ".join(strings(node, assigned, set())).lower()
            found |= models & set(re.findall(r"\b[a-z][a-z0-9_]+\b", text))
    return found


def ancestors(start: set[str], parents: dict[str, set[str]]) -> set[str]:
    """Every model upstream of the ones given."""
    found: set[str] = set()
    todo = list(start)
    while todo:
        for parent in parents.get(todo.pop(), set()) - found:
            found.add(parent)
            todo.append(parent)
    return found


def kind(name: str, path: str) -> str:
    """The element type of a model, from its folder and prefix."""
    if "/reporting/" in path:
        return "Report"
    if "/metadata/" in path or "/data_quality/" in path:
        return "Metadata and quality"
    prefixes = {"dim": "Dimension", "fact": "Fact", "bridge": "Bridge"}
    prefixes |= {"ods": "History table", "stg": "Staging view"}
    return prefixes[name.split("_", 1)[0]]


def domain(path: str) -> str:
    """The domain folder; reports are filed under the domain they report on."""
    parts = path.split("/")
    nested = len(parts) > len(("models", "reporting", "file.sql"))
    if parts[1] != "reporting":
        return parts[1]
    return parts[2] if nested else "reporting"


def coverage(nodes: dict[str, Node]) -> list[dict[str, Any]]:
    """One row per model: its type, data test count and how far it is checked."""
    models = {n["name"]: n for n in nodes.values() if n["resource_type"] == "model"}
    parents = {
        name: {nodes[p]["name"] for p in n["depends_on"]["nodes"] if p in nodes}
        & set(models)
        for name, n in models.items()
    }
    tests: collections.Counter[str] = collections.Counter()
    for node in nodes.values():
        if node["resource_type"] == "test" and node.get("attached_node") in nodes:
            tests[nodes[node["attached_node"]]["name"]] += 1
    compared = {
        s: named_in_checks(PROJECT / f"run_{s}_check.py", set(models))
        for s in SCRIPTS
        if s != "scenarios"
    }
    compared["scenarios"] = named_in_checks(PROJECT / "run_scenarios.py", set(models))
    # run_all_domains.py compares every column a feed shares with the model that reads that one feed
    one_feed = {
        name
        for name, n in models.items()
        if sum(p.startswith("source.") for p in n["depends_on"]["nodes"]) == 1
    }
    compared["feed_values"] = one_feed & set(tested_models())
    values = set().union(*compared.values())
    lineage = ancestors(values, parents)
    rows = []
    for name, node in sorted(models.items()):
        path = node["original_file_path"].replace("\\", "/")
        level = "values" if name in values else "build"
        rows.append(
            {
                "name": name,
                "kind": kind(name, path),
                "domain": domain(path),
                "tests": tests[name],
                "level": "lineage" if level == "build" and name in lineage else level,
                "by": ", ".join(
                    s for s in (*SCRIPTS, "feed_values") if name in compared[s]
                ),
            }
        )
    return rows


def summary(rows: list[dict[str, Any]]) -> list[str]:
    """Counts by element type."""
    lines = [
        "| Element | Models | " + " | ".join(LEVELS.values()) + " | Trial account |",
        "| --- | --- | --- | --- | --- | --- |",
    ]
    for element in dict.fromkeys(r["kind"] for r in rows):
        mine = [r for r in rows if r["kind"] == element]
        counts = collections.Counter(r["level"] for r in mine)
        trial = sum(r["name"] in TRIAL for r in mine)
        cells = " | ".join(str(counts[level]) for level in LEVELS)
        lines.append(f"| {element} | {len(mine)} | {cells} | {trial} |")
    return lines


def item(row: dict[str, Any]) -> str:
    """One checklist line: ticked when a check compares the model's figures."""
    notes = []
    if row["by"]:
        notes.append(f"checked by {row['by']}")
    elif row["level"] == "lineage":
        notes.append("feeds a checked result")
    if row["name"] in TRIAL:
        notes.append("reconciled on the trial")
    box = "x" if row["level"] == "values" else " "
    tail = f": {', '.join(notes)}" if notes else ""
    return f"- [{box}] {row['kind']} `{row['name']}`{tail}"


def render(rows: list[dict[str, Any]]) -> str:
    """The page: the counts, then a checklist of models grouped by domain."""
    listed = [r for r in rows if r["kind"] not in ("Staging view", "History table")]
    done = sum(r["level"] == "values" for r in listed)
    lines = [
        "# Test coverage by model",
        "",
        "Written by `python generate_test_coverage.py`. Do not edit or tick it by hand.",
        "A box is ticked when a check script compares the model with expected values,",
        "which does not mean every column is compared. What to do next is in",
        "[testing-plan.md](testing-plan.md).",
        "",
        f"**{done} of {len(listed)} ticked.** Staging views and history tables are not",
        "listed: they are tested with the dimension they feed. Trial results are from",
        "12 December 2026.",
        "",
        *summary(rows),
    ]
    for group in sorted({r["domain"] for r in listed}):
        mine = sorted(
            (r for r in listed if r["domain"] == group),
            key=lambda r: (r["kind"], r["name"]),
        )
        ticked = sum(r["level"] == "values" for r in mine)
        lines += ["", f"## {group} ({ticked} of {len(mine)})", ""]
        lines += [item(r) for r in mine]
    return "\n".join(lines) + "\n"


def main() -> None:
    """Write the page and say what it counted."""
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    rows = coverage(manifest())
    OUTPUT.write_text(render(rows), encoding="utf-8", newline="\n")
    LOG.info("wrote %s: %s models", OUTPUT.name, len(rows))
    for line in summary(rows):
        LOG.info(line)


if __name__ == "__main__":
    main()
