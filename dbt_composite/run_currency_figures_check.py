"""Order money in one currency and before tax (testing plan T4.10, decisions D13 and D14).

A shop takes one order in pounds and one in dollars. Run with the snowflake-codebase
environment::

    python run_currency_figures_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

from run_customer_figures_check import activity, customer, membership
from run_figures_check import Rows, at, build, day, result, rows
from run_scenarios import Run, check

# one pound and a half to the dollar: (20 before tax x 1.5) + 10
SALES = 40
# sales less cost: 40 - (8 x 1.5 + 4)
PROFIT = 24


def line(key: str, currency: str, *money: int) -> dict:
    """One order line: price before tax, tax and cost, in its own currency."""
    price, tax, cost = money
    return {
        "order_id": key,
        "order_line_number": 1,
        "currency_code": currency,
        "customer_id": "C1",
        "location_id": "LOC1",
        "product_id": "P1",
        "order_channel": "POS",
        "order_timestamp": at(0, 12),
        "quantity": 1,
        "unit_price": price,
        "line_discount_amount": 0,
        "line_tax_amount": tax,
        "line_total_amount": price + tax,
        "line_cost_amount": cost,
        "order_total_amount": price + tax,
        "order_tax_amount": tax,
        "order_tip_amount": 0,
    }


def rate(kind: str, value: float) -> dict:
    """The dollar rate of the pound on the day of the orders."""
    return {
        "rate_date": day(0),
        "from_currency_code": "GBP",
        "to_currency_code": "USD",
        "rate_type": kind,
        "exchange_rate": value,
    }


def cases() -> Rows:
    """Two orders, their promotion, the buyer's membership and two rates."""
    return {
        "stg_dim_customer": [customer("C1")],
        "stg_dim_location": [
            {"location_id": "LOC1", "location_name": "Hub", "square_footage": 100}
        ],
        "stg_dim_product": [{"product_id": "P1", "product_name": "Bun"}],
        "stg_dim_promotion": [{"promotion_id": "PR1", "promotion_name": "Off"}],
        "stg_fact_exchange_rate": [rate("Average", 1.5), rate("Closing", 9.0)],
        "stg_fact_order": [
            line("O1", "GBP", 20, 4, 8),
            {
                **line("O2", "USD", 10, 2, 4),
                "order_channel": "Online",
                "is_returned": True,
                "refund_date": day(0),
                "refund_amount": 12,
            },
        ],
        "stg_bridge_order_promotion": [
            {
                "order_id": "O1",
                "order_line_number": 1,
                "promotion_id": "PR1",
                "discount_amount": 2,
                "applied_timestamp": at(0, 12),
            }
        ],
        "stg_dim_membership": [membership("M1", "C1", "Gold")],
        "stg_fact_membership_activity": [activity("M1", "C1", "Earn")],
    }


def total(run: Run, report: str, *columns: str) -> list[tuple[object, ...]]:
    """The sum of each column over a report."""
    sums = ", ".join(f"sum({column})" for column in columns)
    return rows(run, f"select {sums} from {report}")


def check_sales(run: Run) -> None:
    """Sales and profit are in dollars and leave tax out."""
    for report, sales, profit in (
        ("dt_daily_location_sales", "gross_sales_amount", "gross_profit_amount"),
        ("vw_daypart_scorecard", "gross_sales_amount", "gross_profit_amount"),
        ("dt_product_daypart_performance", "gross_sales_amount", "gross_profit_amount"),
        ("dt_product_performance_daily", "revenue", "estimated_gross_profit"),
    ):
        columns = (
            [sales] if report == "dt_product_performance_daily" else [sales, profit]
        )
        expected = (SALES,) if len(columns) == 1 else (SALES, PROFIT)
        check(f"{report}: dollars before tax", total(run, report, *columns), [expected])
    check(
        "dt_product_performance_daily: the refund of a $12 line ($2 tax) is $10 before tax, against sales before tax",
        rows(
            run,
            "select units_returned, refund_amount, return_rate_value"
            " from dt_product_performance_daily where refund_amount > 0",
        ),
        [(1, 10, 0.25)],
    )
    check(
        "dt_store_performance_weekly: takings in dollars before tax",
        total(run, "dt_store_performance_weekly", "total_revenue"),
        [(30,)],  # the shop order only
    )
    check(
        "dt_location_capacity_utilization: sales in dollars before tax",
        total(run, "dt_location_capacity_utilization", "sales_amount"),
        [(SALES,)],
    )
    check(
        "dt_ecommerce_sales_daily: sales in dollars before tax",
        total(run, "dt_ecommerce_sales_daily", "gross_sales"),
        [(10,)],  # the online order only
    )
    check(
        "vw_order_attribution: before tax, each order in its own currency",
        rows(run, "select currency_code, revenue from vw_order_attribution order by 1"),
        [("GBP", 20), ("USD", 10)],
    )


def check_customer_money(run: Run) -> None:
    """What a customer paid is in dollars and includes tax."""
    check(
        "dt_customer_marketing_360: sales, margin and promotion in dollars",
        rows(
            run,
            "select total_order_amount, total_order_margin, total_order_tax,"
            " promotion_gross_sales, promotion_discount_total"
            " from dt_customer_marketing_360",
        ),
        [(SALES, PROFIT, 8, 30, 3)],
    )
    check(
        "dt_promotion_performance: the promotion in dollars",
        total(
            run,
            "dt_promotion_performance",
            "gross_sales_with_promo",
            "discount_amount",
            "promo_gross_profit",
        ),
        [(30, 3, 15)],
    )
    check(
        "dt_member_engagement: what the member paid, in dollars",
        total(run, "dt_member_engagement", "member_spend"),
        [(48,)],
    )
    check(
        "vw_stg_customer_orders: lines in dollars",
        total(run, "vw_stg_customer_orders", "line_total_amount", "line_profit_amount"),
        [(48, PROFIT)],
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([cases()])
    check_sales(run)
    check_customer_money(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
