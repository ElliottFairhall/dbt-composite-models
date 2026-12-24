"""Debt, plant, forecast, marketing and build reports against hand-written cases.

Run with the snowflake-codebase environment::

    python run_debt_plant_marketing_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from run_figures_check import Rows, ago, build, result, rows
from run_scenarios import Run, check


def finance_and_sales() -> Rows:
    """Two loans, a charge not yet eliminated and two forecasts for one period."""
    repayment = {"period_date": ago(15), "interest_amount": 10}
    charge = {"transaction_date": ago(15), "intercompany_amount": 500}
    forecast = {
        "submitted_date": ago(20),
        "period_start_date": ago(15),
        "forecast_category": "commit",
    }
    return {
        "stg_fact_loan_schedule": [
            {
                **repayment,
                "loan_schedule_id": "S1",
                "loan_id": "L1",
                "repayment_amount": 100,
                "balance_outstanding": 900,
            },
            {
                **repayment,
                "loan_schedule_id": "S2",
                "loan_id": "L2",
                "repayment_amount": 200,
                "balance_outstanding": 1800,
            },
        ],
        "stg_fact_intercompany": [
            {**charge, "intercompany_id": "I1", "is_eliminated": True},
            {**charge, "intercompany_id": "I2", "is_eliminated": False},
        ],
        "stg_fact_forecast_submission": [
            {**forecast, "submission_id": "F1", "forecast_amount": 1000},
            {**forecast, "submission_id": "F2", "forecast_amount": 2000},
        ],
    }


def marketing_and_operations() -> Rows:
    """Two days of search, one event, a forecast, two jobs and three builds."""
    search = {"platform": "google", "organic_channel_type": "search"}
    signup = {"event_name": "Summer webinar", "event_date": ago(10)}
    job = {"equipment_id": "M1", "opened_date": ago(15), "job_type": "breakdown"}
    run_row = {"run_started_at": f"{ago(5)} 09:00:00"}
    return {
        "stg_fact_organic_performance": [
            {
                **search,
                "organic_record_id": "O1",
                "performance_date": ago(15),
                "clicks": 3,
            },
            {
                **search,
                "organic_record_id": "O2",
                "performance_date": ago(15),
                "clicks": 4,
            },
        ],
        "stg_fact_event_registration": [
            {**signup, "registration_id": "R1", "has_attended": True},
            {**signup, "registration_id": "R2", "has_attended": False},
        ],
        "stg_fact_demand_forecast": [
            {
                "demand_forecast_id": "D1",
                "period_start_date": ago(15),
                "forecast_version": "v1",
                "forecast_quantity": 40,
            }
        ],
        "stg_dim_equipment": [{"equipment_id": "M1", "equipment_name": "Press"}],
        "stg_fact_maintenance_job": [
            {**job, "maintenance_job_id": "J1", "downtime_hours": 2, "parts_cost": 50},
            {**job, "maintenance_job_id": "J2", "downtime_hours": 3, "parts_cost": 70},
        ],
        "stg_fact_build_run": [
            {
                **run_row,
                "build_run_id": "B1",
                "build_result": "passed",
                "failed_test_count": 0,
            },
            {
                **run_row,
                "build_run_id": "B2",
                "build_result": "failed",
                "failed_test_count": 4,
            },
            {
                **run_row,
                "build_run_id": "B3",
                "build_result": "failed",
                "failed_test_count": 1,
            },
        ],
    }


def check_finance_and_sales(run: Run) -> None:
    """Each total worked out from the rows above."""
    check(
        "loans: repayments, interest and balance",
        rows(
            run,
            "select repayment_amount, interest_amount, balance_outstanding"
            " from dt_debt_repayments_monthly",
        ),
        [(300, 20, 2700)],
    )
    check(
        "intercompany: total and the part not eliminated",
        rows(
            run,
            "select intercompany_amount, not_eliminated_amount"
            " from dt_intercompany_monthly",
        ),
        [(1000, 500)],
    )
    check(
        "forecast submissions: committed total",
        rows(run, "select forecast_amount from dt_forecast_submissions"),
        [(3000,)],
    )


def check_marketing_and_operations(run: Run) -> None:
    """Counts and sums for the rest."""
    check(
        "organic: clicks for the month",
        rows(run, "select clicks from dt_organic_performance_monthly"),
        [(7,)],
    )
    check(
        "event: registered and attended",
        rows(run, "select registered_count, attended_count from dt_event_attendance"),
        [(2, 1)],
    )
    check(
        "demand: quantity",
        rows(run, "select forecast_quantity from dt_demand_forecast_monthly"),
        [(40,)],
    )
    check(
        "equipment: jobs, downtime and parts",
        rows(
            run,
            "select equipment_name, job_count, downtime_hours, parts_cost"
            " from dt_equipment_downtime_monthly",
        ),
        [("Press", 2, 5, 120)],
    )
    check(
        "builds: runs, failed runs and failed tests",
        rows(
            run,
            "select run_count, failed_run_count, failed_test_count"
            " from dt_build_health_monthly",
        ),
        [(3, 2, 5)],
    )


def main() -> int:
    """Build from the cases and check them."""
    run = build([finance_and_sales(), marketing_and_operations()])
    check_finance_and_sales(run)
    check_marketing_and_operations(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
