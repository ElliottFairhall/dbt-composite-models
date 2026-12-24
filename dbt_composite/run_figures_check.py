"""Reports against hand-written cases, one domain at a time (testing plan T4).

Each expected figure is worked out from the rows below and from what the report says it
measures, not copied from what it returns. Customer service, email marketing,
engineering and locations. Run with the snowflake-codebase environment::

    python run_figures_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

import logging
import sys
from datetime import date, timedelta
from decimal import Decimal

from run_accounting_check import load
from run_reporting_check import create_all
from run_scenarios import CHECKS, FAILURES, Run, check

LOG = logging.getLogger("run_figures_check")
TODAY = date.today()
# A whole week, two to three weeks back: inside every 30 and 90 day window.
MONDAY = TODAY - timedelta(days=TODAY.weekday() + 14)
Rows = dict[str, list[dict[str, object]]]


def day(offset: int) -> str:
    """The date ``offset`` days after the case week's Monday."""
    return (MONDAY + timedelta(days=offset)).isoformat()


def at(offset: int, hour: int = 9) -> str:
    """A time on a day of the case week."""
    return f"{day(offset)} {hour:02d}:00:00"


def ago(days: int) -> str:
    """The date that many days before today."""
    return (TODAY - timedelta(days=days)).isoformat()


def key_of(value: str) -> int:
    """A date as a date key."""
    return int(value.replace("-", ""))


def ticket(key: str, agent: str | None, offset: int, **values: object) -> dict:
    """One support ticket; unsolved and not escalated unless said otherwise."""
    return {
        "ticket_id": key,
        "assigned_agent_id": agent,
        "created_timestamp": at(offset),
        "status": "Open",
        "is_solved": False,
        "is_closed": False,
        "is_escalated": False,
        "first_response_sla_breached": False,
        "resolution_sla_breached": False,
        "reopen_count": 0,
        **values,
    }


def customer_service() -> Rows:
    """Two agents, five live tickets and one deleted at source."""
    email = {"channel": "Email", "priority": "High"}
    chat = {"channel": "Chat", "priority": "Low"}
    return {
        "stg_dim_agent": [
            {"agent_id": "AG1", "agent_name": "Ana", "team_name": "Blue"},
            {"agent_id": "AG2", "agent_name": "Ben", "team_name": "Blue"},
        ],
        "stg_fact_support_ticket": [
            ticket(
                "T1",
                "AG1",
                0,
                **email,
                status="Closed",
                is_solved=True,
                is_closed=True,
                time_to_first_response_minutes=10,
                time_to_resolution_hours=4,
                total_handle_time_minutes=30,
                csat_score=5,
            ),
            ticket(
                "T2",
                "AG1",
                0,
                **email,
                is_escalated=True,
                first_response_sla_breached=True,
                reopen_count=1,
                time_to_first_response_minutes=30,
                total_handle_time_minutes=10,
            ),
            ticket(
                "T3",
                "AG1",
                2,
                **chat,
                status="Resolved",
                is_solved=True,
                reopen_count=2,
                time_to_first_response_minutes=20,
                time_to_resolution_hours=8,
                total_handle_time_minutes=20,
                csat_score=3,
            ),
            ticket(
                "T4",
                "AG2",
                7,
                **chat,
                status="Pending",
                time_to_first_response_minutes=60,
                total_handle_time_minutes=40,
            ),
            ticket("T5", None, 7, **email),
            ticket("T6", "AG1", 0, **email, is_solved=True, is_deleted=True),
        ],
    }


def send(key: str, campaign: str, offset: int, **flags: object) -> dict:
    """One email to one person, delivered unless said otherwise."""
    return {
        "message_id": key,
        "profile_id": f"P-{key}",
        "campaign_id": campaign,
        "send_date": day(offset),
        "is_delivered": True,
        "is_opened": False,
        "is_clicked": False,
        "is_unsubscribed": False,
        "is_bounced": False,
        "is_spam": False,
        "source_system": "mail",
        **flags,
    }


def snapshot(list_id: str, days: int, total: int, *counts: int) -> dict:
    """One day of a list: new, unsubscribed, bounced, spam, cleaned."""
    new, gone, bounced, spam, cleaned = counts
    return {
        "list_id": list_id,
        "snapshot_date": ago(days),
        "total_subscribers": total,
        "new_subscribers": new,
        "unsubscribes": gone,
        "bounces": bounced,
        "spam_complaints": spam,
        "cleaned_count": cleaned,
        "source_system": "mail",
    }


def email_marketing() -> Rows:
    """An automated flow, a broadcast, a deleted send and two mailing lists."""
    mail = {"source_system": "mail"}
    return {
        "stg_dim_email_flow": [{"flow_id": "F1", "flow_name": "Welcome", **mail}],
        "stg_dim_email_campaign": [
            # an automated campaign's list reference is its flow
            {
                "campaign_id": "C1",
                "campaign_type": "automated",
                "list_id": "F1",
                **mail,
            },
            {
                "campaign_id": "C2",
                "campaign_type": "broadcast",
                "list_id": "L1",
                **mail,
            },
        ],
        "stg_dim_email_list": [
            {"list_id": "L1", "list_name": "News", **mail},
            {"list_id": "L2", "list_name": "Offers", **mail},
        ],
        "stg_fact_email_send": [
            send(
                "m1",
                "C1",
                0,
                is_opened=True,
                is_clicked=True,
                order_id="O-mail-1",
                revenue_attributed=30,
            ),
            send("m2", "C1", 0, is_opened=True, is_unsubscribed=True),
            send("m3", "C1", 0),
            send("m4", "C1", 0, is_delivered=False, is_bounced=True),
            send("m5", "C1", 1, is_opened=True),
            send(
                "m6",
                "C1",
                0,
                is_opened=True,
                is_clicked=True,
                order_id="O-mail-2",
                revenue_attributed=999,
                is_deleted=True,
            ),
            send("m7", "C2", 0, order_id="O-mail-3", revenue_attributed=10),
            send("m8", "C2", 0, is_spam=True),
        ],
        "stg_fact_list_snapshot": [
            snapshot("L1", 40, 900, 100, 50, 0, 0, 0),
            snapshot("L1", 10, 1000, 20, 10, 5, 1, 4),
            snapshot("L1", 2, 1000, 5, 2, 1, 1, 0),
            snapshot("L2", 2, 100, 0, 6, 0, 0, 0),
        ],
    }


def deployment(key: str, environment: str, status: str, **values: object) -> dict:
    """One deployment of the first repository."""
    return {
        "deployment_id": key,
        "source_system": "git",
        "repo_id": "R1",
        "environment": environment,
        "status": status,
        "deployed_at": at(1),
        "rollback_flag": False,
        **values,
    }


def pull_request(
    key: str, created: int, review: str | None, merged: str | None
) -> dict:
    """One pull request of the first repository."""
    return {
        "pr_id": key,
        "source_system": "git",
        "repo_id": "R1",
        "status": "merged" if merged else "open",
        "created_at": at(created),
        "first_review_at": review,
        "merged_at": merged,
    }


def issue(key: str, kind: str, resolved: int | None, **values: object) -> dict:
    """One issue raised on the Monday."""
    return {
        "issue_id": key,
        "source_system": "git",
        "repo_id": "R1",
        "issue_type": kind,
        "created_at": at(0),
        "resolved_at": None if resolved is None else at(resolved),
        **values,
    }


def engineering() -> Rows:
    """One busy team, one idle team, and one deployment deleted at source."""
    repo = {"source_system": "git", "is_archived": False}
    sprint = {"sprint_id": "S1", "sprint_name": "Sprint 1"}
    return {
        "stg_dim_repository": [
            {"repo_id": "R1", "team_name": "Core", **repo},
            {"repo_id": "R2", "team_name": "Web", **repo},
        ],
        "stg_fact_deployment": [
            deployment("D1", "production", "success"),
            deployment("D2", "production", "failed", rollback_flag=True),
            deployment("D3", "staging", "success"),
            deployment("D4", "production", "failed", is_deleted=True),
        ],
        "stg_fact_pull_request": [
            pull_request("P1", 0, at(0, 11), at(1)),
            pull_request("P2", 1, at(1, 13), at(3)),
            pull_request("P3", 2, None, None),
        ],
        "stg_fact_issue": [
            issue("I1", "incident", 1),
            issue("I2", "incident", None),
            issue("I3", "bug", None, story_points=3, **sprint),
            issue("I4", "story", 2, story_points=5, **sprint),
            issue("I5", "bug", 4, story_points=2, **sprint),
        ],
    }


def order(key: str, line: int, quantity: int, amount: int, **values: object) -> dict:
    """One order line taken at the shop."""
    return {
        "order_id": key,
        "order_line_number": line,
        "location_id": "LOC1",
        "order_channel": "POS",
        "order_timestamp": at(2, 12),
        "quantity": quantity,
        "unit_price": amount / quantity,
        "line_total_amount": amount,
        **values,
    }


def target(value: int, lower: int, upper: int, start: str) -> dict:
    """One sales target for the shop."""
    return {
        "location_id": "LOC1",
        "date_key": key_of(day(0)),
        "target_type": "Sales",
        "target_subtype": "Monthly",
        "target_currency_code": "GBP",
        "target_value": value,
        "threshold_lower": lower,
        "threshold_upper": upper,
        "effective_start_date": start,
    }


def locations() -> Rows:
    """One shop with two targets, two shop orders, an online one and a deleted line."""
    return {
        "stg_dim_location": [
            {
                "location_id": "LOC1",
                "location_name": "Hub",
                "region": "North",
                "city": "Leeds",
                "square_footage": 200,
            }
        ],
        "stg_fact_location_target": [
            target(100, 50, 500, ago(60)),
            target(300, 80, 600, ago(30)),
        ],
        "stg_fact_order": [
            order("O1", 1, 2, 20),
            order("O1", 2, 1, 30),
            order("O2", 1, 3, 50),
            order("O3", 1, 1, 70, order_channel="Online"),
            order("O4", 1, 1, 90, is_deleted=True),
            order("O5", 1, 1, 40, order_status="Cancelled"),
        ],
    }


def plain(value: object) -> object:
    """Numbers to two places, dates as text, everything else as it is."""
    if isinstance(value, bool) or value is None:
        return value
    if isinstance(value, int | float | Decimal):
        return round(float(value), 2)
    return str(value)[:10] if hasattr(value, "isoformat") else value


def rows(run: Run, sql: str) -> list[tuple[object, ...]]:
    """The rows of a query, ready to compare."""
    return [tuple(plain(v) for v in row) for row in run.query(sql)]


def check_customer_service(run: Run) -> None:
    """Deleted tickets count nowhere; open means not closed or resolved."""
    check(
        "dt_agent_performance: totals, averages and rates by agent",
        rows(
            run,
            "select agent_name, total_tickets, resolved_tickets, escalated_tickets,"
            " avg_handle_time_minutes, avg_first_response_minutes, avg_csat_score,"
            " resolution_rate, escalation_rate from dt_agent_performance order by 1",
        ),
        [
            ("Ana", 3, 2, 1, 20, 20, 4, 0.67, 0.33),
            ("Ben", 1, 0, 0, 40, 60, None, 0, 0),
        ],
    )
    check(
        "dt_agent_performance_weekly: the same, by week raised",
        rows(
            run,
            "select report_week, agent_name, tickets_assigned, tickets_solved,"
            " resolution_rate, avg_first_response_minutes, avg_resolution_hours,"
            " avg_csat_score, sla_breaches from dt_agent_performance_weekly"
            " order by 1, 2",
        ),
        [
            (day(0), "Ana", 3, 2, 0.67, 20, 6, 4, 1),
            (day(7), "Ben", 1, 0, 0, 60, None, None, 0),
        ],
    )
    check(
        "dt_ticket_backlog: open tickets and their age",
        rows(run, "select ticket_id, days_open from dt_ticket_backlog order by 1"),
        [
            ("T2", (TODAY - MONDAY).days),
            ("T4", (TODAY - MONDAY).days - 7),
            ("T5", (TODAY - MONDAY).days - 7),
        ],
    )
    check(
        "dt_ticket_metrics_daily: by day, channel and priority",
        rows(
            run,
            "select report_date, channel, tickets_created, tickets_solved,"
            " tickets_closed, tickets_escalated, avg_first_response_minutes,"
            " avg_resolution_hours, avg_csat_score, sla_breaches_first_response,"
            " total_reopens from dt_ticket_metrics_daily order by 1, 2",
        ),
        [
            (day(0), "Email", 2, 1, 1, 1, 20, 4, 5, 1, 1),
            (day(2), "Chat", 1, 1, 0, 0, 20, 8, 3, 0, 2),
            (day(7), "Chat", 1, 0, 0, 0, 60, None, None, 0, 0),
            (day(7), "Email", 1, 0, 0, 0, None, None, None, 0, 0),
        ],
    )


def check_email_marketing(run: Run) -> None:
    """A send deleted at source counts in no report."""
    check(
        "dt_email_flow_performance: totals and rates of the flow",
        rows(
            run,
            "select flow_id, active_days, campaign_count, total_sends,"
            " total_deliveries, total_unique_opens, total_unique_clicks,"
            " total_unsubscribes, total_bounces, total_conversions, total_revenue,"
            " open_rate, click_rate, click_to_open_rate, revenue_per_email"
            " from dt_email_flow_performance",
        ),
        [("F1", 2, 1, 5, 4, 3, 1, 1, 1, 1, 30, 0.75, 0.25, 0.33, 7.5)],
    )
    check(
        "vw_email_programme_summary: each type and its share",
        rows(
            run,
            "select campaign_type, total_sends, total_deliveries, total_spam_complaints,"
            " total_revenue, bounce_rate, send_share_pct, revenue_share_pct"
            " from vw_email_programme_summary order by 1",
        ),
        [
            ("automated", 5, 4, 0, 30, 0.2, 71.43, 75),
            ("broadcast", 2, 2, 1, 10, 0, 28.57, 25),
        ],
    )
    check(
        "dt_email_list_health: the last snapshot and the last 30 days",
        rows(
            run,
            "select list_id, last_snapshot_date, total_subscribers, daily_net_change,"
            " new_subscribers_30d, unsubscribes_30d, net_growth_30d,"
            " unsubscribe_rate_30d_pct, list_health_rating"
            " from dt_email_list_health order by 1",
        ),
        [
            ("L1", ago(2), 1000, 2, 25, 12, 3, 1.2, "good"),
            ("L2", ago(2), 100, -6, 0, 6, -6, 6, "poor"),
        ],
    )


def check_engineering(run: Run) -> None:
    """Change failure is of production deployments; deleted ones are left out."""
    check(
        "dt_dora_metrics_weekly: deployments, lead time and recovery",
        rows(
            run,
            "select week_start, team_name, total_deployments, successful_prod_deploys,"
            " failed_prod_deploys, rollback_count, change_failure_rate_pct,"
            " avg_lead_time_hours, avg_time_to_first_review_hours, prs_merged,"
            " incident_count, avg_mttr_hours from dt_dora_metrics_weekly",
        ),
        [(day(0), "Core", 3, 1, 1, 1, 50, 36, 3, 2, 2, 24)],
    )
    check(
        "dt_sprint_velocity: points committed and completed",
        rows(
            run,
            "select sprint_id, team_name, sprint_start_date, sprint_end_date,"
            " total_issues, committed_points, completed_points, resolved_count,"
            " bug_count, bugs_resolved, completion_rate_pct, bug_ratio_pct,"
            " avg_cycle_time_days, avg_bug_cycle_time_days from dt_sprint_velocity",
        ),
        [("S1", "Core", day(0), day(4), 3, 10, 7, 2, 2, 1, 70, 66.67, 3, 4)],
    )
    check(
        "vw_engineering_team_scorecard: every team, busy or not",
        rows(
            run,
            "select team_name, total_prs, prs_merged, avg_cycle_time_hours,"
            " prod_deployments, change_failure_rate_pct, rollbacks, open_bugs,"
            " incidents, avg_mttr_hours from vw_engineering_team_scorecard order by 1",
        ),
        [
            ("Core", 3, 2, 36, 2, 50, 1, 1, 2, 24),
            ("Web", 0, 0, None, 0, None, 0, 0, 0, None),
        ],
    )


def check_locations(run: Run) -> None:
    """Targets total by month; shop sales leave out online and deleted lines."""
    check(
        "dt_location_performance: the month's targets",
        rows(
            run,
            "select location_name, region, target_type, target_currency_code,"
            " target_record_count, total_target_value, avg_target_value,"
            " min_target_value, max_target_value, threshold_lower, threshold_upper,"
            " earliest_effective_date, latest_effective_date"
            " from dt_location_performance",
        ),
        [
            (
                "Hub",
                "North",
                "Sales",
                "GBP",
                2,
                400,
                200,
                100,
                300,
                50,
                600,
                ago(60),
                "9999-12-31",
            )
        ],
    )
    check(
        "dt_store_performance_weekly: shop takings for the week",
        rows(
            run,
            "select report_week, location_name, total_revenue, transaction_count,"
            " units_sold, revenue_per_sqft, avg_transaction_value"
            " from dt_store_performance_weekly",
        ),
        [(day(0), "Hub", 100, 2, 6, 0.5, 50)],
    )


def build(cases: list[Rows]) -> Run:
    """Build from the cases and create the reports."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None, reporting=False)
    load(run, {table: rows_ for case in cases for table, rows_ in case.items()})
    check("every domain builds", run.dbt("seed", 1) and run.dbt("run", 1), True)
    run.variables["reporting"] = True
    check("the reports compile", run.dbt("compile", 1), True)
    check("every report is created", create_all(run)[1], {})
    return run


def result() -> int:
    """Log the count of checks passed and return the exit code."""
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([customer_service(), email_marketing(), engineering(), locations()])
    check_customer_service(run)
    check_email_marketing(run)
    check_engineering(run)
    check_locations(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
