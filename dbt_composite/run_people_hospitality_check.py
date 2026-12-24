"""Headcount, safety, benefit, booking and food service reports against written cases.

Run with the snowflake-codebase environment::

    python run_people_hospitality_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from run_figures_check import Rows, ago, build, result, rows
from run_scenarios import Run, check


def people() -> Rows:
    """A two-unit plan, two incidents, a live and an ended benefit, and bookings."""
    plan = {"plan_version": "budget", "period_start_date": ago(15)}
    injury = {"incident_date": ago(15), "severity": "minor"}
    benefit = {"benefit_type": "pension", "enrolled_date": ago(200)}
    booking = {"period_start_date": ago(15), "booking_status": "confirmed"}
    return {
        "stg_fact_headcount_plan": [
            {**plan, "headcount_plan_id": "H1", "planned_headcount": 4},
            {**plan, "headcount_plan_id": "H2", "planned_headcount": 6},
        ],
        "stg_fact_safety_incident": [
            {
                **injury,
                "safety_incident_id": "S1",
                "is_reportable": True,
                "days_lost": 2,
            },
            {
                **injury,
                "safety_incident_id": "S2",
                "is_reportable": False,
                "days_lost": 0,
            },
        ],
        "stg_fact_benefit_enrolment": [
            {**benefit, "enrolment_id": "B1", "employer_contribution": 100},
            {
                **benefit,
                "enrolment_id": "B2",
                "ended_date": ago(30),
                "employer_contribution": 80,
            },
        ],
        "stg_fact_resource_booking": [
            {**booking, "booking_id": "R1", "booked_hours": 20},
            {**booking, "booking_id": "R2", "booked_hours": 12},
        ],
        "stg_dim_project_risk": [
            {"project_risk_id": "K1", "risk_title": "Supplier late", "severity": "high"}
        ],
    }


def hospitality() -> Rows:
    """Three bookings, one a no show, and two checks, one failed."""
    table = {"reserved_at": f"{ago(5)} 19:00:00", "booking_channel": "web"}
    fridge = {"checked_at": f"{ago(5)} 08:00:00", "check_type": "fridge"}
    return {
        "stg_fact_table_reservation": [
            {
                **table,
                "reservation_id": "T1",
                "party_size": 2,
                "reservation_status": "seated",
            },
            {
                **table,
                "reservation_id": "T2",
                "party_size": 4,
                "reservation_status": "seated",
            },
            {
                **table,
                "reservation_id": "T3",
                "party_size": 3,
                "reservation_status": "no_show",
            },
        ],
        "stg_fact_food_safety_check": [
            {**fridge, "safety_check_id": "C1", "is_passed": True},
            {**fridge, "safety_check_id": "C2", "is_passed": False},
        ],
    }


def check_people(run: Run) -> None:
    """Each total worked out from the rows above."""
    check(
        "headcount plan: people for the month",
        rows(run, "select planned_headcount from dt_headcount_plan_monthly"),
        [(10,)],
    )
    check(
        "safety: incidents, reportable and days lost",
        rows(
            run,
            "select incident_count, reportable_count, days_lost"
            " from dt_safety_incidents_monthly",
        ),
        [(2, 1, 2)],
    )
    check(
        "benefits: only the running enrolment counts",
        rows(run, "select member_count, employer_contribution from dt_benefit_cost"),
        [(1, 100)],
    )
    check(
        "bookings: hours",
        rows(run, "select booked_hours from dt_resource_bookings_monthly"),
        [(32,)],
    )
    check(
        "project risk: the current row is held",
        rows(
            run,
            "select risk_title, severity from dim_project_risk"
            " where is_current and project_risk_key <> '-1'",
        ),
        [("Supplier late", "high")],
    )


def check_hospitality(run: Run) -> None:
    """Covers include the no show: they are what was booked."""
    check(
        "reservations: bookings, covers and no shows",
        rows(
            run,
            "select reservation_count, party_size, no_show_count"
            " from dt_reservations_monthly",
        ),
        [(3, 9, 1)],
    )
    check(
        "food safety: checks and failures",
        rows(run, "select check_count, failed_count from dt_food_safety_monthly"),
        [(2, 1)],
    )


def main() -> int:
    """Build from the cases and check them."""
    run = build([people(), hospitality()])
    check_people(run)
    check_hospitality(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
