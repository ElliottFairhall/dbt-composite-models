"""Customer matching against hand-written cases: who shares an ID, and who must not.

Run with the snowflake-codebase environment::

    python run_identity_check.py
"""

from __future__ import annotations

import json
import logging
import sys

import duckdb
from run_accounting_check import load
from run_sample_check import load_sample
from run_scenarios import CHECKS, FAILURES, Run, check
from sample_identity import CASES, LINKED, REVIEW

LOG = logging.getLogger("run_identity_check")
MODELS = "run --select +dim_unified_customer"
ADDRESS = {"address_line_1": "10 Mill Road", "postal_code": "AB1 2CD"}
# (system, id, day first seen, details). Systems reuse the same numbers for different
# people. The comment says what each record is for.
RECORDS: list[tuple[str, int, int, dict[str, object]]] = [
    ("crm", 1, 1, {"first_name": "Amara", "last_name": "Donovan", "primary_email": "amara@example.com", "is_email_opted_in": True}),
    # same email, different case and spaces
    ("shop", 1, 2, {"first_name": "amara", "last_name": "DONOVAN", "primary_email": " AMARA@example.com ", "primary_phone": "07700 900001", "is_email_opted_in": False}),
    # same phone written another way, first name as an initial: joins through shop 1
    ("support", 9, 3, {"first_name": "A", "last_name": "Donovan", "primary_phone": "+44 7700 900001"}),
    # typo in the surname, address abbreviated, same date of birth
    ("crm", 2, 4, {"first_name": "Callum", "last_name": "Harrington", "date_of_birth": "1980-02-02", **ADDRESS}),
    ("shop", 2, 5, {"first_name": "Callum", "last_name": "Harringto", "date_of_birth": "1980-02-02", "address_line_1": "10 Mill Rd", "postal_code": "ab12cd"}),
    # same name and address, another date of birth: a person decides
    ("crm", 3, 6, {"first_name": "Callum", "last_name": "Harrington", "date_of_birth": "2008-07-07", **ADDRESS}),
    # shares the address only
    ("crm", 4, 7, {"first_name": "Joanna", "last_name": "Lockhart", **ADDRESS}),
    # a family email: a person decides
    ("crm", 5, 8, {"first_name": "Kenneth", "last_name": "Ingleby", "primary_email": "family@ingleby.example"}),
    ("crm", 6, 9, {"first_name": "Lorraine", "last_name": "Ingleby", "primary_email": "family@ingleby.example"}),
    # one firm written two ways, and another whose name differs only by a number
    ("crm", 7, 10, {"customer_type": "Business", "full_name": "Harbour Joinery Unit 1 Ltd", "postal_code": "CD3 4EF"}),
    ("shop", 7, 11, {"customer_type": "Business", "full_name": "Harbour Joinery Unit 1 Limited", "postal_code": "CD3 4EF"}),
    ("crm", 8, 12, {"customer_type": "Business", "full_name": "Harbour Joinery Unit 2 Ltd", "postal_code": "CD3 4EF"}),
    # linked and kept apart by a person
    ("crm", 10, 13, {"first_name": "Nathaniel", "last_name": "Galloway"}),
    ("shop", 10, 14, {"first_name": "Nate", "last_name": "Galloway"}),
    ("crm", 11, 15, {"first_name": "Eleanor", "last_name": "Blackwood", "primary_email": "eleanor@example.com"}),
    ("shop", 11, 16, {"first_name": "Eleanor", "last_name": "Blackwood", "primary_email": "eleanor@example.com"}),
]  # fmt: skip
OVERRIDES = [("crm", 10, "shop", 10, "link"), ("crm", 11, "shop", 11, "split")]
# Records that must share one ID; every other record has its own.
GROUPS = [
    {"crm:1", "shop:1", "support:9"},
    {"crm:2", "shop:2"},
    {"crm:7", "shop:7"},
    {"crm:10", "shop:10"},
]
REVIEWED = {
    ("crm:2", "crm:3"),
    ("crm:5", "crm:6"),
}


def rows() -> dict[str, list[dict[str, object]]]:
    """The records as feed rows."""
    return {
        "stg_dim_customer": [
            {
                "source_system": system,
                "customer_id": key,
                "record_created_timestamp": f"2026-01-{day:02d} 00:00:00",
                **details,
            }
            for system, key, day, details in RECORDS
        ]
    }


def groups(run: Run) -> dict[str, set[str]]:
    """The records behind each shared ID, each written as ``system:id``."""
    found: dict[str, set[str]] = {}
    sql = "select unified_customer_id, source_system, customer_id from bridge_customer_identity"
    for unified, system, key in run.query(sql):
        found.setdefault(str(unified), set()).add(f"{system}:{key}")
    return found


def reviewed(run: Run) -> set[tuple[str, str]]:
    """The pairs waiting for a person."""
    sql = (
        "select l.source_system || ':' || l.customer_id,"
        " r.source_system || ':' || r.customer_id from bridge_customer_match as m"
        " join bridge_customer_identity as l on l.record_key = m.left_record_key"
        " join bridge_customer_identity as r on r.record_key = m.right_record_key"
        " where m.match_action = 'review'"
    )
    return {tuple(sorted((a, b))) for a, b in run.query(sql)}


def check_matching(run: Run) -> None:
    """Groups, review queue and the best record."""
    found = groups(run)
    shared = sorted(sorted(g) for g in found.values() if len(g) > 1)
    check("only the right records share an ID", shared, sorted(map(sorted, GROUPS)))
    check("every record has an ID", sum(map(len, found.values())), len(RECORDS))
    queue = reviewed(run)
    check("the doubtful pairs wait for a person", sorted(REVIEWED - queue), [])
    best = run.query(
        "select source_record_count, source_system_count, is_email_opted_in,"
        " primary_phone, full_name from dim_unified_customer"
        " where primary_email like '%amara@example.com%'"
    )
    check(
        "one best record: three sources, and an opt out wins",
        [tuple(r[:3]) for r in best],
        [(3, 3, False)],
    )


def add_record(run: Run) -> bool:
    """A new system sends an earlier-seen customer who links two groups; run again."""
    with duckdb.connect(str(run.work / "integrated_db.duckdb")) as db:
        db.execute(
            "insert into reference_data.stg_dim_customer (source_system, customer_id,"
            " first_name, last_name, primary_email, primary_phone,"
            " record_created_timestamp, record_updated_timestamp, load_timestamp)"
            " values ('app', 1, 'Amara', 'Donovan', 'amara@example.com', null,"
            " '2025-01-01', '2026-02-01', '2026-02-01')"
        )
    return run.dbt(MODELS, 2)


def check_stability(run: Run) -> None:
    """The ID survives new records; an older record takes over and the old ID is kept."""
    sql = (
        "select source_system || ':' || customer_id, unified_customer_id"
        " from bridge_customer_identity"
    )
    before = dict(run.query(sql))
    check(
        "a second run changes no ID",
        run.dbt(MODELS, 1) and dict(run.query(sql)),
        before,
    )
    check("an older record joins", add_record(run), True)
    after = dict(run.query(sql))
    check("the group takes the older ID", after["crm:1"], after["app:1"])
    check(
        "and the ID it replaces is kept",
        run.query(
            "select previous_unified_customer_id from bridge_customer_identity"
            " where source_system = 'crm' and customer_id = '1'"
        ),
        [(before["crm:1"],)],
    )
    check("others keep theirs", after["shop:2"], before["shop:2"])


def expected(run: Run) -> tuple[dict[str, str], dict[str, list[tuple[str, str]]]]:
    """Each live sample record's right group, and the second records by case."""
    sql = (
        "select coalesce(source_system, 'unknown'), customer_id, attributes"
        " from reference_data.stg_dim_customer where not coalesce(is_deleted, false)"
        " and not coalesce(is_test_account, false)"
    )
    with duckdb.connect(str(run.work / "integrated_db.duckdb"), read_only=True) as db:
        rows_ = db.execute(sql).fetchall()
    records = {str(key): (f"{system}:{key}", json.loads(a)) for system, key, a in rows_}
    group = {name: name for name, _ in records.values()}
    seconds: dict[str, list[tuple[str, str]]] = {case: [] for case in CASES}
    for name, attributes in records.values():
        first = records.get(str(attributes["of"]))
        if first:
            seconds[attributes["case"]].append((first[0], name))
            if attributes["case"] in LINKED:
                group[name] = first[0]
    return group, seconds


def check_sample() -> None:
    """Score the rules on the sample customers, whose right answers are recorded."""
    run = Run(demo_feeds=False, domains=None, reporting=False)
    load_sample(run)
    check("the sample customers match", run.dbt("seed", 1) and run.dbt(MODELS, 1), True)
    group, seconds = expected(run)
    found = {name: key for key, names in groups(run).items() for name in names}
    queue = reviewed(run)
    for case, pairs in seconds.items():
        right = [
            (found[a] == found[b]) == (case in LINKED)
            and (case not in REVIEW or tuple(sorted((a, b))) in queue)
            for a, b in pairs
        ]
        verdict = (
            "share an ID"
            if case in LINKED
            else "wait for a person"
            if case in REVIEW
            else "stay apart"
        )
        check(
            f"{case}: {verdict} ({len(pairs)} pairs)",
            (bool(pairs), all(right)),
            (True, True),
        )
    merged: dict[str, set[str]] = {}
    for name, truth in group.items():
        merged.setdefault(found[name], set()).add(truth)
    check(
        "no two customers share an ID", [g for g in merged.values() if len(g) > 1], []
    )


def main() -> int:
    """Build the matching models from the cases and check them."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None, reporting=False)
    load(run, rows())
    check("seeds load", run.dbt("seed", 1), True)
    with duckdb.connect(str(run.work / "composite.duckdb")) as db:
        table = db.execute(
            "select table_schema from information_schema.tables"
            " where table_name = 'customer_match_override'"
        ).fetchone()
        for left, lid, right, rid, action in OVERRIDES:
            db.execute(
                f"insert into {table[0]}.customer_match_override values"  # noqa: S608
                f" ('{left}', '{lid}', '{right}', '{rid}', '{action}', 'test')"
            )
    check("the matching models build", run.dbt(MODELS, 1), True)
    check_matching(run)
    check_stability(run)
    check_sample()
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
