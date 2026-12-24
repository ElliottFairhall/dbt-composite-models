"""Commission, incident, lease, risk and emission reports against hand-written cases.

Run with the snowflake-codebase environment::

    python run_incident_lease_risk_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from run_figures_check import Rows, ago, build, result, rows
from run_scenarios import Run, check


def incident(key: str, hours: int | None) -> dict:
    """One incident on the payments service, detected at nine five days ago."""
    return {
        "incident_id": key,
        "service_id": "S1",
        "severity": "P1",
        "detected_at": f"{ago(5)} 09:00:00",
        "resolved_at": None if hours is None else f"{ago(5)} {9 + hours:02d}:00:00",
        "resolution_target_minutes": 90,
    }


def operations() -> Rows:
    """Three incidents: one hour, three hours and still open, against 90 minutes."""
    return {
        "stg_dim_service": [{"service_id": "S1", "service_name": "Payments"}],
        "stg_fact_incident": [
            incident("I1", 1),
            incident("I2", 3),
            incident("I3", None),
        ],
    }


def money_and_risk() -> Rows:
    """Two commissions, a lease period, a risk tested twice and a late data request."""
    commission = {
        "period_start_date": ago(20),
        "commission_status": "approved",
        "base_amount": 1000,
    }
    test = {"risk_id": "R1", "control_name": "Access review"}
    return {
        "stg_fact_commission": [
            {**commission, "commission_id": "C1", "commission_amount": 50},
            {**commission, "commission_id": "C2", "commission_amount": 70},
        ],
        "stg_fact_lease_schedule": [
            {
                "lease_schedule_id": "L1",
                "lease_id": "VAN",
                "period_date": ago(15),
                "payment_amount": 400,
                "interest_amount": 30,
                "liability_balance": 9000,
            }
        ],
        "stg_dim_risk": [{"risk_id": "R1", "risk_title": "Account takeover"}],
        "stg_fact_control_test": [
            {
                **test,
                "control_test_id": "T1",
                "test_date": ago(90),
                "test_result": "failed",
            },
            {
                **test,
                "control_test_id": "T2",
                "test_date": ago(10),
                "test_result": "passed",
            },
        ],
        "stg_fact_data_request": [
            {
                "data_request_id": "D1",
                "request_type": "access",
                "received_date": ago(60),
                "due_date": ago(30),
                "completed_date": ago(20),
            }
        ],
        "stg_fact_emission": [
            {
                "emission_record_id": "E1",
                "period_start_date": ago(40),
                "emission_scope": "2",
                "energy_kwh": 1000,
                "emissions_tco2e": 2,
                "is_estimated": True,
            }
        ],
    }


def check_operations(run: Run) -> None:
    """Averages leave open incidents out; only the one-hour fix met the target."""
    check(
        "incidents: count, open, average minutes and within target",
        rows(
            run,
            "select service_name, incident_count, open_count,"
            " avg_minutes_to_resolve, within_target_count"
            " from dt_service_incidents_monthly",
        ),
        [("Payments", 3, 1, 120, 1)],
    )


def check_money_and_risk(run: Run) -> None:
    """Each total worked out from the rows above."""
    check(
        "commission: total for the period",
        rows(run, "select sum(commission_amount) from dt_commission_monthly"),
        [(120,)],
    )
    check(
        "lease: payment, interest and liability",
        rows(
            run,
            "select payment_amount, interest_amount, liability_balance"
            " from dt_lease_commitments_monthly",
        ),
        [(400, 30, 9000)],
    )
    check(
        "risk register: the newest control test counts",
        rows(run, "select risk_title, last_test_result from dt_risk_register"),
        [("Account takeover", "passed")],
    )
    check(
        "data requests: answered late",
        rows(
            run,
            "select request_count, on_time_count, overdue_count"
            " from dt_data_request_monthly",
        ),
        [(1, 0, 0)],
    )
    check(
        "emissions: total and the estimated part",
        rows(
            run,
            "select emissions_tco2e, estimated_tco2e from dt_emissions_monthly",
        ),
        [(2, 2)],
    )


def main() -> int:
    """Build from the cases and check them."""
    run = build([operations(), money_and_risk()])
    check_operations(run)
    check_money_and_risk(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
