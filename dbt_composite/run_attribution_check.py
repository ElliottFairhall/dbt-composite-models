"""Attribution of orders to campaign clicks, against hand-written cases.

Signed-in and earlier anonymous sessions, consent, shared browsers and devices, the
edges of the window, and totals. Run with the snowflake-codebase environment::

    python run_attribution_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

import logging
import sys
from datetime import datetime, timedelta

from run_accounting_check import load
from run_reporting_check import create_all
from run_scenarios import CHECKS, FAILURES, Run, check

LOG = logging.getLogger("run_attribution_check")
ORDERED = datetime.now().replace(microsecond=0) - timedelta(days=20)
Rows = dict[str, list[dict[str, object]]]


def at(days: float) -> str:
    """The time that many days before the orders."""
    return (ORDERED - timedelta(days=days)).isoformat(sep=" ")


def session(key: str, browser: str, days: float, **extra: object) -> dict:
    """One web session; campaign and customer are given only when there is one."""
    return {
        "session_id": key,
        "web_property_id": "W1",
        "user_pseudo_id": browser,
        "session_start_timestamp": at(days),
        **extra,
    }


def consent(key: str, answer: str) -> dict:
    """One event of a session with its analytics consent."""
    return {
        "session_id": key,
        "web_property_id": "W1",
        "event_name": "page_view",
        "event_timestamp": at(1),
        "analytics_storage_status": answer,
    }


def order(key: str, customer: str | None, amount: int) -> dict:
    """One single-line order."""
    return {
        "order_id": key,
        "order_line_number": 1,
        "customer_id": customer,
        "order_timestamp": at(0),
        "line_total_amount": amount,
        "currency_code": "GBP",
    }


def sessions() -> list[dict]:
    """A to H each test one rule; the browser name says which."""
    return [
        # A: signed in, two clicks in the window; the last one wins
        session("a1", "A", 5, customer_id="A", campaign_id="first"),
        session("a2", "A", 1, customer_id="A", campaign_id="last"),
        # B: anonymous click with consent, signed in later on the same browser
        session("b1", "B", 3, campaign_id="joined"),
        session("b2", "B", 2, customer_id="B"),
        # C: the same without consent
        session("c1", "C", 3, campaign_id="refused"),
        session("c2", "C", 2, customer_id="C"),
        # D and D2 sign in on one browser, so its anonymous click is nobody's
        session("d1", "D", 3, campaign_id="whose"),
        session("d2", "D", 2, customer_id="D"),
        session("d3", "D", 2, customer_id="D2"),
        # E clicks exactly seven days before; F one second earlier than that
        session("e1", "E", 7, customer_id="E", campaign_id="edge"),
        session("f1", "F", 7 + 1 / 86400, customer_id="F", campaign_id="late"),
        # G clicks only after ordering
        session("g1", "G", -1, customer_id="G", campaign_id="after"),
        # H: consent given, but the device is shared
        session("h1", "H", 3, campaign_id="kiosk", device_id="kiosk"),
        session("h2", "H", 2, customer_id="H", device_id="kiosk"),
    ]


def cases() -> Rows:
    """Customers, their sessions and one order each, plus a guest."""
    people = ["A", "B", "C", "D", "D2", "E", "F", "G", "H", "I"]
    return {
        "stg_dim_customer": [
            {
                "customer_id": p,
                "source_system": "crm",
                "primary_email": f"{p.lower()}@example.org",
            }
            for p in people
        ],
        "stg_fact_web_session": sessions(),
        "stg_fact_web_event": [
            consent("b1", "granted"),
            consent("c1", "denied"),
            consent("d1", "granted"),
            consent("h1", "granted"),
        ],
        "stg_dim_device": [{"device_id": "kiosk", "is_shared": True}],
        "stg_fact_attribution_touchpoint": [
            {
                "touchpoint_id": "t1",
                "source_system": "ads",
                "customer_id": "I",
                "campaign_id": "email",
                "interaction_type": "Click",
                "touchpoint_timestamp": at(2),
            }
        ],
        "stg_fact_order": [
            *[order(f"o{p}", p, 10) for p in people if p != "D2"],
            order("oGuest", None, 5),
        ],
    }


def main() -> int:
    """Build from the cases, create the reports and check them."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None, reporting=False)
    load(run, cases())
    built = run.dbt("seed", 1) and run.dbt("run", 1)
    run.variables["reporting"] = True
    check("builds", built and run.dbt("compile", 1), True)
    check("reports are created", create_all(run)[1], {})
    found = {
        r[0]: (r[1], r[2], r[3])
        for r in run.query(
            "select order_id, attribution_status, campaign_id, first_campaign_id"
            " from vw_order_attribution"
        )
    }
    none = ("no_click_in_window", None, None)
    expected = {
        "oA": ("campaign_click", "last", "first"),
        "oB": ("campaign_click", "joined", "joined"),
        "oC": none,
        "oD": none,
        "oE": ("campaign_click", "edge", "edge"),
        "oF": none,
        "oG": none,
        "oH": none,
        "oI": ("campaign_click", "email", "email"),
        "oGuest": ("no_known_customer", None, None),
    }
    for key, value in expected.items():
        check(f"order {key}", found.get(key), value)
    linked = {
        r[0]: r[1]
        for r in run.query("select session_id, link_method from vw_session_customer")
    }
    check(
        "vw_session_customer: signed in, same browser only with consent and no sharing",
        linked,
        {
            "a1": "signed_in",
            "a2": "signed_in",
            "b1": "same_browser_with_consent",
            "b2": "signed_in",
            "c1": "not_linked",
            "c2": "signed_in",
            "d1": "not_linked",
            "d2": "signed_in",
            "d3": "signed_in",
            "e1": "signed_in",
            "f1": "signed_in",
            "g1": "signed_in",
            "h1": "not_linked",
            "h2": "signed_in",
        },
    )
    same_person = run.query(
        "select count(*) from vw_session_customer a join vw_session_customer b"
        " on a.session_id = 'b1' and b.session_id = 'b2'"
        " and a.unified_customer_id = b.unified_customer_id"
        " and a.unified_customer_id is not null"
    )
    check(
        "an anonymous session joins the same person as the later sign-in",
        same_person,
        [(1,)],
    )
    totals = run.query(
        "select sum(revenue), sum(attributed_revenue), sum(unattributed_revenue),"
        " (select sum(line_total_amount) from fact_order) from vw_attribution_by_month"
    )
    check(
        "attributed plus unattributed is all revenue",
        [tuple(float(v) for v in r) for r in totals],
        [(95.0, 40.0, 55.0, 95.0)],
    )
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
