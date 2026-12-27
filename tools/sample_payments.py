"""Card transactions of each kind, and disputes won, lost or still open.

A dispute that is not open is resolved days after it is raised.
"""

# ruff: noqa: ARG001 - every story takes the same arguments
from __future__ import annotations

import random
from datetime import datetime, timedelta

Rows = list[dict[str, object]]

STATUSES = ["won", "lost", "open"]
# The longest a dispute takes to resolve, in days.
SLOWEST = 30
KINDS = ["sale", "authorization", "capture", "refund"]
# The share of transactions the card declines.
DECLINED = 0.1


def transactions(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Sales, authorisations with their captures, and a few refunds and declines."""
    for row in rows:
        kind = rng.choices(KINDS, weights=[5, 2, 2, 1])[0]
        success = rng.random() >= DECLINED
        row.update(
            transaction_type=kind,
            status="succeeded" if success else "declined",
            is_success=success,
            is_declined=not success,
            **{f"is_{name}": name == kind for name in KINDS},
        )


def disputes(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Give each dispute an outcome, and a resolution date unless it is still open."""
    for row in rows:
        status = rng.choice(STATUSES)
        raised = datetime.strptime(str(row["dispute_date_key"]), "%Y%m%d").date()
        resolved = min(raised + timedelta(rng.randint(1, SLOWEST)), now.date())
        row["dispute_status"] = status
        row["resolution_date"] = None if status == "open" else resolved
