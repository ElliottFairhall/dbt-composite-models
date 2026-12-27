"""Web visits that can be attributed: one browser per customer, clicks and consent.

A browser belongs to one customer, so a visit made before signing in can be joined to
them; some visits are anonymous, some arrive without a campaign and some events refuse
analytics consent.
"""

# ruff: noqa: ARG001 - every story takes the same arguments
from __future__ import annotations

import random
from datetime import datetime

Rows = list[dict[str, object]]

# One visit in this many is anonymous; one in this many came from no campaign.
ANONYMOUS_EVERY = 3
ORGANIC_EVERY = 4
# One event in this many refuses analytics consent.
REFUSED_EVERY = 8


def sessions(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Give each customer their own browser, with some visits before signing in."""
    for number, row in enumerate(rows):
        row["user_pseudo_id"] = f"browser-{row['customer_id']}"
        if number % ANONYMOUS_EVERY == 0:
            row["customer_id"] = None
        if number % ORGANIC_EVERY == 0:
            row["campaign_id"] = None


def events(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Analytics consent as web analytics exports record it."""
    for number, row in enumerate(rows):
        refused = number % REFUSED_EVERY == 0
        row["analytics_storage_status"] = "denied" if refused else "granted"


def touchpoints(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Some touchpoints are clicks, the rest were only seen."""
    for row in rows:
        row["interaction_type"] = rng.choice(["click", "view"])
