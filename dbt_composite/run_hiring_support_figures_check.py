"""The support, hiring and sales pipeline analytics reports against hand-written cases.

Part of testing plan T4. The hiring cases sit in the last whole month and its
neighbours, so that the monthly reports compare calendar months whatever day
this runs. Run with the snowflake-codebase environment::

    python run_hiring_support_figures_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from datetime import date, timedelta

import run_figures_check as base
from run_figures_check import TODAY, Rows, build, day, result, rows, ticket
from run_figures_check import at as at_
from run_scenarios import Run, check

MONTH = (TODAY.replace(day=1) - timedelta(days=1)).replace(day=1)
base.MONDAY = MONTH


def month_date(back: int, number: int, hour: int = 9) -> str:
    """The ``number``th of the month ``back`` months before the case month."""
    year, month = MONTH.year, MONTH.month - back
    while month < 1:
        year, month = year - 1, month + 12
    return f"{date(year, month, number).isoformat()} {hour:02d}:00:00"


def days_between(start: str, end: str) -> int:
    """Whole days from one timestamp to another."""
    return (date.fromisoformat(end[:10]) - date.fromisoformat(start[:10])).days


def support() -> Rows:
    """Three tickets on one day and one on the next."""
    solved = {"is_solved": True, "is_open": False, "first_response_timestamp": at_(0)}
    return {
        "stg_fact_support_ticket": [
            ticket(
                "S1",
                "A1",
                0,
                **solved,
                priority="Urgent",
                status="Resolved",
                time_to_first_response_minutes=10,
                time_to_resolution_hours=4,
                total_handle_time_minutes=30,
                csat_score=5,
                is_escalated=True,
                is_reopened=True,
                reopen_count=1,
                is_first_ticket=True,
                agent_touch_count=2,
            ),
            ticket(
                "S2",
                "A1",
                0,
                priority="High",
                is_open=True,
                first_response_timestamp=at_(0),
                time_to_first_response_minutes=50,
                first_response_sla_breached=True,
                agent_touch_count=1,
            ),
            ticket(
                "S3",
                "A1",
                0,
                **solved,
                priority="Low",
                status="Resolved",
                time_to_first_response_minutes=30,
                time_to_resolution_hours=8,
                total_handle_time_minutes=50,
                csat_score=2,
                agent_touch_count=3,
                resolution_sla_breached=True,
            ),
            ticket("S4", "A1", 1, priority="Medium", is_open=True),
        ]
    }


def hiring() -> Rows:
    """Four applications in the case month, three earlier ones, two jobs and two channels."""

    def application(key: str, job: str, who: str, applied: str, **stages: str) -> dict:
        return {
            "application_id": key,
            "job_id": job,
            "candidate_id": who,
            "source_system": "ats",
            "applied_at": applied,
            "current_stage": "applied",
            **stages,
        }

    return {
        "stg_dim_job_opening": [
            {
                "job_id": "J1",
                "source_system": "ats",
                "department": "Engineering",
                "seniority_level": "senior",
            },
            {
                "job_id": "J2",
                "source_system": "ats",
                "department": "Sales",
                "seniority_level": "junior",
            },
        ],
        "stg_dim_candidate": [
            {
                "candidate_id": "K1",
                "source_system": "ats",
                "source_channel": "referral",
            },
            {
                "candidate_id": "K2",
                "source_system": "ats",
                "source_channel": "job board",
            },
        ],
        "stg_fact_application": [
            application(
                "P1",
                "J1",
                "K1",
                month_date(0, 3),
                current_stage="hired",
                screened_at=month_date(0, 4),
                phone_interview_at=month_date(0, 6),
                technical_at=month_date(0, 8),
                onsite_at=month_date(0, 10),
                offer_at=month_date(0, 12),
                hired_at=month_date(0, 14),
            ),
            application(
                "P2",
                "J1",
                "K2",
                month_date(0, 3),
                current_stage="rejected",
                screened_at=month_date(0, 5),
                rejected_at=month_date(0, 7),
            ),
            application(
                "P3",
                "J1",
                "K1",
                month_date(0, 4),
                current_stage="withdrawn",
                withdrawn_at=month_date(0, 5),
            ),
            application(
                "P4",
                "J2",
                "K2",
                month_date(0, 3),
                current_stage="hired",
                screened_at=month_date(0, 4),
                phone_interview_at=month_date(0, 5),
                technical_at=month_date(0, 6),
                onsite_at=month_date(0, 7),
                offer_at=month_date(0, 9),
                hired_at=month_date(0, 11),
            ),
            application(
                "P5",
                "J1",
                "K1",
                month_date(1, 10),
                current_stage="hired",
                offer_at=month_date(1, 15),
                hired_at=month_date(1, 20),
            ),
            application(
                "P6",
                "J1",
                "K2",
                month_date(1, 25),
                current_stage="hired",
                offer_at=month_date(0, 2),
                hired_at=month_date(0, 5),
            ),
            application(
                "P7",
                "J1",
                "K1",
                month_date(3, 10),
                current_stage="hired",
                offer_at=month_date(3, 15),
                hired_at=month_date(3, 20),
            ),
        ],
    }


def pipeline() -> Rows:
    """Open and closed deals in pounds, dollars and no currency on one day."""
    today = {"snapshot_date": day(0)}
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
        "stg_fact_pipeline_snapshot_daily": [
            {
                **today,
                "opportunity_id": "O1",
                "amount": 100,
                "currency_code": "GBP",
                "is_open": True,
                "is_closed": False,
                "is_won": False,
            },
            {
                **today,
                "opportunity_id": "O2",
                "amount": 50,
                "currency_code": "USD",
                "is_open": True,
                "is_closed": False,
                "is_won": False,
            },
            {
                **today,
                "opportunity_id": "O3",
                "amount": 200,
                "currency_code": None,
                "is_open": False,
                "is_closed": True,
                "is_won": True,
            },
            {
                **today,
                "opportunity_id": "O4",
                "amount": 10,
                "currency_code": "USD",
                "is_open": False,
                "is_closed": True,
                "is_won": False,
            },
        ],
    }


def check_support(run: Run) -> None:
    """A day's tickets, with the rates and averages as asked."""
    check(
        "dt_support_metrics_daily: a day's tickets, times, service levels and satisfaction",
        rows(
            run,
            "select report_date, tickets_created, tickets_open, tickets_solved,"
            " urgent_tickets, high_priority_tickets, low_priority_tickets,"
            " new_customers_contacting, tickets_escalated, tickets_reopened,"
            " avg_first_response_minutes, avg_resolution_hours,"
            " median_resolution_hours, avg_handle_time_minutes,"
            " first_response_sla_breaches, resolution_sla_breaches,"
            " first_response_sla_compliance_rate, resolution_sla_compliance_rate,"
            " csat_responses, avg_csat_score, csat_positive_count,"
            " csat_negative_count, csat_response_rate, escalation_rate, reopen_rate,"
            " avg_reopen_count, avg_agent_touches from dt_support_metrics_daily"
            " order by 1",
        ),
        [
            (
                day(0),
                3,
                1,
                2,
                1,
                1,
                1,
                1,
                1,
                1,
                30,
                6,
                6,
                40,
                1,
                1,
                0.67,
                0.5,
                2,
                3.5,
                1,
                1,
                0.67,
                0.33,
                0.33,
                0.33,
                2,
            ),
            (
                day(1),
                1,
                1,
                0,
                0,
                0,
                0,
                0,
                0,
                0,
                None,
                None,
                None,
                None,
                0,
                0,
                0,
                0,
                0,
                None,
                0,
                0,
                0,
                0,
                0,
                0,
                None,
            ),
        ],
    )


def check_hiring(run: Run) -> None:
    """Funnels by application day, hires by hire month, sources by application month."""
    check(
        "dt_hiring_funnel_daily: how far each day's applications got, and the rates",
        rows(
            run,
            "select activity_date, department, total_applications, reached_screen,"
            " reached_phone, reached_technical, reached_onsite, received_offer,"
            " hired, rejected, withdrawn, screen_conversion_pct, phone_conversion_pct,"
            " offer_accept_rate_pct, overall_conversion_pct from dt_hiring_funnel_daily"
            f" where activity_date >= date '{month_date(0, 1)[:10]}' order by 1, 2",
        ),
        [
            (
                month_date(0, 3)[:10],
                "Engineering",
                2,
                2,
                1,
                1,
                1,
                1,
                1,
                1,
                0,
                100,
                50,
                100,
                50,
            ),
            (
                month_date(0, 3)[:10],
                "Sales",
                1,
                1,
                1,
                1,
                1,
                1,
                1,
                0,
                0,
                100,
                100,
                100,
                100,
            ),
            (
                month_date(0, 4)[:10],
                "Engineering",
                1,
                0,
                0,
                0,
                0,
                0,
                0,
                0,
                1,
                0,
                None,
                None,
                0,
            ),
        ],
    )
    late = days_between(month_date(1, 25), month_date(0, 5))
    late_offer = days_between(month_date(1, 25), month_date(0, 2))
    first = {"this": 11, "offer": 9}
    mean = (first["this"] + late) / 2
    low, high = sorted((first["this"], late))
    p75 = low + 0.75 * (high - low)
    p90 = low + 0.9 * (high - low)
    prior = 10
    check(
        "dt_time_to_hire_monthly: hires counted in the month they were made",
        rows(
            run,
            "select month_start, department, seniority_level, total_hires,"
            " avg_days_to_hire, p50_days_to_hire, p75_days_to_hire, p90_days_to_hire,"
            " avg_days_to_first_screen, avg_days_to_offer, avg_days_offer_to_hire,"
            " prior_month_avg_days_to_hire, days_to_hire_change_pct"
            " from dt_time_to_hire_monthly order by 1, 2",
        ),
        [
            (
                month_date(3, 1)[:10],
                "Engineering",
                "senior",
                1,
                10,
                10,
                10,
                10,
                None,
                5,
                5,
                None,
                None,
            ),
            (
                month_date(1, 1)[:10],
                "Engineering",
                "senior",
                1,
                10,
                10,
                10,
                10,
                None,
                5,
                5,
                None,
                None,
            ),
            (
                month_date(0, 1)[:10],
                "Engineering",
                "senior",
                2,
                mean,
                mean,
                p75,
                p90,
                1,
                (first["offer"] + late_offer) / 2,
                (2 + 3) / 2,
                prior,
                (mean - prior) / prior * 100,
            ),
            (
                month_date(0, 1)[:10],
                "Sales",
                "junior",
                1,
                8,
                8,
                8,
                8,
                1,
                6,
                2,
                None,
                None,
            ),
        ],
    )
    check(
        "dt_recruiting_source_monthly: applications by channel, outcomes and growth",
        rows(
            run,
            "select month_start, source_channel, department, applications, hires,"
            " rejections, withdrawals, offers_made, unique_roles_filled,"
            " avg_days_to_hire, hire_rate_pct, offer_accept_rate_pct,"
            " prior_month_applications, application_growth_pct"
            " from dt_recruiting_source_monthly where month_start >="
            f" date '{month_date(1, 1)[:10]}' order by 1, 2, 3",
        ),
        [
            (
                month_date(1, 1)[:10],
                "job board",
                "Engineering",
                1,
                1,
                0,
                0,
                1,
                1,
                late,
                100,
                100,
                None,
                None,
            ),
            (
                month_date(1, 1)[:10],
                "referral",
                "Engineering",
                1,
                1,
                0,
                0,
                1,
                1,
                10,
                100,
                100,
                None,
                None,
            ),
            (
                month_date(0, 1)[:10],
                "job board",
                "Engineering",
                1,
                0,
                1,
                0,
                0,
                0,
                None,
                0,
                0,
                1,
                0,
            ),
            (
                month_date(0, 1)[:10],
                "job board",
                "Sales",
                1,
                1,
                0,
                0,
                1,
                1,
                8,
                100,
                100,
                None,
                None,
            ),
            (
                month_date(0, 1)[:10],
                "referral",
                "Engineering",
                2,
                1,
                0,
                1,
                1,
                1,
                11,
                50,
                100,
                1,
                100,
            ),
        ],
    )


def check_pipeline(run: Run) -> None:
    """Pipeline value in dollars; a deal with no currency is in dollars."""
    check(
        "dt_sales_pipeline_snapshot: open value in dollars, the win rate and coverage",
        rows(
            run,
            "select open_pipeline_value, open_opportunity_count, avg_open_deal_size,"
            " cumulative_win_rate, pipeline_coverage_ratio_vs_1m_target"
            f" from dt_sales_pipeline_snapshot where report_date = date '{day(0)}'",
        ),
        [(200, 2, 100, 0.5, 0)],
    )


def skipper() -> Rows:
    """One candidate who went from the screen to the onsite and was hired, with no phone or technical stage; one still at the screen."""
    return {
        "stg_dim_job_opening": [
            {"job_id": "J1", "source_system": "ats", "department": "Engineering"}
        ],
        "stg_dim_candidate": [{"candidate_id": "K1", "source_system": "ats"}],
        "stg_fact_application": [
            {
                "application_id": "S1",
                "job_id": "J1",
                "candidate_id": "K1",
                "source_system": "ats",
                "applied_at": month_date(0, 3),
                "current_stage": "hired",
                "screened_at": month_date(0, 4),
                "onsite_at": month_date(0, 8),
                "offer_at": month_date(0, 10),
                "hired_at": month_date(0, 12),
            },
            {
                "application_id": "S2",
                "job_id": "J1",
                "candidate_id": "K1",
                "source_system": "ats",
                "applied_at": month_date(0, 3),
                "current_stage": "screen",
                "screened_at": month_date(0, 5),
            },
        ],
    }


def check_skipped_stages(run: Run) -> None:
    """A stage skipped is still reached; rates divide by the stage before."""
    check(
        "dt_hiring_funnel_daily: a candidate who skipped two stages is counted at each of them",
        rows(
            run,
            "select total_applications, reached_screen, reached_phone, reached_technical,"
            " reached_onsite, received_offer, hired, screen_conversion_pct,"
            " phone_conversion_pct, technical_conversion_pct, onsite_conversion_pct,"
            " offer_conversion_pct, offer_accept_rate_pct, overall_conversion_pct"
            " from dt_hiring_funnel_daily",
        ),
        [(2, 2, 1, 1, 1, 1, 1, 100, 50, 100, 100, 100, 100, 50)],
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([support(), hiring(), pipeline()])
    check_support(run)
    check_hiring(run)
    check_pipeline(run)
    check_skipped_stages(build([skipper()]))
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
