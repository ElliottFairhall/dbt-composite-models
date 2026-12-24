"""The customer reports against hand-written cases (testing plan T4).

Two members, their loyalty activity, scores and orders. Run with the
snowflake-codebase environment::

    python run_customer_figures_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from run_figures_check import TODAY, Rows, ago, at, build, day, key_of, result, rows
from run_scenarios import Run, check


def customer(key: str, **values: object) -> dict:
    """One customer."""
    return {"customer_id": key, "source_system": "crm", **values}


def membership(key: str, owner: str, tier: str, **values: object) -> dict:
    """One membership of the rewards programme."""
    return {
        "membership_id": key,
        "customer_id": owner,
        "program_name": "Rewards",
        "program_type": "points",
        "membership_tier": tier,
        "source_system": "crm",
        **values,
    }


def activity(member: str, owner: str, kind: str, **values: object) -> dict:
    """One loyalty event on the case Monday."""
    return {
        "membership_id": member,
        "customer_id": owner,
        "date_key": key_of(day(0)),
        "activity_type": kind,
        "points_earned": 0,
        "points_redeemed": 0,
        "qualifying_spend_amount": 0,
        "activity_value_amount": 0,
        **values,
    }


def score(owner: str, kind: str, offset: int, value: float, **values: object) -> dict:
    """One model score of a customer."""
    return {
        "customer_id": owner,
        "score_type": kind,
        "score_date": day(offset),
        "score_value": value,
        "model_run_id": f"run-{offset}",
        "model_version": "v1",
        "is_actionable": False,
        **values,
    }


def order_line(key: str, line: int, owner: str, total: int, points: int) -> dict:
    """One line of an order; the total is the whole order's, as the feed gives it."""
    return {
        "order_id": key,
        "order_line_number": line,
        "customer_id": owner,
        "order_timestamp": at(0, 12),
        "order_total_amount": total,
        "loyalty_points_earned": points,
        "loyalty_points_redeemed": 0,
    }


def members() -> Rows:
    """An active and a lapsed customer, and a third deleted at source."""
    return {
        "stg_dim_customer": [
            customer(
                "C1",
                full_name="Cat",
                total_lifetime_value=400,
                recency_days=10,
                customer_since_date=f"{TODAY.year - 2}-01-15",
            ),
            customer(
                "C2",
                full_name="Dan",
                total_lifetime_value=0,
                recency_days=200,
                customer_since_date=ago(0),
            ),
            customer("C3", full_name="Eve", is_deleted=True),
        ],
        "stg_dim_membership": [
            membership(
                "M1",
                "C1",
                "Gold",
                membership_status="Active",
                points_balance=100,
                member_lifetime_value=400,
                auto_renew=True,
                is_paid_membership=True,
            ),
            membership(
                "M2",
                "C2",
                "Silver",
                membership_status="Cancelled",
                points_balance=50,
                member_lifetime_value=100,
                auto_renew=False,
                is_paid_membership=False,
            ),
            membership("M3", "C2", "Gold", points_balance=999, is_deleted=True),
        ],
    }


def events() -> Rows:
    """Three live loyalty events, churn scores and three order lines."""
    return {
        "stg_fact_membership_activity": [
            activity(
                "M1",
                "C1",
                "Earn",
                points_earned=50,
                qualifying_spend_amount=20,
                activity_value_amount=20,
                tier_name_before="Silver",
                tier_name_after="Gold",
            ),
            activity("M1", "C1", "Redeem", points_redeemed=30),
            activity("M2", "C2", "Earn", points_earned=10),
            activity("M1", "C1", "Bonus", points_earned=999, is_deleted=True),
        ],
        "stg_fact_customer_score": [
            score("C1", "Churn", 0, 0.9, score_bucket="High"),
            score("C1", "Churn", 1, 0.2, score_bucket="Low"),
            score("C2", "Churn", 0, 0.8, score_bucket="High", is_actionable=True),
            score("C2", "Churn", 2, 0.1, score_bucket="Low", is_deleted=True),
        ],
        "stg_fact_order": [
            order_line("O1", 1, "C1", 60, 4),
            order_line("O1", 2, "C1", 60, 2),
            order_line("O2", 1, "C2", 25, 1),
            # a cancelled order is not money spent
            {**order_line("O3", 1, "C1", 500, 50), "order_status": "Cancelled"},
        ],
    }


def check_customers(run: Run) -> None:
    """One row a live customer; only the latest churn score counts."""
    check(
        "dt_customer_lifetime_value: value, standing and value a year",
        rows(
            run,
            "select customer_id, clv, churn_risk_status, annual_value"
            " from dt_customer_lifetime_value order by 1",
        ),
        [("C1", 400, "Active", 200), ("C2", 0, "Churned", 0)],
    )
    check(
        "dt_churn_risk: the latest score of each customer",
        rows(
            run,
            "select risk_segment, customer_count, avg_churn_score,"
            " actionable_customer_count, actionable_rate from dt_churn_risk order by 1",
        ),
        [("High", 1, 0.8, 1, 1), ("Low", 1, 0.2, 0, 0)],
    )
    check(
        "dt_membership_status_snapshot: live memberships only",
        rows(
            run,
            "select membership_tier, membership_status, member_count,"
            " total_points_balance, total_member_ltv, auto_renew_members,"
            " paid_member_count, active_member_count"
            " from dt_membership_status_snapshot order by 1",
        ),
        [
            ("Gold", "Active", 1, 100, 400, 1, 1, 1),
            ("Silver", "Cancelled", 1, 50, 100, 0, 0, 0),
        ],
    )
    check(
        "vw_stg_membership_status: one row a live membership",
        rows(
            run,
            "select membership_tier, points_balance, member_lifetime_value"
            " from vw_stg_membership_status order by 1",
        ),
        [("Gold", 100, 400), ("Silver", 50, 100)],
    )


def check_loyalty(run: Run) -> None:
    """A day's spend counts once, however many events or order lines it has."""
    check(
        "vw_stg_loyalty_activity: one row a live event",
        rows(
            run,
            "select points_earned, points_redeemed, qualifying_spend_amount"
            " from vw_stg_loyalty_activity order by 1, 2",
        ),
        [(0, 30, 0), (10, 0, 0), (50, 0, 20)],
    )
    check(
        "dt_membership_activity_daily: totals by kind of event",
        rows(
            run,
            "select activity_type, points_earned, points_redeemed,"
            " qualifying_spend_amount, tier_changes, activity_count"
            " from dt_membership_activity_daily order by 1",
        ),
        [("Earn", 60, 0, 20, 1, 2), ("Redeem", 0, 30, 0, 0, 1)],
    )
    check(
        "dt_loyalty_summary: the month's points by tier",
        rows(
            run,
            "select membership_tier, active_members, total_points_earned,"
            " total_points_redeemed, net_points_issued, total_qualifying_spend,"
            " total_activity_events, earn_event_count, redeem_event_count,"
            " avg_points_per_earn, avg_points_per_redeem"
            " from dt_loyalty_summary order by 1",
        ),
        [
            ("Gold", 1, 50, 30, 20, 20, 2, 1, 1, 50, 30),
            ("Silver", 1, 10, 0, 10, 0, 1, 1, 0, 10, None),
        ],
    )
    check(
        "dt_member_engagement: points, spend and order points of the day",
        rows(
            run,
            "select membership_tier, points_earned, points_redeemed, earning_events,"
            " redemption_events, tier_changes, member_spend, order_points_earned"
            " from dt_member_engagement order by 1",
        ),
        [("Gold", 50, 30, 1, 1, 1, 60, 6), ("Silver", 10, 0, 1, 0, 0, 25, 1)],
    )
    check(
        "vw_membership_engagement_scorecard: the month and redemption rate",
        rows(
            run,
            "select membership_tier, member_spend, order_points_earned,"
            " redemption_rate from vw_membership_engagement_scorecard order by 1",
        ),
        [("Gold", 60, 6, 0.6), ("Silver", 25, 1, 0)],
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([members(), events()])
    check_customers(run)
    check_loyalty(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
