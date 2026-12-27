"""Fail on a column that looks personal and nobody has classified.

``lint_models.py`` runs this over the database it builds, where every model exists with its real columns. A column
whose name looks personal must be in ``dbt_composite/classification.yml``, either under ``columns``
(it is masked) or ``not_personal`` (someone decided it is not).
"""

from __future__ import annotations

import re
from pathlib import Path

import composite_layout as layout
import yaml

LOOKS_PERSONAL = re.compile(
    r"(^|_)(first_name|last_name|middle_name|full_name|email|phone|mobile_phone|address|postal_code|postcode|"
    r"billing_zip|birth|salary|wage|gender|nationality|ip_address|tax_id|card_last)(_|$)"
)
# flags, counts, dates and codes about a contact detail are not the detail
NOT_A_VALUE = re.compile(
    r"^(is|has|recovery)_|_(id|key|flag|count|date|at|pct|client|name_list|template|platform|list|send|campaign|"
    r"message|interactions|opened|clicked|sent|bounced|subject|to|cc|from)$|^(emails|phone_interview|email_list)"
)
MIN_SALARY_NAMES = ("target_salary_min", "target_salary_max", "salary_currency")


def unclassified(columns: list[tuple[str, str]], rules: dict) -> list[str]:
    """``table.column`` for each column that looks personal and has no decision.

    Args:
        columns: every ``(table, column)`` of the built models.
        rules: ``classification.yml``.
    """
    decided = set(rules["columns"]) | set(rules["not_personal"])
    return sorted(
        f"{table}.{column}"
        for table, column in {(t.lower(), c.lower()) for t, c in columns}
        if column not in decided
        and LOOKS_PERSONAL.search(column)
        and not NOT_A_VALUE.search(column)
        and column not in MIN_SALARY_NAMES
    )


def check(database: Path) -> list[str]:
    """The unclassified columns of a DuckDB database holding every model."""
    import duckdb  # noqa: PLC0415 - only the pipeline's build has it

    path = layout.RESIDUAL / "classification.yml"
    rules = yaml.safe_load(path.read_text("utf-8"))
    with duckdb.connect(str(database), read_only=True) as session:
        rows = session.execute(
            "select table_name, column_name from information_schema.columns"
            " where table_catalog = current_database()"
        ).fetchall()
    return unclassified(rows, rules)
