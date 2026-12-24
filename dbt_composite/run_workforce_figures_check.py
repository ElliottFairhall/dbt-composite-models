"""Labour, pay, reviews, training and survey reports against hand-written cases.

Part of testing plan T4. Written for the people who run the shifts and the payroll
(what labour cost, in which place and month, and what was paid in dollars), and
for HR (how reviews move, who has been trained and how engaged people are). All
the dates sit in the last whole month, with a second month before it for trends.
Run with the snowflake-codebase environment::

    python run_workforce_figures_check.py
"""

from __future__ import annotations

from datetime import date, timedelta

from run_figures_check import Rows, build, result, rows
from run_hiring_support_figures_check import MONTH
from run_product_analytics_figures_check import merged
from run_scenarios import Run, check

SRC = "hr"
PREVIOUS = (MONTH - timedelta(days=1)).replace(day=1)
FAR = (MONTH + timedelta(days=200)).isoformat()


def on(number: int, month: date = MONTH) -> date:
    """A day of a month."""
    return month.replace(day=number)


def key(number: int, month: date = MONTH) -> int:
    """A day of a month as a date key."""
    return int(on(number, month).strftime("%Y%m%d"))


def quarter(when: date) -> str:
    """The first day of the quarter a day is in, as text."""
    return date(when.year, 3 * ((when.month - 1) // 3) + 1, 1).isoformat()


def people() -> Rows:
    """Three staff in two departments, two places and the pound at 1.25 dollars on pay day."""
    return {
        "stg_dim_employee": [
            {
                "employee_id": "E1",
                "first_name": "Ada",
                "last_name": "Ames",
                "department": "Kitchen",
                "source_system": SRC,
            },
            {
                "employee_id": "E2",
                "first_name": "Ben",
                "last_name": "Bell",
                "department": "Kitchen",
                "source_system": SRC,
            },
            {
                "employee_id": "E3",
                "first_name": "Cy",
                "last_name": "Cole",
                "department": "Front",
                "source_system": SRC,
            },
        ],
        "stg_dim_location": [
            {
                "location_id": "L1",
                "location_name": "Hub",
                "location_type": "Shop",
                "source_system": SRC,
            },
            {
                "location_id": "L2",
                "location_name": "Annex",
                "location_type": "Shop",
                "source_system": SRC,
            },
        ],
        "stg_dim_currency": [
            {"currency_code": c, "source_system": SRC} for c in ("GBP", "USD")
        ],
        "stg_fact_exchange_rate": [
            {
                "rate_date": on(28).isoformat(),
                "from_currency_code": "GBP",
                "to_currency_code": "USD",
                "rate_type": "Average",
                "exchange_rate": 1.25,
            }
        ],
    }


def shifts() -> Rows:
    """Four shifts: two at the Hub, one nobody turned up for, one at a place we do not know."""

    def shift(
        number: str,
        who: str,
        place: str,
        when: int,
        counts: tuple[float, float, float, float],
    ) -> dict:
        planned, worked, extra, cost = counts
        return {
            "shift_id": number,
            "employee_id": who,
            "location_id": place,
            "date_key": key(when),
            "hours_scheduled": planned,
            "hours_worked": worked,
            "overtime_hours": extra,
            "wage_cost": cost,
            "source_system": SRC,
        }

    return {
        "stg_fact_shift_labor": [
            shift("S1", "E1", "L1", 3, (8, 8.5, 0.5, 100)),
            shift("S2", "E2", "L1", 3, (8, 8, 0, 80)),
            shift("S3", "E3", "L2", 3, (6, 0, 0, 0)),
            shift("S4", "E1", "L9", 4, (4, 4, 0, 40)),
        ]
    }


def payroll() -> Rows:
    """Pay slips: one in pounds, two in dollars, an earlier month for trends and someone unknown."""

    def slip(
        who: str,
        when: date,
        money: tuple[int, int, int, int, int, int | None, int],
        ccy: str = "USD",
    ) -> dict:
        gross, regular, extra, taxes, benefits, retirement, net = money
        return {
            "employee_id": who,
            "pay_period_start_date": (when - timedelta(days=14)).isoformat(),
            "pay_date_key": int(when.strftime("%Y%m%d")),
            "currency_id": ccy,
            "gross_pay": gross,
            "regular_pay": regular,
            "overtime_pay": extra,
            "total_taxes": taxes,
            "benefits_deduction": benefits,
            "retirement_deduction": retirement,
            "net_pay": net,
            "source_system": SRC,
        }

    return {
        "stg_fact_payroll_summary": [
            slip("E1", on(28), (1000, 900, 100, 200, 50, 50, 700), "GBP"),
            slip("E2", on(28), (800, 800, 0, 160, 40, None, 600)),
            slip("E3", on(28), (600, 600, 0, 100, 30, 20, 450)),
            slip("E1", on(28, PREVIOUS), (1000, 1000, 0, 200, 50, 50, 700)),
            slip("EX", on(28), (100, 100, 0, 15, 5, 0, 80)),
        ]
    }


def reviews() -> Rows:
    """Two reviews of one person a few weeks apart and one of another."""

    def review(who: str, when: int, rating: float, goals: float, kind: str) -> dict:
        return {
            "employee_id": who,
            "reviewer_employee_id": "E3",
            "review_date_key": key(when),
            "review_type": kind,
            "overall_rating": rating,
            "goal_completion_pct": goals,
            "source_system": SRC,
        }

    return {
        "stg_fact_performance_review": [
            review("E1", 5, 3, 60, "Mid-year"),
            review("E1", 20, 4, 80, "Annual"),
            review("E2", 10, 5, 100, "Annual"),
        ]
    }


def training() -> Rows:
    """Enrolments on two courses; one person unfinished, one unknown, one enrolled the month before."""

    def enrol(
        who: str,
        course: str,
        when: date,
        status: str,
        figures: tuple[float | None, int, bool],
    ) -> dict:
        score, minutes, passed = figures
        return {
            "employee_id": who,
            "course_id": course,
            "enrolled_date_key": int(when.strftime("%Y%m%d")),
            "status": status,
            "score": score,
            "time_spent_minutes": minutes,
            "passed": passed,
            "expires_date": FAR,
            "source_system": SRC,
        }

    return {
        "stg_dim_course": [
            {
                "course_id": "C1",
                "course_name": "Safety",
                "course_category": "Compliance",
                "duration_minutes": 60,
                "source_system": SRC,
            },
            {
                "course_id": "C2",
                "course_name": "Hygiene",
                "course_category": "Compliance",
                "duration_minutes": 30,
                "source_system": SRC,
            },
        ],
        "stg_fact_training_progress": [
            enrol("E1", "C1", on(3), "Completed", (90, 60, True)),
            enrol("E2", "C1", on(3), "Completed", (70, 90, False)),
            enrol("E3", "C1", on(3), "In Progress", (None, 30, False)),
            enrol("E1", "C2", on(3, PREVIOUS), "Completed", (100, 30, True)),
            enrol("EX", "C2", on(3), "Completed", (50, 15, False)),
        ],
    }


def surveys() -> Rows:
    """Answers to a pulse survey in two quarters (one person answering twice) and to one we do not know."""

    def answer(who: str, survey: str, when: date, figures: tuple[float, float]) -> dict:
        sentiment, value = figures
        return {
            "employee_id": who,
            "survey_id": survey,
            "date_key": int(when.strftime("%Y%m%d")),
            "sentiment_score": sentiment,
            "response_value_numeric": value,
            "source_system": SRC,
        }

    earlier = MONTH - timedelta(days=120)
    return {
        "stg_dim_survey": [
            {"survey_id": "SV1", "survey_name": "Pulse", "source_system": SRC}
        ],
        "stg_fact_employee_sentiment": [
            answer("E1", "SV1", on(3), (0.5, 4)),
            answer("E1", "SV1", on(10), (0.7, 5)),
            answer("E2", "SV1", on(10), (0.3, 3)),
            answer("E3", "SV1", on(10), (-0.5, 2)),
            answer("E1", "SV1", earlier, (0.2, 3)),
            answer("E2", "SVX", on(10), (0.1, 1)),
        ],
    }


def check_labour(run: Run) -> None:
    """Shifts and pay."""
    check(
        "dt_labor_cost_daily: a day's hours and wages by place, an unknown place kept",
        rows(
            run,
            "select full_date, location_name, shift_count, total_hours_scheduled, total_hours_worked,"
            " total_hours_overtime, total_labor_cost, labor_cost_per_hour_worked"
            " from dt_labor_cost_daily order by 1, 2",
        ),
        [
            (on(3).isoformat(), "Annex", 1, 6, 0, 0, 0, None),
            (on(3).isoformat(), "Hub", 2, 16, 16.5, 0.5, 180, 10.91),
            (on(4).isoformat(), "Unknown location", 1, 4, 4, 0, 40, 10),
        ],
    )
    check(
        "dt_payroll_summary_monthly: pay in dollars by month and department, people and slips counted apart",
        rows(
            run,
            "select year, month_number, department, employee_count, payslip_count, total_gross_pay,"
            " total_net_pay, total_deductions, total_taxes, total_regular_pay, total_overtime_pay,"
            " avg_gross_pay from dt_payroll_summary_monthly order by 1, 2, 3",
        ),
        [
            (
                PREVIOUS.year,
                PREVIOUS.month,
                "Kitchen",
                1,
                1,
                1000,
                700,
                100,
                200,
                1000,
                0,
                1000,
            ),
            (MONTH.year, MONTH.month, "Front", 1, 1, 600, 450, 50, 100, 600, 0, 600),
            (
                MONTH.year,
                MONTH.month,
                "Kitchen",
                2,
                2,
                2050,
                1475,
                165,
                410,
                1925,
                125,
                1025,
            ),
            (MONTH.year, MONTH.month, "Unassigned", 1, 1, 100, 80, 5, 15, 100, 0, 100),
        ],
    )


def check_people(run: Run) -> None:
    """Reviews, training and surveys."""
    check(
        "dt_employee_performance: every review kept, the latest flagged, with the change in rating",
        rows(
            run,
            "select first_name, review_date, overall_rating, previous_overall_rating, rating_change,"
            " is_latest_review, department from dt_employee_performance order by 1, 2",
        ),
        [
            ("Ada", on(5).isoformat(), 3, None, None, False, "Kitchen"),
            ("Ada", on(20).isoformat(), 4, 3, 1, True, "Kitchen"),
            ("Ben", on(10).isoformat(), 5, None, None, True, "Kitchen"),
        ],
    )
    check(
        "dt_training_completion: by month enrolled, completion out of enrolments and passes out of completions",
        rows(
            run,
            "select enrolment_month, course_name, department, enrolment_count, completed_count,"
            " passed_count, avg_score, avg_time_spent_hours, completion_rate, pass_rate"
            " from dt_training_completion order by 1, 2, 3",
        ),
        [
            (PREVIOUS.isoformat(), "Hygiene", "Kitchen", 1, 1, 1, 100, 0.5, 1, 1),
            (MONTH.isoformat(), "Hygiene", "Unassigned", 1, 1, 0, 50, 0.25, 1, 0),
            (MONTH.isoformat(), "Safety", "Front", 1, 0, 0, None, 0.5, 0, None),
            (MONTH.isoformat(), "Safety", "Kitchen", 2, 2, 1, 80, 1.25, 1, 0.5),
        ],
    )
    check(
        "dt_employee_engagement_quarterly: people who answered once each, answers counted, unknown survey kept",
        rows(
            run,
            "select report_quarter, survey_name, respondents, response_count, avg_sentiment,"
            " avg_response_value from dt_employee_engagement_quarterly order by 1, 2",
        ),
        [
            (quarter(MONTH - timedelta(days=120)), "Pulse", 1, 1, 0.2, 3),
            (quarter(MONTH), "Pulse", 3, 4, 0.25, 3.5),
            (quarter(MONTH), "Unknown survey", 1, 1, 0.1, 1),
        ],
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build(
        [merged(people(), shifts(), payroll(), reviews(), training(), surveys())]
    )
    check_labour(run)
    check_people(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
