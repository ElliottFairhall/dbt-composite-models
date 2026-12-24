"""The sales pipeline, forecast, velocity and activity reports against hand-written cases.

Part of testing plan T4. The cases sit in the last whole month, with the busy
week starting on its first Monday on or after the 8th. Run with the
snowflake-codebase environment::

    python run_sales_figures_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from datetime import date, timedelta

from run_figures_check import Rows, build, result, rows
from run_hiring_support_figures_check import MONTH
from run_product_analytics_figures_check import merged
from run_scenarios import Run, check

FIRST_DAY = MONTH
MON = MONTH.replace(day=8) + timedelta(days=(7 - MONTH.replace(day=8).weekday()) % 7)
LAST_DAY = MONTH.replace(day=28)
NEXT = (MONTH + timedelta(days=40)).replace(day=10)
SRC = "crm"


def stamp(when: date, hour: int = 10) -> str:
    """A time on a day."""
    return f"{when.isoformat()} {hour:02d}:00:00"


def snap(when: date, opp: str, **more: object) -> dict:
    """One opportunity on one day's snapshot; open unless said otherwise."""
    return {
        "snapshot_date": when.isoformat(),
        "opportunity_id": opp,
        "stage_id": "S1",
        "currency_code": "USD",
        "is_open": True,
        "is_closed": False,
        "is_won": False,
        "close_date": LAST_DAY.isoformat(),
        "source_system": SRC,
        **more,
    }


def pipeline() -> Rows:
    """Four opportunities forecast or not, two won, a stage nobody knows, and exchange rates."""
    won = {"is_open": False, "is_closed": True, "is_won": True, "stage_id": "S3"}
    return {
        "stg_fact_exchange_rate": [
            {
                "rate_date": when.isoformat(),
                "from_currency_code": "GBP",
                "to_currency_code": "USD",
                "rate_type": "Average",
                "exchange_rate": rate,
            }
            for when, rate in ((FIRST_DAY, 1.5), (MON, 1.8))
        ],
        "stg_dim_opportunity_stage": [
            {
                "stage_id": "S1",
                "stage_name": "Qualify",
                "stage_order": 1,
                "default_probability_pct": 20,
                "source_system": SRC,
            },
            {
                "stage_id": "S2",
                "stage_name": "Negotiate",
                "stage_order": 2,
                "default_probability_pct": 60,
                "source_system": SRC,
            },
            {
                "stage_id": "S3",
                "stage_name": "Closed Won",
                "stage_order": 3,
                "default_probability_pct": 100,
                "source_system": SRC,
            },
        ],
        "stg_fact_pipeline_snapshot_daily": [
            *(
                snap(
                    day_,
                    "O1",
                    currency_code="GBP",
                    amount=100,
                    weighted_amount=80,
                    probability_pct=80,
                    forecast_category="Commit",
                    days_to_close=19,
                )
                for day_ in (FIRST_DAY, MON)
            ),
            snap(
                LAST_DAY,
                "O1",
                currency_code="GBP",
                amount=100,
                weighted_amount=100,
                probability_pct=100,
                forecast_category="Commit",
                actual_close_date=(MON + timedelta(days=1)).isoformat(),
                **won,
            ),
            *(
                snap(
                    day_,
                    "O2",
                    stage_id="S2",
                    amount=50,
                    weighted_amount=25,
                    probability_pct=50,
                    forecast_category="Best Case",
                    days_to_close=24,
                )
                for day_ in (FIRST_DAY, MON, LAST_DAY)
            ),
            snap(
                MON,
                "O3",
                amount=30,
                weighted_amount=6,
                probability_pct=20,
                forecast_category="Pipeline",
            ),
            snap(
                LAST_DAY,
                "O3",
                amount=30,
                weighted_amount=30,
                probability_pct=100,
                forecast_category="Pipeline",
                actual_close_date=(MON + timedelta(days=2)).isoformat(),
                **won,
            ),
            *(
                snap(
                    day_,
                    "O4",
                    amount=70,
                    weighted_amount=14,
                    probability_pct=20,
                    forecast_category="Pipeline",
                    close_date=NEXT.isoformat(),
                )
                for day_ in (FIRST_DAY, MON, LAST_DAY)
            ),
            snap(
                LAST_DAY,
                "O5",
                stage_id="S2",
                currency_code="GBP",
                amount=40,
                weighted_amount=20,
                probability_pct=50,
                forecast_category="Pipeline",
                close_date=NEXT.isoformat(),
            ),
            snap(
                LAST_DAY,
                "O6",
                stage_id="S9",
                amount=10,
                weighted_amount=5,
                probability_pct=50,
                forecast_category="Pipeline",
                close_date=NEXT.isoformat(),
            ),
        ],
        "stg_dim_opportunity": [
            {
                "opportunity_id": "O1",
                "owner_id": "E1",
                "amount": 100,
                "is_won": True,
                "currency_code": "GBP",
                "closed_date": (MON + timedelta(days=1)).isoformat(),
                "close_date": LAST_DAY.isoformat(),
                "source_system": SRC,
            },
            {
                "opportunity_id": "O3",
                "owner_id": "E2",
                "amount": 30,
                "is_won": True,
                "currency_code": "USD",
                "closed_date": (MON + timedelta(days=2)).isoformat(),
                "close_date": LAST_DAY.isoformat(),
                "source_system": SRC,
            },
            {
                "opportunity_id": "O7",
                "owner_id": "E3",
                "amount": 40,
                "is_won": True,
                "currency_code": "USD",
                "closed_date": (MON + timedelta(days=8)).isoformat(),
                "close_date": LAST_DAY.isoformat(),
                "source_system": SRC,
            },
            {
                "opportunity_id": "O2",
                "owner_id": "E1",
                "amount": 50,
                "is_won": False,
                "currency_code": "USD",
                "close_date": LAST_DAY.isoformat(),
                "source_system": SRC,
            },
        ],
    }


def changes() -> Rows:
    """Stage moves in the month: a first move into a stage, and three from one stage to another."""

    def move(
        opp: str, when: date, before: str | None, after: str, days: int | None
    ) -> dict:
        return {
            "opportunity_id": opp,
            "change_timestamp": stamp(when),
            "from_stage_id": before,
            "to_stage_id": after,
            "days_in_previous_stage": days,
            "source_system": SRC,
        }

    return {
        "stg_fact_opportunity_stage_change": [
            move("O1", FIRST_DAY.replace(day=2), None, "S1", None),
            move("O1", FIRST_DAY.replace(day=7), "S1", "S2", 5),
            move("O2", FIRST_DAY.replace(day=17), "S1", "S2", 15),
            move("O3", FIRST_DAY.replace(day=21), "S1", "S2", 4),
        ]
    }


def activities() -> Rows:
    """Calls, an email and a meeting by two reps and by an owner nobody knows."""

    def act(
        key: str, owner: str | None, kind: str, offset: int, **more: object
    ) -> dict:
        return {
            "activity_id": key,
            "owner_id": owner,
            "activity_type": kind,
            "activity_category": "Outbound",
            "activity_timestamp": stamp(MON + timedelta(days=offset)),
            "is_completed": True,
            "is_overdue": False,
            "source_system": SRC,
            **more,
        }

    return {
        "stg_dim_employee": [
            {
                "employee_id": "E1",
                "full_name": "Alice Ames",
                "department": "Sales",
                "source_system": SRC,
            },
            {
                "employee_id": "E2",
                "full_name": "Ben Bell",
                "department": "Sales",
                "source_system": SRC,
            },
            {
                "employee_id": "E3",
                "full_name": "Cara Cole",
                "department": "Sales",
                "source_system": SRC,
            },
        ],
        "stg_fact_sales_activity": [
            act(
                "A1", "E1", "Call", 1, call_duration_seconds=60, call_result="Connected"
            ),
            act(
                "A2",
                "E1",
                "Call",
                1,
                call_duration_seconds=120,
                is_completed=False,
                is_overdue=True,
            ),
            act("A3", "E1", "Email", 2, is_email_opened=True),
            act("A4", "E1", "Meeting", 2, meeting_duration_minutes=30),
            act("A5", "E2", "Call", 2, call_duration_seconds=30),
            act("A6", None, "Email", 1, is_completed=False),
        ],
    }


def week(offset: int) -> str:
    """The Monday of the week that many days after the busy week's Monday."""
    when = MON + timedelta(days=offset)
    return (when - timedelta(days=when.weekday())).isoformat()


def check_all(run: Run) -> None:
    """Every report, against the figures worked out in the cases above."""
    check(
        "dt_pipeline_summary: the latest day by stage, in dollars, an unknown stage kept",
        rows(
            run,
            "select stage_name, opportunity_count, total_amount, total_weighted_amount,"
            " avg_amount_per_opportunity from dt_pipeline_summary order by stage_order"
            " nulls last, stage_name",
        ),
        [
            ("Qualify", 1, 70, 14, 70),
            ("Negotiate", 2, 122, 61, 61),
            ("Closed Won", 2, 210, 210, 105),
            ("Unknown stage", 1, 10, 5, 10),
        ],
    )
    check(
        "dt_forecast_accuracy: the month's start forecast against what closed, once each",
        rows(
            run,
            "select forecast_category, open_opportunity_count, total_pipeline_amount,"
            " total_forecast_amount, avg_win_probability, won_deal_count,"
            " actual_won_revenue, forecast_variance, forecast_accuracy_rate"
            " from dt_forecast_accuracy order by 1",
        ),
        [
            ("Best Case", 1, 50, 25, 50, 0, 0, 25, 0),
            ("Commit", 1, 150, 120, 80, 1, 180, -60, 1.5),
            ("Unforecast", 0, 0, 0, None, 1, 30, -30, None),
        ],
    )
    check(
        "dt_sales_velocity: the move into a first stage counts, with days in the stage left",
        rows(
            run,
            "select from_stage, to_stage, transition_count, avg_days_in_stage,"
            " min_days_in_stage, max_days_in_stage from dt_sales_velocity"
            " order by from_stage",
        ),
        [
            ("(new)", "Qualify", 1, None, None, None),
            ("Qualify", "Negotiate", 3, 8, 4, 15),
        ],
    )
    check(
        "dt_activity_metrics: the month's activities by type, an unowned one kept",
        rows(
            run,
            "select department, activity_type, total_activities, completed_activities,"
            " overdue_activities, connected_calls, avg_call_duration_seconds,"
            " avg_meeting_duration_minutes, emails_opened, completion_rate"
            " from dt_activity_metrics order by 1, 2",
        ),
        [
            ("Sales", "Call", 3, 2, 1, 1, 70, None, 0, 0.67),
            ("Sales", "Email", 1, 1, 0, 0, None, None, 1, 1),
            ("Sales", "Meeting", 1, 1, 0, 0, None, 30, 0, 1),
            ("Unassigned", "Email", 1, 0, 0, 0, None, None, 0, 0),
        ],
    )
    check(
        "dt_sales_activity_metrics: a rep's week of activity and wins, each rep listed once",
        rows(
            run,
            "select report_week, rep_name, call_count, email_count, meeting_count,"
            " total_activities, won_deal_count, won_revenue, activities_per_won_deal"
            " from dt_sales_activity_metrics order by 1, 2",
        ),
        [
            (week(0), "Alice Ames", 2, 1, 1, 4, 1, 180, 4),
            (week(0), "Ben Bell", 1, 0, 0, 1, 1, 30, 1),
            (week(0), "Unassigned", 0, 1, 0, 1, 0, 0, None),
            (week(8), "Cara Cole", 0, 0, 0, 0, 1, 40, 0),
        ],
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([merged(pipeline(), changes(), activities())])
    check_all(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
