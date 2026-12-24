"""The loyalty, product usage, retention, feature adoption and stock health reports.

Part of testing plan T4, against hand-written cases. The retention and usage
cases are placed by days before today, since retention is only known once the
days have passed. Run with the snowflake-codebase environment::

    python run_product_analytics_figures_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from run_customer_figures_check import activity, customer, membership, score
from run_figures_check import Rows, ago, build, day, result, rows
from run_hiring_support_figures_check import month_date  # sets the case month
from run_scenarios import Run, check

APP = "app"
FEAT = "feat"


def loyalty() -> Rows:
    """Three tier changes, points earned and redeemed, an unknown customer and churn scores."""
    tiers = [("Bronze", 1), ("Silver", 2), ("Gold", 3), ("Platinum", 4)]
    return {
        "stg_dim_customer": [customer(f"C{n}") for n in range(1, 5)],
        "stg_dim_membership": [
            membership(f"M{n}", f"C{n}", name, tier_rank=rank)
            for n, (name, rank) in enumerate(tiers, start=1)
        ],
        "stg_fact_membership_activity": [
            activity(
                "M1",
                "C1",
                "Tier Evaluation",
                tier_name_before="Bronze",
                tier_name_after="Silver",
            ),
            activity(
                "M2",
                "C2",
                "Tier Evaluation",
                tier_name_before="Silver",
                tier_name_after="Gold",
            ),
            activity(
                "M4",
                "C3",
                "Tier Evaluation",
                tier_name_before="Platinum",
                tier_name_after="Gold",
            ),
            activity(
                "M1",
                "C1",
                "Earn",
                points_earned=50,
                qualifying_spend_amount=100,
                activity_value_amount=5,
            ),
            activity("M2", "C2", "Redeem", points_redeemed=20),
            activity("M1", "C4", "Tier Evaluation", tier_name_after="Bronze"),
            activity("M9", None, "Earn", points_earned=10),
        ],
        "stg_fact_customer_score": [
            score("C1", "Churn", 0, 0.9, score_bucket="High", is_actionable=True),
            score("C2", "Churn", 0, 0.5, score_bucket="Medium"),
            score("C3", "Churn", 0, 0.1, score_bucket="Low"),
            score(None, "Churn", 0, 0.2, score_bucket="Low"),
        ],
    }


def event(
    key: str, who: str | None, when: str, source: str = APP, **more: object
) -> dict:
    """One product event."""
    return {
        "event_id": key,
        "source_system": source,
        "user_id": who,
        "event_type": "login",
        "event_timestamp": f"{when} 10:00:00",
        **more,
    }


def usage() -> Rows:
    """One day of events, users in the week and month before, and sessions."""
    today = ago(20)
    return {
        "stg_dim_product_user": [
            {
                "user_id": f"U{n}",
                "source_system": APP,
                "plan_tier": "pro" if n == 1 else "free",
            }
            for n in range(1, 9)
        ],
        "stg_fact_user_session": [
            {
                "session_id": "S1",
                "source_system": APP,
                "user_id": "U1",
                "session_start": f"{today} 09:00:00",
                "session_end": f"{today} 09:02:00",
                "duration_seconds": 100,
                "event_count": 2,
            },
            {
                "session_id": "S2",
                "source_system": APP,
                "user_id": "U1",
                "session_start": f"{today} 11:00:00",
                "session_end": f"{today} 11:01:00",
                "duration_seconds": 50,
                "event_count": 1,
            },
            {
                "session_id": "S9",
                "source_system": APP,
                "user_id": "U2",
                "session_start": f"{today} 12:00:00",
                "session_end": None,
                "duration_seconds": 999,
                "event_count": 9,
            },
        ],
        "stg_fact_user_event": [
            event("E1", "U1", today, session_id="S1"),
            event("E2", "U1", today, session_id="S1"),
            event("E3", "U1", today, session_id="S2"),
            event("E4", "U2", today),
            event("E5", None, today),
            event("E6", "U5", ago(26)),
            event("E7", "U6", ago(27)),
            event("E8", "U7", ago(49)),
            event("E9", "U8", ago(50)),
        ],
    }


def retention() -> Rows:
    """Cohorts forty and five days old, and a user who returns after a long absence."""
    return {
        "stg_fact_user_event": [
            event("R1", "U1", ago(40)),
            event("R2", "U1", ago(39)),
            event("R3", "U1", ago(33)),
            event("R4", "U1", ago(10)),
            event("R5", "U2", ago(40)),
            event("R6", None, ago(40)),
            event("R7", "U3", ago(200)),
            event("R8", "U3", ago(60)),
            event("R9", "U3", ago(59)),
            event("R10", "U4", ago(5)),
            event("R11", "U4", ago(4)),
        ]
    }


def features() -> Rows:
    """Two features used in the case month, one of them a month before and again three before."""

    def use(key: str, who: str, back: int, kind: str) -> dict:
        return event(key, who, month_date(back, 10)[:10], FEAT, event_type=kind)

    return {
        "stg_dim_event_type": [
            {
                "event_type_id": kind,
                "source_system": FEAT,
                "event_name": kind,
                "feature_category": "core",
                "display_name": kind.title(),
            }
            for kind in ("export", "share")
        ],
        "stg_dim_product_user": [
            {"user_id": name, "source_system": FEAT, "plan_tier": tier}
            for name, tier in (("V1", "pro"), ("V2", "free"), ("V7", "free"))
        ],
        "stg_fact_user_event": [
            use("F1", "V1", 0, "export"),
            use("F2", "V1", 0, "export"),
            use("F3", "V2", 0, "export"),
            use("F4", "V1", 0, "share"),
            use("F5", "V7", 0, "login"),
            use("F6", "V1", 1, "export"),
            use("F7", "V1", 3, "export"),
        ],
    }


def stock() -> Rows:
    """One product in two shops on one day, and its sales, waste and counts."""

    def count(place: str, **more: object) -> dict:
        return {
            "product_id": "P1",
            "location_id": place,
            "snapshot_date": day(0),
            "date_key": int(day(0).replace("-", "")),
            **more,
        }

    return {
        "stg_dim_product": [{"product_id": "P1", "product_name": "Loaf"}],
        "stg_fact_inventory": [
            count(
                "L1",
                ending_inventory_qty=20,
                ending_inventory_value=40,
                sold_qty=60,
                received_qty=10,
                waste_qty=5,
                is_out_of_stock=False,
                is_below_reorder_point=True,
                stock_status="Low Stock",
                days_of_supply=2,
            ),
            count(
                "L2",
                ending_inventory_qty=0,
                ending_inventory_value=0,
                sold_qty=20,
                received_qty=0,
                waste_qty=0,
                is_out_of_stock=True,
                is_below_reorder_point=True,
                stock_status="Out of Stock",
                days_of_supply=0,
            ),
        ],
    }


def check_all(run: Run) -> None:
    """Every report, against the figures worked out in the cases above."""
    check(
        "dt_customer_loyalty_daily: points, tier moves by rank, customers and churn",
        rows(
            run,
            "select total_points_earned, total_points_redeemed, net_points_issued,"
            " total_qualifying_spend, total_activity_value, active_loyalty_customers,"
            " tier_change_count, tier_upgrade_count, tier_downgrade_count,"
            " churn_scored_customers, high_churn_risk_count, medium_churn_risk_count,"
            " low_churn_risk_count, actionable_customers, avg_churn_score,"
            " high_churn_risk_rate, points_redemption_rate from dt_customer_loyalty_daily"
            f" where report_date = date '{day(0)}'",
        ),
        [(60, 20, 40, 100, 5, 4, 3, 2, 1, 3, 1, 1, 1, 1, 0.5, 0.33, 0.33)],
    )
    check(
        "dt_product_usage_daily: users in the day, week and month; sessions that ended",
        rows(
            run,
            "select dau, wau, mau, total_events, daily_sessions,"
            " avg_session_duration_seconds, avg_events_per_session, stickiness_pct"
            f" from dt_product_usage_daily where activity_date = date '{ago(20)}'",
        ),
        [(2, 3, 5, 4, 2, 75, 1.5, 40)],
    )
    check(
        "dt_product_usage_daily: no session time on a day with no sessions",
        rows(
            run,
            "select avg_session_duration_seconds from dt_product_usage_daily"
            f" where activity_date = date '{ago(26)}'",
        ),
        [(None,)],
    )
    check(
        "dt_user_retention_daily: cohorts by first day ever; days not yet passed are empty",
        rows(
            run,
            "select cohort_date, cohort_size, retained_day1, retained_day7,"
            " retained_day14, retained_day30, retention_day1_pct, retention_day7_pct,"
            f" retention_day30_pct from dt_user_retention_daily where source_system = 'app' and cohort_date in (date '{ago(40)}', date '{ago(5)}') order by 1",
        ),
        [
            (ago(40), 2, 1, 1, 0, 1, 50, 50, 50),
            (ago(5), 1, 1, None, None, None, 100, None, None),
        ],
    )
    first, before, three = (
        month_date(0, 1)[:10],
        month_date(1, 1)[:10],
        month_date(3, 1)[:10],
    )
    check(
        "dt_feature_adoption_monthly: users, share of the month's users, and growth",
        rows(
            run,
            "select report_month, display_name, plan_tier, event_count, unique_users,"
            " mau, feature_penetration_pct, prior_month_unique_users,"
            " adoption_growth_pct from dt_feature_adoption_monthly order by 1, 2, 3",
        ),
        [
            (three, "Export", "pro", 1, 1, 1, 100, None, None),
            (before, "Export", "pro", 1, 1, 1, 100, None, None),
            (first, "Export", "free", 1, 1, 2, 50, None, None),
            (first, "Export", "pro", 2, 1, 1, 100, 1, 0),
            (first, "Share", "pro", 1, 1, 1, 100, None, None),
        ],
    )
    check(
        "dt_inventory_health_daily: stock by product across shops, rates and supply",
        rows(
            run,
            "select product_name, location_count, total_ending_qty, total_ending_value,"
            " total_sold_qty, total_waste_qty, out_of_stock_locations,"
            " below_reorder_locations, low_stock_locations, avg_days_of_supply,"
            " min_days_of_supply, out_of_stock_rate, reorder_alert_rate, waste_rate,"
            " sell_through_rate from dt_inventory_health_daily"
            f" where report_date = date '{day(0)}'",
        ),
        [("Loaf", 2, 20, 40, 80, 5, 1, 1, 1, 1, 0, 0.5, 0.5, 0.06, 0.8)],
    )


def merged(*cases: Rows) -> Rows:
    """The cases as one, with the rows of a shared table put together."""
    out: Rows = {}
    for case in cases:
        for table, found in case.items():
            out.setdefault(table, []).extend(found)
    return out


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([merged(loyalty(), usage(), retention(), features(), stock())])
    check_all(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
