"""Add dbt's standard tests to the model yml files.

What it adds, and where the test is not already there:

* ``not_null`` (warn) on every column the model's ``meta.dq.required`` lists, except the key, which
  already has an error-level ``not_null``.
* ``accepted_values`` (warn) for each ``meta.dq.accepted`` rule.
* ``relationships`` (warn) from each date key to ``dim_date`` and each time key to ``dim_time``.
* ``has_unknown_member`` (error) on every dimension, so links to ``-1`` always find a row.
* ``has_rows`` (warn) on every report.
* ``unique``, ``not_null`` and ``accepted_values`` on the keys and status columns of the metadata and
  data quality models.

The script never changes a column that already has ``data_tests``, so it is safe to run again after
adding a model. Run it, then ``dbt build``::

    python generate_tests.py
"""

from __future__ import annotations

import json
import logging
import re
import sys
from pathlib import Path

import generate_docs as docs
import yaml

LOG = logging.getLogger("generate_tests")
WARN = "config: {severity: warn}"
DATE_KEY = re.compile(r"(^|_)date_key$")
TIME_KEY = re.compile(r"(^|_)time_key$")
CALENDAR = {"dim_date": "date_key", "dim_time": "time_key"}
# Same limit as the dq_rules test: nothing later than tomorrow.
NOT_FUTURE = "<= cast(current_timestamp + interval '1 day' as timestamp)"
MAX_AGE_HOURS = 48

# The metadata and data quality models: (model, column) -> tests.
FIXED = {
    ("fact_pipeline_run", "pipeline_run_key"): ["unique", "not_null"],
    ("fact_alert", "alert_key"): ["unique", "not_null"],
    ("fact_report_usage", "report_usage_key"): ["unique", "not_null"],
    ("normalization_model", "model_name"): ["unique", "not_null"],
    ("dbt_run_log", "invocation_id"): ["not_null"],
    ("dbt_run_log", "node_id"): ["not_null"],
    ("dq_metrics", "table_name"): ["not_null"],
    ("dq_scores", "table_name"): ["unique", "not_null"],
}
FIXED_VALUES = {
    ("fact_pipeline_run", "status"): ["Success", "Failed", "Skipped"],
    ("fact_alert", "alert_type"): [
        "Pipeline Failure",
        "Pipeline Warning",
        "Test Failure",
        "Test Warning",
        "Data Quality",
    ],
    ("fact_alert", "severity"): ["Critical", "High", "Medium", "Low"],
    ("fact_alert", "status"): ["Open", "Resolved"],
    ("dq_metrics", "dq_status"): ["PASS", "WARN", "FAIL", "INFO"],
    ("dq_scores", "table_status"): ["PASS", "WARN", "FAIL", "INFO"],
}


# Links between the metadata models: (model, column) -> (parent model, parent key).
FIXED_LINKS = {
    ("fact_alert", "related_pipeline_run_key"): (
        "fact_pipeline_run",
        "pipeline_run_key",
    ),
}


def quote(text: str) -> str:
    """A YAML double-quoted string."""
    return json.dumps(text, ensure_ascii=False)


def test_lines(tests: list[tuple[str, str]], indent: int) -> list[str]:
    """YAML lines for a ``data_tests:`` list: ``(name, arguments or severity)`` entries."""
    pad = " " * indent
    lines = [f"{pad}data_tests:"]
    for name, detail in tests:
        if not detail:
            lines.append(f"{pad}  - {name}")
            continue
        lines.append(f"{pad}  - {name}:")
        lines += [f"{pad}      {part}" for part in detail.split("\n")]
    return lines


def block_bounds(lines: list[str], model: str) -> tuple[int, int] | None:
    """First and one-past-last line index of a model's entry."""
    start = next(
        (i for i, x in enumerate(lines) if x.rstrip() == f"  - name: {model}"), None
    )
    if start is None:
        return None
    end = next(
        (i for i in range(start + 1, len(lines)) if lines[i].startswith("  - name: ")),
        len(lines),
    )
    while end > start + 1 and not lines[end - 1].strip():
        end -= 1
    return start, end


def column_span(
    lines: list[str], start: int, end: int, column: str
) -> tuple[int, int] | None:
    """Line span of one column entry inside a model block."""
    first = next(
        (
            i
            for i in range(start, end)
            if lines[i].rstrip() == f"      - name: {column}"
        ),
        None,
    )
    if first is None:
        return None
    last = next(
        (i for i in range(first + 1, end) if lines[i].startswith("      - name: ")), end
    )
    return first, last


def already(present: str, name: str, detail: str) -> bool:
    """True when a test of this kind with these arguments is in the text."""
    if not re.search(rf"^\s+- {re.escape(name)}\b", present, re.M):
        return False
    return not detail or detail.split("\n", maxsplit=1)[0] in present


def add_column_tests(
    lines: list[str], model: str, column: str, tests: list[tuple[str, str]]
) -> int:
    """Add the tests a column lacks; return how many were added."""
    bounds = block_bounds(lines, model)
    if bounds is None:
        return 0
    start, end = bounds
    span = column_span(lines, start, end, column)
    if span is None:
        if not any(x == "    columns:" for x in lines[start:end]):
            lines.insert(end, "    columns:")
            end += 1
        lines[end:end] = [f"      - name: {column}", *test_lines(tests, 8)]
        return len(tests)
    first, last = span
    present = "\n".join(lines[first:last])
    tests = [t for t in tests if not already(present, *t)]
    if not tests:
        return 0
    listed = next(
        (i for i in range(first, last) if lines[i].startswith("        data_tests:")),
        None,
    )
    if listed is None:
        after = next(
            (
                i
                for i in range(first, last)
                if lines[i].startswith("        description:")
            ),
            first,
        )
        lines[after + 1 : after + 1] = test_lines(tests, 8)
    elif lines[listed].rstrip().endswith("]"):
        return 0  # an inline list such as [unique, not_null]: a key column, left alone
    else:
        stop = next(
            (
                i
                for i in range(listed + 1, last)
                if not lines[i].startswith("          ")
            ),
            last,
        )
        lines[stop:stop] = test_lines(tests, 8)[1:]
    return len(tests)


def add_model_tests(lines: list[str], model: str, tests: list[tuple[str, str]]) -> int:
    """Append tests to a model's own ``data_tests`` list; return how many were added."""
    bounds = block_bounds(lines, model)
    if bounds is None:
        return 0
    start, end = bounds
    present = "\n".join(lines[start:end])
    tests = [t for t in tests if not already(present, *t)]
    if not tests:
        return 0
    new = test_lines(tests, 4)
    listed = next((i for i in range(start, end) if lines[i] == "    data_tests:"), None)
    if listed is not None:
        stop = next(
            (i for i in range(listed + 1, end) if not lines[i].startswith("      ")),
            end,
        )
        lines[stop:stop] = new[1:]
    else:
        after = next(
            (i for i in range(start, end) if lines[i].startswith("    description:")),
            start,
        )
        lines[after + 1 : after + 1] = new
    return len(tests)


def has_unknown(model: docs.Model) -> bool:
    """True for a dimension, or a hand-written model that inserts the unknown member itself."""
    text = model.path.read_text("utf-8")
    return "dimension" in model.kind or re.search(r"select\s+'-1'", text) is not None


Wanted = dict[str, list[tuple[str, str]]]


def to_expr(parent: str, reader: Path) -> str:
    """How a test names the model it points at: ``ref`` in its own project, a published source from another."""
    owners = {
        p.stem: docs.layout.project_of(p) for p in docs.layout.model_files("*.sql")
    }
    owner = owners.get(parent)
    split = {p.name for p in docs.layout.split_projects()}
    if owner in split and owner != docs.layout.project_of(reader):
        return f"\"source('pub_{owner}', '{parent}')\""
    return f"ref('{parent}')"


def rule_tests(model: docs.Model, rules: dict) -> Wanted:
    """Tests for the column rules in ``meta.dq``."""
    wanted: Wanted = {}
    key = rules.get("key", "")
    # A dimension's unknown member (key -1) has no business values, so it is left out.
    skip = f"config: {{severity: warn, where: \"{key} <> '-1'\"}}"
    for column in rules.get("required", []):
        if column != key:
            wanted.setdefault(column, []).append(
                ("not_null", skip if has_unknown(model) else WARN)
            )
    for column, values in rules.get("accepted", {}).items():
        listed = ", ".join(quote(v) for v in values)
        detail = f"arguments: {{values: [{listed}]}}\n{WARN}"
        wanted.setdefault(column, []).append(("accepted_values", detail))
    for column in rules.get("non_negative", []):
        detail = f"arguments: {{min_value: 0}}\n{WARN}"
        wanted.setdefault(column, []).append(("dbt_utils.accepted_range", detail))
    for column in rules.get("not_future", []):
        detail = f'arguments: {{expression: "{NOT_FUTURE}"}}\n{WARN}'
        wanted.setdefault(column, []).append(("dbt_utils.expression_is_true", detail))
    return wanted


def link_tests(model: docs.Model, columns: set[str]) -> Wanted:
    """Tests for the calendar keys, the self links and the durable keys of a model."""
    wanted: Wanted = {}
    if model.name not in CALENDAR:
        keys = {c for c in columns if DATE_KEY.search(c)} | {
            c for c, _ in model.date_keys
        }
        times = {c for c in columns if TIME_KEY.search(c)} | {
            c for c, _ in model.time_keys
        }
        for parent, found in (("dim_date", keys), ("dim_time", times)):
            for column in sorted(found & columns):
                detail = f"arguments: {{to: {to_expr(parent, model.path)}, field: {CALENDAR[parent]}}}\n{WARN}"
                wanted.setdefault(column, []).append(("relationships", detail))
    # A self link holds the key of another row of the same dimension. A history dimension keeps
    # one row per version, so it points at the durable key.
    target = (
        model.key
        if model.kind == "Type 1 dimension"
        else model.key[:-4] + "_durable_key"
    )
    for column, _ in model.self_links:
        detail = (
            f"arguments: {{to: {to_expr(model.name, model.path)}, field: {target}}}\n"
            f"config: {{severity: warn, where: \"{column} <> '-1'\"}}"
        )
        wanted.setdefault(column, []).append(("relationships", detail))
    if model.kind == "Type 2 dimension":
        wanted.setdefault(model.key[:-4] + "_durable_key", []).append(
            ("not_null", WARN)
        )
    return wanted


def model_level_tests(model: docs.Model, rules: dict) -> list[tuple[str, str]]:
    """Tests on the whole model: the unknown member, ordered pairs and freshness."""
    tests = []
    if has_unknown(model) and rules.get("key"):
        tests.append(
            ("has_unknown_member", f"arguments: {{column_name: {rules['key']}}}")
        )
    for earlier, later in rules.get("ordered", []):
        detail = f'arguments: {{expression: "{earlier} <= {later}"}}\n{WARN}'
        tests.append(("dbt_utils.expression_is_true", detail))
    fresh = rules.get("freshness")
    # A dimension's rows are rewritten only when they change, so its newest load says nothing
    # about the feed. The feed's own source freshness covers that.
    if fresh and "dimension" not in model.kind.lower():
        hours = fresh.get("max_age_hours", MAX_AGE_HOURS)
        detail = (
            f"arguments: {{datepart: hour, field: {fresh['column']}, interval: {hours}}}\n"
            f"{WARN}"
        )
        tests.append(("dbt_utils.recency", detail))
    return tests


def patch_models(path: Path, models: dict[str, docs.Model]) -> int:
    """Add tests to the dimensions and facts defined in one yml file."""
    entries = yaml.safe_load(path.read_text("utf-8")).get("models") or []
    lines = path.read_text("utf-8").splitlines()
    added = 0
    for entry in entries:
        model = models.get(entry["name"])
        if model is None or model.kind in {"History table", "Staging view"}:
            continue
        rules = ((entry.get("config") or {}).get("meta") or {}).get("dq") or {}
        columns = {c["name"] for c in entry.get("columns") or []}
        wanted = rule_tests(model, rules)
        for column, tests in link_tests(model, columns).items():
            wanted.setdefault(column, []).extend(tests)
        for column, tests in wanted.items():
            added += add_column_tests(lines, model.name, column, tests)
        added += add_model_tests(lines, model.name, model_level_tests(model, rules))
    path.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    return added


def patch_fixed(path: Path) -> int:
    """Add the tests for the metadata and data quality models in one yml file."""
    names = {
        e["name"] for e in yaml.safe_load(path.read_text("utf-8")).get("models") or []
    }
    lines = path.read_text("utf-8").splitlines()
    added = 0
    for (model, column), tests in FIXED.items():
        if model in names:
            added += add_column_tests(lines, model, column, [(t, WARN) for t in tests])
    for (model, column), values in FIXED_VALUES.items():
        if model in names:
            listed = ", ".join(quote(v) for v in values)
            detail = f"arguments: {{values: [{listed}]}}\n{WARN}"
            added += add_column_tests(
                lines, model, column, [("accepted_values", detail)]
            )
    for (model, column), (parent, field) in FIXED_LINKS.items():
        if model in names:
            detail = (
                f"arguments: {{to: {to_expr(parent, path)}, field: {field}}}\n"
                f"config: {{severity: warn, where: \"{column} <> '-1'\"}}"
            )
            added += add_column_tests(lines, model, column, [("relationships", detail)])
    path.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    return added


def patch_reports(path: Path) -> int:
    """Give every report in one yml file a ``has_rows`` test."""
    names = [
        e["name"] for e in yaml.safe_load(path.read_text("utf-8")).get("models") or []
    ]
    lines = path.read_text("utf-8").splitlines()
    added = sum(add_model_tests(lines, n, [("has_rows", WARN)]) for n in names)
    path.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    return added


def main() -> int:
    """Add the tests."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    models = docs.load_models()
    total = 0
    for path in docs.layout.model_files("_*.yml"):
        if docs.layout.project_of(path) == "reporting":
            total += patch_reports(path)
        elif docs.layout.project_of(path) in {"metadata", "data_quality"}:
            total += patch_fixed(path)
        else:
            total += patch_models(path, models)
    LOG.info("%d tests added", total)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
