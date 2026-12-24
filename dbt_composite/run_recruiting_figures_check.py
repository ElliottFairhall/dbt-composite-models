"""Pipeline health, source channels, hires by week and the recruiter scorecard against hand-written cases.

Part of testing plan T4. Written for the head of talent (is the pipeline healthy, which channels
work, how long does hiring take) and for recruiting managers (what each recruiter delivered in the
last thirty days). The pipeline cases sit in the last whole month and its neighbours; the
scorecard cases are counted back from today. Run with the snowflake-codebase environment::

    python run_recruiting_figures_check.py
"""

from __future__ import annotations

from datetime import date, timedelta

from run_figures_check import TODAY, Rows, build, result, rows
from run_hiring_support_figures_check import month_date
from run_scenarios import Run, check

SRC = "ats"


def when(back: int, number: int) -> str:
    """A time on a day of a month, a number of months back from the last whole month."""
    return month_date(back, number)


def ago(days: int) -> str:
    """A time that many days before today."""
    return f"{(TODAY - timedelta(days=days)).isoformat()} 09:00:00"


def monday(text: str) -> str:
    """The Monday of the week a time falls in, as text."""
    day = date.fromisoformat(text[:10])
    return (day - timedelta(days=day.weekday())).isoformat()


def application(
    key: str, job: str, who: str, applied: str, stage: str, **more: object
) -> dict:
    """One application, in a stage."""
    return {
        "application_id": key,
        "job_id": job,
        "candidate_id": who,
        "applied_at": applied,
        "current_stage": stage,
        "source_system": SRC,
        **more,
    }


def pipeline() -> Rows:
    """Ten applications over three months: one hired in full, one lost, some open, one for unknown people."""
    return {
        "stg_dim_job_opening": [
            {
                "job_id": "J1",
                "department": "Engineering",
                "seniority_level": "senior",
                "source_system": SRC,
            },
            {
                "job_id": "J2",
                "department": "Sales",
                "seniority_level": "junior",
                "source_system": SRC,
            },
        ],
        "stg_dim_candidate": [
            {"candidate_id": "K1", "source_channel": "referral", "source_system": SRC},
            {"candidate_id": "K2", "source_channel": "job board", "source_system": SRC},
        ],
        "stg_fact_application": [
            application(
                "A1",
                "J1",
                "K1",
                when(0, 3),
                "hired",
                screened_at=when(0, 4),
                phone_interview_at=when(0, 6),
                technical_at=when(0, 8),
                onsite_at=when(0, 10),
                offer_at=when(0, 12),
                hired_at=when(0, 14),
            ),
            application(
                "A2",
                "J1",
                "K2",
                when(0, 3),
                "rejected",
                screened_at=when(0, 5),
                rejected_at=when(0, 7),
            ),
            application(
                "A3", "J1", "K1", when(0, 3), "screening", screened_at=when(0, 6)
            ),
            application("A4", "J2", "K2", when(0, 3), "applied"),
            application(
                "A5", "JX", "K1", when(0, 3), "withdrawn", withdrawn_at=when(0, 9)
            ),
            application(
                "A6",
                "J1",
                "K1",
                when(1, 20),
                "technical",
                screened_at=when(1, 21),
                phone_interview_at=when(1, 22),
                technical_at=when(1, 23),
            ),
            application(
                "A7",
                "J1",
                "K2",
                when(2, 10),
                "hired",
                offer_at=when(2, 15),
                hired_at=when(2, 20),
            ),
            application("A8", "J2", "KX", when(0, 3), "applied"),
            application(
                "A9",
                "J1",
                "K1",
                when(0, 1),
                "hired",
                screened_at=when(0, 3),
                offer_at=when(0, 10),
                hired_at=when(0, 14),
            ),
            application(
                "A10",
                "JX",
                "K1",
                when(0, 5),
                "hired",
                offer_at=when(0, 18),
                hired_at=when(0, 20),
            ),
        ],
    }


def scorecard() -> Rows:
    """Two recruiters: one with hires in the window, one open pipeline outside it, one rejection."""

    def interview(
        key: str, app: str, days: int, submitted: bool, rec: str | None
    ) -> dict:
        return {
            "interview_id": key,
            "application_id": app,
            "scheduled_at": ago(days),
            "scorecard_submitted": submitted,
            "recommendation": rec,
            "source_system": SRC,
        }

    return {
        "stg_fact_application": [
            application(
                "S1",
                "J1",
                "K1",
                ago(10),
                "hired",
                recruiter_id="R1",
                offer_at=ago(8),
                hired_at=ago(4),
            ),
            application(
                "S2",
                "J1",
                "K1",
                ago(40),
                "hired",
                recruiter_id="R1",
                offer_at=ago(20),
                hired_at=ago(5),
            ),
            application("S3", "J1", "K1", ago(20), "screening", recruiter_id="R1"),
            application("S4", "J1", "K1", ago(60), "onsite", recruiter_id="R1"),
            application(
                "S5",
                "J1",
                "K1",
                ago(15),
                "rejected",
                recruiter_id="R2",
                rejected_at=ago(3),
            ),
            application("S6", "J1", "K1", ago(5), "applied"),
        ],
        "stg_fact_interview": [
            interview("I1", "S1", 9, True, "yes"),
            interview("I2", "S1", 8, True, "no"),
            interview("I3", "S3", 5, False, None),
        ],
    }


def check_pipeline(run: Run) -> None:
    """The pipeline's health by day, channel and week."""
    d3 = when(0, 3)[:10]
    check(
        "dt_pipeline_health_daily: open applications by stage apart from ended ones; rates from how far each got",
        rows(
            run,
            "select pipeline_date, department, total_applications, total_active, stage_applied,"
            " stage_screening, total_hired, total_rejected, total_withdrawn, reached_screen,"
            " reached_phone, reached_technical, reached_onsite, received_offer, screen_rate_pct,"
            " phone_pass_rate_pct, technical_pass_rate_pct, offer_accept_rate_pct,"
            " offer_conversion_rate_pct from dt_pipeline_health_daily order by 1, 2",
        ),
        [
            (
                when(2, 10)[:10],
                "Engineering",
                1,
                0,
                0,
                0,
                1,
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
                100,
                100,
            ),
            (
                when(1, 20)[:10],
                "Engineering",
                1,
                1,
                0,
                0,
                0,
                0,
                0,
                1,
                1,
                1,
                0,
                0,
                100,
                100,
                0,
                None,
                0,
            ),
            (
                when(0, 1)[:10],
                "Engineering",
                1,
                0,
                0,
                0,
                1,
                0,
                0,
                1,
                0,
                0,
                0,
                1,
                100,
                0,
                None,
                100,
                100,
            ),
            (
                d3,
                "Engineering",
                3,
                1,
                0,
                1,
                1,
                1,
                0,
                3,
                1,
                1,
                1,
                1,
                100,
                33.33,
                100,
                100,
                33.33,
            ),
            (d3, "Sales", 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, None, None, None, 0),
            (
                d3,
                "Unknown job",
                1,
                0,
                0,
                0,
                0,
                0,
                1,
                0,
                0,
                0,
                0,
                0,
                0,
                None,
                None,
                None,
                0,
            ),
            (
                when(0, 5)[:10],
                "Unknown job",
                1,
                0,
                0,
                0,
                1,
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
                100,
                100,
            ),
        ],
    )
    check(
        "dt_source_channel_monthly: a channel's applications and hires, the calendar month before as its comparison",
        rows(
            run,
            "select month_start, source_channel, applications, hires, rejections, withdrawals,"
            " hire_rate_pct, avg_days_to_hire, avg_days_to_offer, prior_month_applications,"
            " application_growth_pct from dt_source_channel_monthly order by 1, 2",
        ),
        [
            (when(2, 1)[:10], "job board", 1, 1, 0, 0, 100, 10, 5, 0, None),
            (when(1, 1)[:10], "referral", 1, 0, 0, 0, 0, None, None, 0, None),
            (when(0, 1)[:10], "Unknown channel", 1, 0, 0, 0, 0, None, None, 0, None),
            (when(0, 1)[:10], "job board", 2, 0, 1, 0, 0, None, None, 0, None),
            (when(0, 1)[:10], "referral", 5, 3, 0, 1, 60, 13, 10.33, 1, 400),
        ],
    )
    check(
        "dt_time_to_hire_weekly: hires in the week they were made, a hire for an unknown job kept",
        rows(
            run,
            "select week_start, department, source_channel, hires, avg_days_to_hire, p50_days_to_hire,"
            " p75_days_to_hire, avg_days_to_first_screen, avg_days_to_offer"
            " from dt_time_to_hire_weekly order by 1, 2",
        ),
        [
            (monday(when(2, 20)), "Engineering", "job board", 1, 10, 10, 10, None, 5),
            (monday(when(0, 14)), "Engineering", "referral", 2, 12, 12, 12.5, 1.5, 9),
            (monday(when(0, 20)), "Unknown job", "referral", 1, 15, 15, 15, None, 13),
        ],
    )


def check_scorecard(run: Run) -> None:
    """What each recruiter delivered in the last thirty days."""
    check(
        "vw_recruiter_scorecard: hires and rejections in the window, the whole open pipeline, rates empty when nothing to divide",
        rows(
            run,
            "select recruiter_id, applications_managed, hires, rejections, active_pipeline, hire_rate_pct,"
            " avg_days_to_hire, avg_days_to_offer, interviews_coordinated, scorecards_submitted,"
            " scorecard_submission_rate_pct, positive_recommendation_pct from vw_recruiter_scorecard"
            " order by 1",
        ),
        [
            ("R1", 2, 2, 0, 2, 100, 20.5, 11, 3, 2, 66.67, 50),
            ("R2", 1, 0, 1, 0, 0, None, None, 0, 0, None, None),
        ],
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    check_pipeline(build([pipeline()]))
    check_scorecard(build([{**pipeline(), **scorecard()}]))
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
