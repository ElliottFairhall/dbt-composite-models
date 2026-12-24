"""Organisation hierarchy and targets against hand-written cases.

Run with the snowflake-codebase environment::

    python run_org_target_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from run_figures_check import Rows, ago, build, result, rows
from run_scenarios import Run, check


def unit(key: str, name: str, kind: str, parent: str | None) -> dict:
    """One unit of the organisation."""
    return {
        "org_unit_id": key,
        "org_unit_name": name,
        "org_unit_type": kind,
        "parent_org_unit_id": parent,
    }


def cases() -> Rows:
    """A department with one team, one person in the team and a target for it."""
    return {
        "stg_dim_org_unit": [
            unit("D1", "Operations", "department", None),
            unit("T1", "Support", "team", "D1"),
        ],
        "stg_dim_employee": [
            {"employee_id": "E1", "first_name": "Sam", "org_unit_id": "T1"}
        ],
        "stg_fact_target": [
            {
                "target_id": "G1",
                "measure_name": "First response minutes",
                "org_unit_id": "T1",
                "period_start_date": ago(10),
                "target_value": 30,
                "target_direction": "lower_is_better",
            }
        ],
    }


def check_hierarchy(run: Run) -> None:
    """A target and a person both reach their team, and the team its department."""
    check(
        "targets: the team and the department above it",
        rows(
            run,
            "select org_unit_name, parent_org_unit_name, target_value"
            " from dt_targets_by_org_unit",
        ),
        [("Support", "Operations", 30)],
    )
    check(
        "employees: joined to their team",
        rows(
            run,
            "select o.org_unit_name from dim_employee as e"
            " join dim_org_unit as o on o.org_unit_key = e.org_unit_key"
            " where e.employee_key <> '-1'",
        ),
        [("Support",)],
    )


def main() -> int:
    """Build from the cases and check them."""
    run = build([cases()])
    check_hierarchy(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
