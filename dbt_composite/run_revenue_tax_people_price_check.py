"""Revenue schedule, tax, employee change and price models against hand-written cases.

Each expected figure is worked out from the rows below. Run with the
snowflake-codebase environment::

    python run_revenue_tax_people_price_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from run_figures_check import Rows, ago, build, result, rows
from run_scenarios import Run, check


def schedule(key: str, amount: int, status: str, **more: object) -> dict:
    """One line of the revenue schedule of one invoice."""
    return {
        "revenue_schedule_id": key,
        "invoice_id": "INV1",
        "customer_id": "C1",
        "recognition_date": ago(30),
        "scheduled_amount": amount,
        "recognition_status": status,
        **more,
    }


def taxed(key: str, direction: str, net: int, tax: int) -> dict:
    """One tax amount in one return period."""
    return {
        "tax_transaction_id": key,
        "tax_code_id": "STD",
        "tax_point_date": ago(40),
        "tax_direction": direction,
        "net_amount": net,
        "tax_amount": tax,
        "return_period": "Q4",
    }


def change(key: str, kind: str, **more: object) -> dict:
    """One change to one employee."""
    return {
        "employee_change_id": key,
        "employee_id": "E1",
        "change_type": kind,
        "effective_date": ago(50),
        **more,
    }


def price(key: str, amount: int, start: int, end: str | None) -> dict:
    """One price of one product on the retail list."""
    return {
        "price_id": key,
        "price_list_id": "RETAIL",
        "product_id": "P1",
        "unit_price": amount,
        "valid_from_date": ago(start),
        "valid_to_date": end,
    }


def cases() -> Rows:
    """1200 billed with 300 earned; sales and purchase tax; a promotion; two prices."""
    return {
        "stg_fact_revenue_schedule": [
            schedule("S1", 300, "recognised"),
            schedule("S2", 300, "scheduled"),
            schedule("S3", 600, "scheduled"),
        ],
        "stg_dim_tax_code": [{"tax_code_id": "STD", "tax_rate": 0.2}],
        "stg_fact_tax_transaction": [
            taxed("X1", "output", 1000, 200),
            taxed("X2", "output", 500, 100),
            taxed("X3", "input", 400, 80),
        ],
        "stg_dim_employee": [{"employee_id": "E1", "first_name": "Sam"}],
        "stg_fact_employee_change": [
            change("H1", "joiner", new_salary=30000),
            change("H2", "promotion", previous_salary=30000, new_salary=36000),
        ],
        "stg_dim_product": [{"product_id": "P1", "product_name": "Widget"}],
        "stg_fact_price": [
            price("P-old", 10, 200, ago(101)),
            price("P-new", 12, 100, None),
        ],
    }


def check_finance(run: Run) -> None:
    """Earned and deferred add to what was billed; tax owed is output less input."""
    check(
        "revenue: earned and deferred",
        rows(
            run,
            "select is_recognised, sum(scheduled_amount) from fact_revenue_schedule"
            " where not is_deleted group by 1 order by 1",
        ),
        [(False, 900), (True, 300)],
    )
    check(
        "tax: owed for the period is output less input",
        rows(
            run,
            "select f.return_period, sum(case when lower(f.tax_direction) = 'output'"
            " then f.tax_amount else -f.tax_amount end)"
            " from fact_tax_transaction as f"
            " join dim_tax_code as c on c.tax_code_key = f.tax_code_key"
            " where not f.is_deleted group by 1",
        ),
        [("Q4", 220)],
    )


def check_people_and_prices(run: Run) -> None:
    """A promotion's rise, and the price that applied on a day."""
    check(
        "changes: pay rise on promotion, for a known employee",
        rows(
            run,
            "select new_salary - previous_salary from fact_employee_change"
            " where change_type = 'promotion' and employee_key <> '-1'",
        ),
        [(6000,)],
    )
    check(
        "prices: the one in force 150 days ago and today",
        rows(
            run,
            f"select unit_price from fact_price where valid_from_date <= '{ago(150)}'"
            f" and coalesce(valid_to_date, '9999-12-31') >= '{ago(150)}'"
            " union all select unit_price from fact_price"
            f" where valid_from_date <= '{ago(0)}'"
            f" and coalesce(valid_to_date, '9999-12-31') >= '{ago(0)}' order by 1",
        ),
        [(10,), (12,)],
    )


def main() -> int:
    """Build from the cases and check them."""
    run = build([cases()])
    check_finance(run)
    check_people_and_prices(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
