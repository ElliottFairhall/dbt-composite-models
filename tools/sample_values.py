"""A plausible value for a feed column, chosen from its type and name."""

from __future__ import annotations

import json
import random
import re
from datetime import datetime

CURRENCIES = ["GBP", "USD", "EUR"]
COUNTRIES = ["GB", "US", "DE", "FR", "IE"]
PLATFORMS = ["google", "facebook", "tiktok"]
PEOPLE = ["Alex", "Sam", "Priya", "Jordan", "Maya", "Chen", "Noor", "Luis", "Ada"]
SURNAMES = ["Ahmed", "Brown", "Garcia", "Jones", "Khan", "Novak", "Okafor", "Smith"]
# Name fragments and the largest sensible number for them; the first match wins.
CEILINGS = (
    (("rating", "csat"), 5),
    (("nps",), 10),
    (("pct", "percent", "probability", "score"), 100),
    (("quantity", "qty", "count", "number", "month"), 20),
    (("seconds", "minutes", "hours", "days"), 300),
)


def identity(column: str, number: int) -> str:
    """The identifier of the ``number``-th thing that ``column`` names."""
    fixed = choices_for(column)
    if fixed:
        return fixed[number % len(fixed)]
    stem = re.sub(r"_(id|code|number|name)$", "", column)
    prefix = "".join(part[:3] for part in stem.split("_"))[:9].upper()
    return f"{prefix}-{number:06d}"


def choices_for(column: str) -> list[str] | None:
    """Real values for a column that has a known set of them."""
    if column == "currency" or column.endswith(("_currency", "currency_code")):
        return CURRENCIES
    if column.endswith("country_code"):
        return COUNTRIES
    if column == "platform":
        return PLATFORMS
    return None


def number_value(
    column: str, data_type: str, at: datetime, rng: random.Random
) -> int | float:
    """A number that fits the column's precision."""
    if column.endswith("date_key"):
        return int(at.strftime("%Y%m%d"))
    if column.startswith("time_key"):
        return at.hour * 10000 + at.minute * 100 + at.second
    if column.endswith("fiscal_year"):
        return at.year
    if column.endswith(("fiscal_period", "fiscal_month")):
        return at.month
    if column == "latitude":
        return round(rng.uniform(50, 58), 6)
    if column == "longitude":
        return round(rng.uniform(-5, 1), 6)
    size = re.search(r"\((\d+),\s*(\d+)\)", data_type)
    precision, scale = (int(size[1]), int(size[2])) if size else (18, 0)
    ceiling = next((c for words, c in CEILINGS if any(w in column for w in words)), 500)
    ceiling = min(ceiling, 10 ** (precision - scale) - 1)
    if scale == 0:
        return rng.randint(1, ceiling)
    return round(rng.uniform(0, ceiling), min(scale, 2))


def text_value(column: str, number: int, rng: random.Random) -> str:
    """Text that reads like what the column names."""
    fixed = choices_for(column)
    if fixed:
        return rng.choice(fixed)
    if column.endswith("email"):
        return f"person{number}@example.com"
    if column.endswith("url"):
        return f"https://example.com/{column}/{number}"
    if column.endswith("first_name"):
        return rng.choice(PEOPLE)
    if column.endswith("last_name"):
        return rng.choice(SURNAMES)
    if column in ("full_name", "customer_name", "employee_name", "agent_name"):
        return f"{rng.choice(PEOPLE)} {rng.choice(SURNAMES)}"
    if column.endswith(("status", "type", "category", "tier", "stage", "channel")):
        return f"{column.rsplit('_', 1)[-1].title()} {rng.choice('ABC')}"
    return f"{column.replace('_', ' ').title()} {number}"


def json_value(column: str) -> str:
    """JSON text for a semi-structured column: a list for plural names."""
    if column.endswith("s") and not column.endswith(("attributes", "params")):
        return json.dumps(["sample"])
    return json.dumps({"sample": True})


def value(
    column: str, data_type: str, number: int, at: datetime, rng: random.Random
) -> object:
    """A value of the right type for one column of row ``number``."""
    kind = data_type.lower().split("(")[0]
    if column == "is_deleted":
        return None  # a live row carries nothing: FALSE would version it
    if kind == "boolean":
        if column.startswith(("is_active", "is_current")):
            return True
        return rng.random() < 0.3
    if kind == "date":
        # an open-ended validity: most prices are still in force
        return None if column == "valid_to_date" else at.date()
    if kind == "timestamp_ntz":
        return at
    if kind == "time":
        return at.time()
    if kind == "number":
        return number_value(column, data_type.lower(), at, rng)
    if kind in ("variant", "object", "array"):
        return json_value(column)
    length = re.search(r"\((\d+)\)", data_type)
    text = text_value(column, number, rng)
    return text[: int(length[1])] if length else text
