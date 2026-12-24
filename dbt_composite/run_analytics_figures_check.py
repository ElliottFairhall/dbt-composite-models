"""The email, engineering and marketing return analytics reports against hand-written cases.

Part of testing plan T4. The cases sit mid-month, so that the monthly reports never
straddle a month end whatever day this runs. Run with the snowflake-codebase environment::

    python run_analytics_figures_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from datetime import date, timedelta

import run_figures_check as base
from run_figures_check import (
    TODAY,
    Rows,
    ago,
    at,
    build,
    day,
    email_marketing,
    engineering,
    issue,
    result,
    rows,
)
from run_scenarios import Run, check


def anchor() -> date:
    """The first Monday on or after the 8th of last month: a week wholly inside it."""
    first = (TODAY.replace(day=1) - timedelta(days=1)).replace(day=8)
    return first + timedelta(days=(7 - first.weekday()) % 7)


base.MONDAY = anchor()
OLD_WEEK = (
    date.fromisoformat(day(-62))
    - timedelta(days=date.fromisoformat(day(-62)).weekday())
).isoformat()
FIRST = date(base.MONDAY.year, base.MONDAY.month, 1).isoformat()
OLD_MONTH = date.fromisoformat(day(-62)).replace(day=1).isoformat()


def email_cases() -> Rows:
    """The email cases with named campaigns."""
    case = email_marketing()
    case["stg_dim_email_campaign"] = [
        {
            "campaign_id": "C1",
            "campaign_name": "Welcome",
            "campaign_type": "automated",
            "list_id": "F1",
            "source_system": "mail",
        },
        {
            "campaign_id": "C2",
            "campaign_name": "News",
            "campaign_type": "broadcast",
            "list_id": "L1",
            "source_system": "mail",
        },
    ]
    return case


def engineering_cases() -> Rows:
    """The engineering cases with severities, changed lines, a web team incident and an old one."""
    case = engineering()
    prs = case["stg_fact_pull_request"]
    prs[0].update(lines_added=10, lines_removed=5)
    prs[1].update(lines_added=20, lines_removed=10)
    issues = case["stg_fact_issue"]
    issues[0]["incident_severity"] = "P1"
    issues[1]["incident_severity"] = "P3"
    issues += [
        issue("I6", "incident", 1, repo_id="R2", incident_severity="P2"),
        issue(
            "I7",
            "incident",
            None,
            created_at=at(-62),
            resolved_at=at(-60),
            incident_severity="P2",
        ),
        issue(
            "I8",
            "incident",
            None,
            created_at=at(-540),
            resolved_at=at(-538),
            incident_severity="P2",
        ),
    ]
    return case


def returns() -> Rows:
    """Ad spend in pounds and dollars, and three first orders: one cancelled, one unknown."""
    ad = {"performance_date": day(0), "platform": "google", "conversions": 5}
    first = {
        "order_timestamp": at(0, 12),
        "order_line_number": 1,
        "is_first_order": True,
    }
    return {
        "stg_fact_exchange_rate": [
            {
                "rate_date": day(0),
                "from_currency_code": "GBP",
                "to_currency_code": "USD",
                "rate_type": "Average",
                "exchange_rate": 1.5,
            }
        ],
        "stg_dim_location": [{"location_id": "LOC1", "location_name": "Hub"}],
        "stg_fact_location_target": [
            {
                "location_id": "LOC1",
                "date_key": 20200101,
                "target_type": "Sales",
                "target_subtype": "Monthly",
                "target_currency_code": "USD",
                "target_value": value,
                "threshold_lower": lower,
                "threshold_upper": upper,
                "effective_start_date": start,
                "effective_end_date": end,
            }
            for value, lower, upper, start, end in (
                (100, 50, 150, ago(100), ago(70)),
                (300, 100, 250, ago(10), None),
            )
        ],
        "stg_fact_ad_performance_daily": [
            {
                **ad,
                "performance_date": ago(300),
                "ad_id": "A9",
                "currency_code": "USD",
                "spend_amount": 5,
                "revenue_amount": 20,
            },
            {
                **ad,
                "ad_id": "A1",
                "currency_code": "GBP",
                "spend_amount": 100,
                "revenue_amount": 300,
            },
            {
                **ad,
                "ad_id": "A2",
                "currency_code": "USD",
                "spend_amount": 50,
                "revenue_amount": 100,
            },
        ],
        "stg_fact_order": [
            {**first, "order_id": "F1", "customer_id": "C1"},
            {
                **first,
                "order_id": "F2",
                "customer_id": "C2",
                "order_status": "Cancelled",
            },
            {**first, "order_id": "F3", "customer_id": None},
        ],
        "stg_dim_customer": [
            {"customer_id": "C1", "source_system": "crm"},
            {"customer_id": "C2", "source_system": "crm"},
        ],
    }


def check_email(run: Run) -> None:
    """A first day has no earlier day to compare with."""
    check(
        "dt_email_campaign_daily: a day's totals and the change from the day before",
        rows(
            run,
            "select campaign_name, send_date, sends, deliveries, unique_opens,"
            " revenue_attributed, revenue_per_email, prior_revenue_per_email,"
            " rpe_change from dt_email_campaign_daily order by 1, 2",
        ),
        [
            ("News", day(0), 2, 2, 0, 10, 5, None, None),
            ("Welcome", day(0), 4, 3, 2, 30, 10, None, None),
            ("Welcome", day(1), 1, 1, 1, 0, 0, 10, -10),
        ],
    )
    check(
        "dt_email_list_health_daily: rates on the day before's subscribers, or the day's own",
        rows(
            run,
            "select list_name, snapshot_date, prior_total_subscribers,"
            " net_subscriber_change, growth_rate_pct, unsubscribe_rate_pct,"
            " health_rating from dt_email_list_health_daily order by 1, 2",
        ),
        [
            ("News", ago(40), None, 50, 5.56, 5.56, "poor"),
            ("News", ago(10), 900, 1, 0.11, 1.11, "good"),
            ("News", ago(2), 1000, 2, 0.2, 0.2, "good"),
            ("Offers", ago(2), None, -6, -6, 6, "poor"),
        ],
    )
    check(
        "dt_email_programme_monthly: totals by kind, and each month's shares",
        rows(
            run,
            "select campaign_type, sum(sends), sum(deliveries), sum(revenue_attributed),"
            " max(revenue_per_email) from dt_email_programme_monthly"
            " group by 1 order by 1",
        ),
        [("automated", 5, 4, 30, 7.5), ("broadcast", 2, 2, 10, 5)],
    )
    check(
        "dt_email_programme_monthly: shares of each month add up to 100",
        rows(
            run,
            "select distinct round(s, 2) from (select month_start,"
            " sum(send_share_pct) s from dt_email_programme_monthly group by 1)",
        ),
        [(100,)],
    )


def check_dora(run: Run) -> None:
    """Teams with only incidents, or only old work, still have their rows."""
    check(
        "dt_dora_metrics_weekly: every team and week with activity",
        rows(
            run,
            "select week_start, team_name, total_deployments, change_failure_rate_pct,"
            " avg_lead_time_hours, prs_merged, incident_count, avg_mttr_hours"
            " from dt_dora_metrics_weekly order by 1, 2",
        ),
        [
            (OLD_WEEK, "Core", 0, None, None, 0, 1, 48),
            (day(0), "Core", 3, 50, 36, 2, 2, 24),
            (day(0), "Web", 0, None, None, 0, 1, 24),
        ],
    )
    check(
        "dt_dora_metrics_monthly: the month's deployments, lead time and recovery",
        rows(
            run,
            "select report_month, team_name, prod_deployments, prod_failures,"
            " rollbacks, change_failure_rate_pct, lead_time_p50_hours,"
            " lead_time_p75_hours, lead_time_p90_hours, prs_merged,"
            " incidents_resolved, mttr_hours from dt_dora_metrics_monthly order by 1, 2",
        ),
        [
            (day(-538)[:8] + "01", "Core", 0, 0, 0, None, None, None, None, 0, 1, 48),
            (
                date.fromisoformat(day(-60)).replace(day=1).isoformat(),
                "Core",
                0,
                0,
                0,
                None,
                None,
                None,
                None,
                0,
                1,
                48,
            ),
            (FIRST, "Core", 2, 1, 1, 50, 36, 42, 45.6, 2, 1, 24),
            (FIRST, "Web", 0, 0, 0, None, None, None, None, 0, 1, 24),
        ],
    )
    check(
        "dt_engineering_velocity_daily: a team's day of pull requests and deployments",
        rows(
            run,
            "select activity_date, total_prs, prs_merged, avg_merge_cycle_time_hours,"
            " avg_time_to_first_review_hours, total_lines_changed, total_deployments,"
            " prod_failures, change_failure_rate_pct, rollbacks"
            f" from dt_engineering_velocity_daily where activity_date >= date '{day(0)}'"
            " order by 1",
        ),
        [
            (day(0), 1, 1, 24, 2, 15, 0, 0, None, 0),
            (day(1), 1, 1, 48, 4, 30, 3, 1, 50, 1),
            (day(2), 1, 0, None, None, 0, 0, 0, None, 0),
        ],
    )


def check_incidents(run: Run) -> None:
    """The month before is the calendar month before, not the last with incidents."""
    check(
        "dt_incident_metrics_monthly: counts by severity, recovery and the month before",
        rows(
            run,
            "select report_month, team_name, total_incidents, p1_count, p3_count,"
            " resolved_count, open_incidents, resolution_rate_pct, mttr_hours,"
            " mttr_p1p2_hours, prior_month_incidents, incident_growth_pct"
            " from dt_incident_metrics_monthly order by 1, 2",
        ),
        [
            (
                day(-540)[:8] + "01",
                "Core",
                1,
                0,
                0,
                1,
                0,
                100,
                48,
                48,
                None,
                None,
            ),
            (OLD_MONTH, "Core", 1, 0, 0, 1, 0, 100, 48, 48, None, None),
            (FIRST, "Core", 2, 1, 1, 1, 1, 50, 24, 24, None, None),
            (FIRST, "Web", 1, 0, 0, 1, 0, 100, 24, 24, None, None),
        ],
    )
    check(
        "dt_jira_delivery_daily: a day's issues raised and resolved, either alone",
        rows(
            run,
            "select activity_date, team_name, issues_created, issues_resolved,"
            " story_points_created, story_points_completed, bugs_created,"
            " bugs_resolved, net_backlog_change from dt_jira_delivery_daily"
            f" where team_name = 'Core' and activity_date >= date '{day(0)}'"
            " order by 1",
        ),
        [
            (day(0), "Core", 5, 0, 10, 0, 2, 0, 5),
            (day(1), "Core", 0, 1, 0, 0, 0, 0, -1),
            (day(2), "Core", 0, 1, 0, 5, 0, 0, -1),
            (day(4), "Core", 0, 1, 0, 2, 0, 1, -1),
        ],
    )


def check_roi(run: Run) -> None:
    """Spend in dollars; a new customer is a known one with a first order that stood."""
    check(
        "dt_marketing_roi_daily: spend and revenue in dollars, new customers, cost per",
        rows(
            run,
            "select total_spend, attributed_revenue, new_customers, total_conversions,"
            " cac, roas, cpa from dt_marketing_roi_daily"
            f" where report_date = date '{day(0)}'",
        ),
        [(200, 550, 1, 10, 200, 2.75, 20)],
    )


def check_history(run: Run) -> None:
    """Old days, months and targets are kept, so that trends can be asked for."""
    check(
        "dt_marketing_roi_daily: a day nearly a year back is still there",
        rows(
            run,
            "select total_spend, attributed_revenue from dt_marketing_roi_daily"
            f" where report_date = date '{ago(300)}'",
        ),
        [(5, 20)],
    )
    month = lambda back: ago(back)[:8] + "01"  # noqa: E731
    check(
        "dt_location_targets_monthly: past months keep their target, with its band",
        rows(
            run,
            "select target_month, location_name, target_type, total_target_value,"
            " threshold_band_pct, currency_code from dt_location_targets_monthly"
            " order by 1",
        ),
        [
            (month(100), "Hub", "Sales", 100, 1, "USD"),
            (month(10), "Hub", "Sales", 300, 0.5, "USD"),
        ],
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([email_cases(), engineering_cases(), returns()])
    check_email(run)
    check_dora(run)
    check_incidents(run)
    check_roi(run)
    check_history(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
