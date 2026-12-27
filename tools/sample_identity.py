"""Customers that appear in several systems, with the right answer recorded.

Every customer gets their own contact details; then some rows become a second record of
an earlier customer, or of someone who only looks like them. ``attributes`` says which
(``case``) and of which record (``of``), so matching can be scored.
"""

from __future__ import annotations

import json
import random
from datetime import date, datetime, timedelta

Rows = list[dict[str, object]]

FIRST = ["Amara", "Bethany", "Callum", "Dermot", "Eleanor", "Farouk", "Gwendolyn"]
FIRST += ["Harriet", "Ibrahim", "Joanna", "Kenneth", "Lorraine", "Mustafa", "Nathaniel"]
LAST = ["Abernethy", "Blackwood", "Carmichael", "Donovan", "Ellington", "Fairweather"]
LAST += ["Galloway", "Harrington", "Ingleby", "Jamieson", "Kensington", "Lockhart"]
STREETS = [
    "Orchard Street",
    "Mill Road",
    "Station Avenue",
    "Church Lane",
    "High Street",
]
TRADES = ["Foundry", "Orchard", "Harbour", "Meridian", "Lantern", "Quarry", "Saffron"]
KINDS = ["Logistics", "Catering", "Joinery", "Consulting", "Printing", "Hardware"]
# Second records: which share an ID ('linked'), which wait for a person, which never do.
LINKED = ["same_email", "same_phone", "typo", "same_business"]
REVIEW = ["no_birth_date", "shared_email", "father_and_son"]
APART = ["same_address_only"]
CASES = LINKED + REVIEW + APART
# Cases where the second record is a different person.
SOMEONE_ELSE = {"shared_email", "father_and_son", "same_address_only"}
# One row in this many is a business, and one in this many becomes a second record.
BUSINESS_EVERY = 10
SECOND_EVERY = 6


def own_details(number: int, now: datetime) -> dict[str, object]:
    """Contact details no other customer has."""
    first = FIRST[number % len(FIRST)]
    last = LAST[(number // len(FIRST)) % len(LAST)]
    business = number % BUSINESS_EVERY == 0
    trade = TRADES[(number // BUSINESS_EVERY) % len(TRADES)]
    kind = KINDS[(number // BUSINESS_EVERY // len(TRADES)) % len(KINDS)]
    name = f"{trade} {kind} {number} Ltd"
    email = (
        f"accounts{number}@{trade}{number}.co.uk".lower()
        if business
        else f"{first}.{last}{number}@example.com".lower()
    )
    return {
        "customer_type": "Business" if business else "Individual",
        "first_name": None if business else first,
        "last_name": None if business else last,
        "full_name": name if business else f"{first} {last}",
        "primary_email": email,
        "primary_phone": f"07700 9{number:05d}",
        "address_line_1": f"{number + 1} {STREETS[number % len(STREETS)]}",
        "postal_code": f"AB{number % 90 + 1} {number % 9}CD",
        "date_of_birth": None
        if business
        else date(1960, 1, 1) + timedelta(number * 11),
        "source_system": "crm",
        "is_test_account": False,
        "record_created_timestamp": now - timedelta(days=700, minutes=-number),
        "attributes": json.dumps({"case": "original", "of": None}),
    }


def second_record(case: str, first: dict[str, object]) -> dict[str, object]:
    """How a second record of ``first``, or of a look-alike, differs from it."""
    phone = str(first["primary_phone"])
    same = {
        k: first[k]
        for k in (
            "customer_type",
            "first_name",
            "last_name",
            "full_name",
            "date_of_birth",
            "postal_code",
            "address_line_1",
            "primary_email",
            "primary_phone",
        )
    }
    other = {"primary_email": None, "primary_phone": None}
    door = str(first["address_line_1"]).split()[0]
    elsewhere = {"address_line_1": f"{door} New Buildings", "postal_code": "ZZ1 1ZZ"}
    changes: dict[str, object] = {}
    if case == "same_email":
        email = f"  {str(first['primary_email']).upper()} "
        changes = {**elsewhere, "primary_email": email, "primary_phone": None}
    elif case == "same_phone":
        number = f"+44 {phone[1:].replace(' ', '')}"
        changes = {**elsewhere, "primary_email": None, "primary_phone": number}
    elif case in ("typo", "no_birth_date"):
        short = (
            str(first["address_line_1"]).replace("Street", "St").replace("Road", "Rd")
        )
        changes = {**other, "address_line_1": short}
        if case == "typo":
            changes["last_name"] = str(first["last_name"])[:-1]
        else:
            changes["date_of_birth"] = None
    elif case == "shared_email":
        swapped = "Quentin" if first["first_name"] != "Quentin" else "Rosalind"
        # family at the same address, using one mailbox
        changes = {"first_name": swapped, "primary_phone": None}
        changes["date_of_birth"] = date(2001, 1, 1) + timedelta(int(door))
    elif case == "father_and_son":
        changes = {**other, "date_of_birth": date(2004, 3, 3)}
    elif case == "same_address_only":
        changes = {**other, "first_name": "Quentin", "last_name": "Zielinski"}
        changes["date_of_birth"] = date(1999, 9, 9)
    elif case == "same_business":
        name = str(first["full_name"]).replace(" Ltd", " Limited")
        changes = {**other, "full_name": name}
    return {**same, **changes}


def customers(rows: Rows, now: datetime, rng: random.Random) -> None:
    """Customers known to more than one system."""
    seconds = len(rows) // SECOND_EVERY
    originals = len(rows) - seconds
    for number, row in enumerate(rows):
        row.update(own_details(number, now))
    used: set[int] = set()
    for turn in range(seconds):
        case = CASES[turn % len(CASES)]
        business = case == "same_business"
        choices = [
            n
            for n in range(originals)
            if n not in used and (n % BUSINESS_EVERY == 0) == business
        ]
        if not choices:
            continue
        of = rng.choice(choices)
        used.add(of)
        row = rows[originals + turn]
        row.update(second_record(case, rows[of]))
        row.update(
            source_system=rng.choice(["shop", "support"]),
            record_created_timestamp=now - timedelta(days=100, minutes=-turn),
            attributes=json.dumps({"case": case, "of": rows[of]["customer_id"]}),
        )
    for row in rows:
        if row["full_name"] and row["first_name"]:
            row["full_name"] = f"{row['first_name']} {row['last_name']}"
