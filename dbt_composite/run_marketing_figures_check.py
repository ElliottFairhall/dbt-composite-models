"""The marketing reports against hand-written cases (testing plan T4).

Two campaigns, two customers, their orders, promotions, touchpoints and memberships.
Run with the snowflake-codebase environment::

    python run_marketing_figures_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from run_customer_figures_check import activity, customer, membership
from run_figures_check import Rows, at, build, day, key_of, result, rows
from run_scenarios import Run, check


def campaign(key: str, name: str, category: str) -> dict:
    """One campaign sold through the web shop."""
    return {
        "campaign_id": key,
        "campaign_name": name,
        "campaign_category": category,
        "primary_platform": "Online",
        "source_system": "mkt",
    }


def event(key: str, owner: str, hour: int, *counts: int) -> dict:
    """One message: delivered, opened, clicked, converted, value and cost."""
    delivered, opened, clicked, converted, value, cost = counts
    return {
        "campaign_id": key,
        "customer_id": owner,
        "event_timestamp": at(0, hour),
        "event_type": "Email",
        "sent_count": 1,
        "delivered_count": delivered,
        "opened_count": opened,
        "clicked_count": clicked,
        "converted_count": converted,
        "conversion_value": value,
        "cost_amount": cost,
    }


def touch(key: str, owner: str, channel: str, value: int) -> dict:
    """One touch of a campaign."""
    return {
        "campaign_id": key,
        "customer_id": owner,
        "channel_id": channel,
        "session_id": f"{key}-{owner}-{channel}",
        "touchpoint_sequence": 1,
        "date_key": key_of(day(0)),
        "conversion_value": value,
    }


def line(key: str, number: int, owner: str | None, *money: int) -> dict:
    """One order line: quantity, price, discount, the order's total and cost."""
    quantity, price, discount, total, cost = money
    net = quantity * price - discount
    return {
        "order_id": key,
        "order_line_number": number,
        "customer_id": owner,
        "location_id": "LOC1",
        "order_channel": "Online",
        "order_timestamp": at(0, 12),
        "quantity": quantity,
        "unit_price": price,
        "line_discount_amount": discount,
        "line_tax_amount": 0,
        "line_total_amount": net,
        "line_cost_amount": cost,
        "line_profit_amount": net - cost,
        "order_total_amount": total,
    }


def applied(key: str, number: int, promotion: str, discount: int, points: int) -> dict:
    """A promotion applied to an order line."""
    return {
        "order_id": key,
        "order_line_number": number,
        "promotion_id": promotion,
        "discount_amount": discount,
        "loyalty_points_applied": points,
        "applied_timestamp": at(0, 12),
    }


def campaigns() -> Rows:
    """Two campaigns: three messages and three touches."""
    return {
        "stg_dim_campaign": [
            campaign("K1", "Spring", "Brand"),
            campaign("K2", "Clearance", "Sale"),
        ],
        "stg_fact_campaign_performance": [
            event("K1", "C1", 9, 1, 1, 1, 1, 100, 10),
            event("K1", "C2", 9, 1, 0, 0, 0, 0, 10),
            event("K2", "C1", 15, 0, 0, 0, 0, 0, 5),
        ],
        "stg_fact_customer_touchpoint": [
            touch("K1", "C1", "CH1", 20),
            touch("K1", "C1", "CH2", 30),
            touch("K1", "C2", "CH1", 0),
        ],
    }


def sales() -> Rows:
    """Web orders, one cancelled, one with no customer, and two promotions."""
    return {
        "stg_dim_location": [{"location_id": "LOC1", "location_name": "Hub"}],
        "stg_dim_promotion": [
            {"promotion_id": "P1", "promotion_name": "Ten off"},
            {"promotion_id": "P2", "promotion_name": "Extra"},
        ],
        "stg_fact_order": [
            line("O1", 1, "C1", 2, 20, 6, 58, 10),
            line("O1", 2, "C1", 1, 24, 0, 58, 8),
            line("O2", 1, "C2", 1, 25, 0, 25, 5),
            {**line("O3", 1, "C1", 1, 500, 0, 500, 1), "order_status": "Cancelled"},
            {**line("O4", 1, None, 1, 7, 0, 7, 1), "order_channel": "POS"},
        ],
        "stg_bridge_order_promotion": [
            applied("O1", 1, "P1", 4, 5),
            applied("O1", 1, "P2", 2, 0),
            applied("O3", 1, "P1", 50, 0),
        ],
    }


def people() -> Rows:
    """Two customers; the first holds a live and a cancelled membership."""
    held = {"interaction_timestamp": at(0), "source_system": "crm"}
    return {
        "stg_dim_customer": [customer("C1"), customer("C2")],
        "stg_dim_channel": [
            {
                "channel_code": "CH1",
                "channel_name": "Email",
                "channel_group": "Digital",
            },
        ],
        "stg_fact_customer_interaction": [
            {
                **held,
                "interaction_id": "N1",
                "customer_id": "C1",
                "channel_id": "CH1",
                "event_count": 2,
            },
            {
                **held,
                "interaction_id": "N2",
                "customer_id": None,
                "channel_id": "CH1",
                "event_count": 9,
            },
        ],
        "stg_dim_membership": [
            membership(
                "M1", "C1", "Gold", membership_status="Active", points_balance=100
            ),
            membership(
                "M0", "C1", "Silver", membership_status="Cancelled", points_balance=10
            ),
        ],
        "stg_fact_membership_activity": [
            activity("M1", "C1", "Earn", points_earned=50),
        ],
    }


def check_campaign_reports(run: Run) -> None:
    """Each message, touch and order counts once."""
    check(
        "dim_campaign__marketing: the campaigns and no unknown row",
        rows(run, "select campaign_id from dim_campaign__marketing order by 1"),
        [("K1",), ("K2",)],
    )
    check(
        "dt_campaign_engagement_daily: counts, rates and cost by campaign",
        rows(
            run,
            "select campaign_name, sent_count, delivered_count, open_count,"
            " click_count, conversion_count, conversion_value, cost_amount, open_rate,"
            " cost_per_revenue_dollar from dt_campaign_engagement_daily order by 1",
        ),
        [
            ("Clearance", 1, 0, 0, 0, 0, 0, 5, None, None),
            ("Spring", 2, 2, 1, 1, 1, 100, 20, 0.5, 0.2),
        ],
    )
    check(
        "dt_channel_spend_revenue: campaign figures by programme, orders by channel",
        rows(
            run,
            "select campaign_program, messages_sent, channel_spend,"
            " touchpoint_count, unique_customers_touched, touch_attributed_revenue,"
            " order_channel_revenue from dt_channel_spend_revenue"
            " where channel_name = 'Online' order by 1 nulls last",
        ),
        [
            ("Brand", 2, 20, 3, 2, 50, None),
            ("Sale", 1, 5, None, None, None, None),
            (None, None, None, None, None, None, 83),
        ],
    )
    check(
        "vw_marketing_channel_scorecard: the week's spend and order revenue",
        rows(
            run,
            "select sum(messages_sent), sum(channel_spend), sum(direct_order_revenue)"
            " from vw_marketing_channel_scorecard",
        ),
        [(3, 25, 83)],
    )
    check(
        "dt_promotion_performance: gross before discount, net after it once",
        rows(
            run,
            "select promotion_name, orders_with_promo, promo_units,"
            " gross_sales_with_promo, discount_amount, net_sales_after_discount,"
            " promo_cogs, promo_gross_profit, discount_rate, promo_roi"
            " from dt_promotion_performance order by 1",
        ),
        [
            ("Extra", 1, 2, 40, 2, 38, 10, 28, 0.05, 14),
            ("Ten off", 1, 2, 40, 4, 36, 10, 26, 0.1, 6.5),
        ],
    )


def check_customer_reports(run: Run) -> None:
    """One row a known customer, whatever they hold."""
    check(
        "dt_customer_marketing_360: orders, campaigns, promotions and membership",
        rows(
            run,
            "select customer_id, total_order_count, total_order_amount,"
            " total_order_margin, campaign_sent_count, campaign_cost_amount,"
            " last_campaign_name, promotion_application_count,"
            " promotion_discount_total, promotion_gross_sales, promotion_net_sales,"
            " current_membership_tier, lifetime_points_earned, total_interactions,"
            " preferred_channel_group from dt_customer_marketing_360 order by 1",
        ),
        [
            ("C1", 1, 58, 40, 2, 15, "Clearance", 2, 6, 40, 34, "Gold", 50, 2, "Email"),
            (
                "C2",
                1,
                25,
                20,
                1,
                10,
                "Spring",
                None,
                None,
                None,
                None,
                None,
                None,
                None,
                None,
            ),
        ],
    )
    check(
        "vw_customer_marketing_mart: engagement and recency",
        rows(
            run,
            "select customer_id, campaign_engagement_tier, recency_bucket"
            " from vw_customer_marketing_mart order by 1",
        ),
        [("C1", "Highly Engaged", "Active"), ("C2", "Low Engagement", "Active")],
    )


def check_staging_views(run: Run) -> None:
    """The listings hold known customers only."""
    check(
        "vw_stg_customer_campaigns: a row a message",
        rows(
            run,
            "select campaign_name, sent_count, cost_amount"
            " from vw_stg_customer_campaigns order by 1, 3",
        ),
        [("Clearance", 1, 5), ("Spring", 1, 10), ("Spring", 1, 10)],
    )
    check(
        "vw_stg_customer_interactions: known customers only",
        rows(
            run,
            "select channel_name, event_count, is_email, is_digital"
            " from vw_stg_customer_interactions",
        ),
        [("Email", 2, 1, 1)],
    )
    check(
        "vw_stg_customer_orders: a row a line and promotion, known customers",
        rows(
            run,
            "select order_id, line_total_amount, promo_discount_amount"
            " from vw_stg_customer_orders order by 1, 2, 3",
        ),
        [("O1", 24, 0), ("O1", 34, 2), ("O1", 34, 4), ("O2", 25, 0)],
    )
    check(
        "vw_stg_customer_membership: activity under its own membership",
        rows(
            run,
            "select membership_tier, points_earned"
            " from vw_stg_customer_membership order by 1",
        ),
        [("Gold", 50), ("Silver", None)],
    )


def one_week() -> Rows:
    """A Social campaign on two days of one week: C1 touched on both, C2 on the second."""
    return {
        "stg_dim_customer": [customer("C1"), customer("C2")],
        "stg_dim_campaign": [
            {**campaign("K3", "Reminders", "Loyalty"), "primary_platform": "Social"}
        ],
        "stg_fact_campaign_performance": [
            {**event("K3", "C1", 9, 0, 0, 0, 0, 0, 0), "sent_count": 0},
            {
                **event("K3", "C2", 9, 0, 0, 0, 0, 0, 0),
                "sent_count": 0,
                "event_timestamp": at(1, 9),
            },
        ],
        "stg_fact_customer_touchpoint": [
            touch("K3", "C1", "CH3", 0),
            {**touch("K3", "C1", "CH4", 0), "date_key": key_of(day(1))},
            {**touch("K3", "C2", "CH4", 0), "date_key": key_of(day(1))},
        ],
    }


def check_one_week(run: Run) -> None:
    """Unique customers by day and by week."""
    check(
        "dt_channel_spend_revenue: each day counts its own customers",
        rows(
            run,
            "select metric_date, touchpoint_count, unique_customers_touched"
            " from dt_channel_spend_revenue where channel_name = 'Social' order by 1",
        ),
        [(day(0), 1, 1), (day(1), 2, 2)],
    )
    check(
        "vw_marketing_channel_scorecard: a customer touched on two days is one customer in the week",
        rows(
            run,
            "select touchpoint_count, unique_customers_touched"
            " from vw_marketing_channel_scorecard where channel_name = 'Social'",
        ),
        [(3, 2)],
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([campaigns(), sales(), people()])
    check_campaign_reports(run)
    check_customer_reports(run)
    check_staging_views(run)
    check_one_week(build([one_week()]))
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
