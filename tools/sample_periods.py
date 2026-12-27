"""A monthly calendar for this year, with actual, budget and forecast balances on it.

A few entities, accounts and cost centres, so each line has a history: actuals up to
this month, a budget for every month and a loaded forecast for some months to come.
"""

# ruff: noqa: ARG001 - every story takes the same arguments
from __future__ import annotations

import calendar
import random
from datetime import date, datetime

Rows = list[dict[str, object]]

ENTITIES = [f"LEGENT-{n:06d}" for n in range(1, 5)]
ACCOUNTS = 4
COST_CENTRES = 2
MONTHS = 12
SCENARIOS = ["Actual", "Budget", "Forecast"]
# The last rows in this many are left as generated, for the intercompany balances.
UNTOUCHED = 5


def month_end(year: int, month: int) -> date:
    """The last day of a month."""
    return date(year, month, calendar.monthrange(year, month)[1])


def periods(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Twelve months of this year for each entity."""
    for number, row in enumerate(rows):
        entity, month = divmod(number, MONTHS)
        if entity >= len(ENTITIES):
            break
        row.update(
            legal_entity_id=ENTITIES[entity],
            fiscal_year=now.year,
            fiscal_period=month + 1,
            period_start_date=date(now.year, month + 1, 1),
            period_end_date=month_end(now.year, month + 1),
            is_adjustment_period=False,
        )


def balances(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Balances of a few lines over the months, by scenario."""
    accounts = sorted({str(r["gl_account_id"]) for r in rows})[:ACCOUNTS]
    centres = sorted({str(r["cost_center_id"]) for r in rows})[:COST_CENTRES]
    lines = [(e, a, c) for e in ENTITIES for a in accounts for c in centres]
    cells = [(m, s) for m in range(1, MONTHS + 1) for s in SCENARIOS]
    ours = rows[: len(rows) - len(rows) // UNTOUCHED]
    for number, row in enumerate(ours):
        turn, line = divmod(number, len(lines))
        month, scenario = cells[turn % len(cells)]
        # nothing is posted for a month that has not begun
        if scenario == "Actual" and month > now.month:
            scenario = "Budget"
        entity, account, centre = lines[line]
        row.update(
            legal_entity_id=entity,
            gl_account_id=account,
            cost_center_id=centre,
            fiscal_year=now.year,
            fiscal_period=month,
            period_end_date=month_end(now.year, month),
            scenario=scenario,
            scenario_version=None,
            intercompany_legal_entity_id=None,
            functional_currency_code="GBP",
            period_net=rng.randint(100, 5000),
        )
