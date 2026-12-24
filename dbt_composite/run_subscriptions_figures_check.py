"""Revenue movements, subscription health and cohort retention against hand-written cases.

Part of testing plan T4. Written for the revenue and customer success teams: what recurring
revenue was won, lost and changed each day (in dollars, whatever the currency), which live
subscriptions are at risk and what is paid, and how many of each month's new subscriptions
and how much of their revenue is still there later. Run with the snowflake-codebase
environment::

    python run_subscriptions_figures_check.py
"""

from __future__ import annotations

from datetime import date, timedelta

from run_figures_check import TODAY, Rows, build, result, rows
from run_hiring_support_figures_check import month_date
from run_scenarios import Run, check

SRC = "billing"


def month_start(back: int) -> date:
    """The first day of a month, that many months before the last whole month."""
    return date.fromisoformat(month_date(back, 1)[:10])


def current_month() -> date:
    """The first day of this month."""
    return TODAY.replace(day=1)


def ago(days: int) -> str:
    """A date that many days before today."""
    return (TODAY - timedelta(days=days)).isoformat()


def ahead(days: int) -> str:
    """A date that many days after today."""
    return (TODAY + timedelta(days=days)).isoformat()


def event(
    key: str,
    who: str,
    kind: str,
    when: tuple[int, int],
    counts: tuple[int, int],
    **more: object,
) -> dict:
    """One subscription event, with the monthly revenue before and after."""
    before, after = counts
    return {
        "event_id": key,
        "subscription_id": who,
        "customer_id": f"C{who[1:]}",
        "event_type": kind,
        "event_timestamp": month_date(*when),
        "previous_mrr": before,
        "new_mrr": after,
        "currency": "USD",
        "source_system": SRC,
        **more,
    }


def subscriptions() -> Rows:
    """Five subscriptions over four months, one in pounds, one cancelled the day it started."""
    return {
        "stg_fact_exchange_rate": [
            {
                "rate_date": when,
                "from_currency_code": "GBP",
                "to_currency_code": "USD",
                "rate_type": kind,
                "exchange_rate": rate,
            }
            for when, kind, rate in (
                (month_date(3, 20)[:10], "Average", 1.5),
                (month_date(1, 15)[:10], "Average", 1.2),
                (TODAY.isoformat(), "Closing", 1.4),
            )
        ],
        "stg_dim_subscription_plan": [
            {
                "plan_id": "P1",
                "plan_name": "Basic",
                "billing_interval": "month",
                "source_system": SRC,
            },
            {
                "plan_id": "P2",
                "plan_name": "Pro",
                "billing_interval": "month",
                "source_system": SRC,
            },
        ],
        "stg_fact_subscription_event": [
            event("E1", "S1", "Started", (3, 5), (0, 100), new_plan_id="P1"),
            event("E2", "S1", "Changed", (2, 10), (100, 150), new_plan_id="P1"),
            event("E3", "S1", "Cancelled", (0, 10), (150, 0)),
            event(
                "E4",
                "S2",
                "Started",
                (3, 20),
                (0, 200),
                new_plan_id="P2",
                currency="GBP",
            ),
            event(
                "E5",
                "S2",
                "Changed",
                (1, 15),
                (200, 150),
                new_plan_id="P2",
                currency="GBP",
            ),
            event("E6", "S3", "Started", (2, 3), (0, 80), new_plan_id="P1"),
            event("E7", "S4", "Started", (3, 28), (0, 60), new_plan_id="P1"),
            event("E8", "S4", "Cancelled", (3, 29), (60, 0)),
            event("E9", "S5", "Started", (0, 5), (0, 40), new_plan_id="PX"),
        ],
        "stg_dim_subscription": [
            dim("S1", "P1", "canceled", 0),
            dim(
                "S2", "P2", "active", 150, currency="GBP", current_period_end=ahead(20)
            ),
            dim(
                "S3",
                "P1",
                "past_due",
                80,
                current_period_end=ago(10),
                record_created_at=f"{ago(50)} 09:00:00",
            ),
            dim("S4", "P1", "canceled", 0),
            dim(
                "S5",
                "PX",
                "trialing",
                40,
                trial_end=f"{ago(1)} 09:00:00",
                current_period_end=ahead(5),
            ),
            dim("S6", "P1", "active", 70, cancel_at_period_end=True),
            dim("S7", "P1", "active", 90),
        ],
    }


def dim(who: str, plan: str, status: str, mrr: int, **more: object) -> dict:
    """One subscription as it stands today."""
    return {
        "subscription_id": who,
        "customer_id": f"C{who[1:]}",
        "plan_id": plan,
        "status": status,
        "mrr": mrr,
        "currency": "USD",
        "current_period_end": ahead(15),
        "cancel_at_period_end": False,
        "record_created_at": f"{ago(100)} 09:00:00",
        "source_system": SRC,
        **more,
    }


def check_all(run: Run) -> None:
    """The three reports."""

    def d(back: int, number: int) -> str:
        return month_date(back, number)[:10]

    check(
        "dt_mrr_movement_daily: each day's movements, in dollars at the day's rate, churn counted under the plan",
        rows(
            run,
            "select movement_date, movement_type, plan_name, currency, subscription_count, net_mrr_change,"
            " positive_mrr, negative_mrr, net_mrr_change_usd, positive_mrr_usd, negative_mrr_usd,"
            " cumulative_net_mrr_usd from dt_mrr_movement_daily order by 1, 2, 3",
        ),
        [
            (d(3, 5), "new", "Basic", "USD", 1, 100, 100, 0, 100, 100, 0, 100),
            (d(3, 20), "new", "Pro", "GBP", 1, 200, 200, 0, 300, 300, 0, 400),
            (d(3, 28), "new", "Basic", "USD", 1, 60, 60, 0, 60, 60, 0, 460),
            (d(3, 29), "churn", "Basic", "USD", 1, -60, 0, 60, -60, 0, 60, 400),
            (d(2, 3), "new", "Basic", "USD", 1, 80, 80, 0, 80, 80, 0, 480),
            (d(2, 10), "expansion", "Basic", "USD", 1, 50, 50, 0, 50, 50, 0, 530),
            (d(1, 15), "contraction", "Pro", "GBP", 1, -50, 0, 50, -60, 0, 60, 470),
            (d(0, 5), "new", "Unknown plan", "USD", 1, 40, 40, 0, 40, 40, 0, 510),
            (d(0, 10), "churn", "Basic", "USD", 1, -150, 0, 150, -150, 0, 150, 360),
        ],
    )
    check(
        "dt_subscription_health: live subscriptions only, their amount in dollars today, risk and days",
        rows(
            run,
            "select subscription_id, plan_name, status, mrr, currency, mrr_usd, days_in_current_status,"
            " days_past_period_end, is_trial_expired, churn_risk from dt_subscription_health order by 1",
        ),
        [
            ("S2", "Pro", "active", 150, "GBP", 210, 100, -20, False, "low"),
            ("S3", "Basic", "past_due", 80, "USD", 80, 50, 10, False, "high"),
            ("S5", "Unknown plan", "trialing", 40, "USD", 40, 100, -5, True, "medium"),
            ("S6", "Basic", "active", 70, "USD", 70, 100, -15, False, "medium"),
            ("S7", "Basic", "active", 90, "USD", 90, 100, -15, False, "low"),
        ],
    )
    cohorts = [
        (month_start(3), "USD", 2, 160, [(2, 160), (1, 150), (1, 150), (0, 0), (0, 0)]),
        (
            month_start(3),
            "GBP",
            1,
            200,
            [(1, 200), (1, 200), (1, 150), (1, 150), (1, 150)],
        ),
        (month_start(2), "USD", 1, 80, [(1, 80), (1, 80), (1, 80), (1, 80)]),
        (month_start(0), "USD", 1, 40, [(1, 40), (1, 40)]),
    ]
    expected = []
    for start, currency, size, mrr, periods in cohorts:
        for number, (kept, kept_mrr) in enumerate(periods):
            expected.append(
                (
                    start.isoformat(),
                    currency,
                    number,
                    size,
                    kept,
                    round(kept / size, 2),
                    mrr,
                    kept_mrr,
                    round(kept_mrr / mrr, 2),
                )
            )
    expected.sort(key=lambda row: (row[0], row[1], row[2]))
    check(
        "vw_subscription_cohort_retention: month 0 is the whole cohort, an emptied month still shows, revenue kept",
        rows(
            run,
            "select cohort_month, currency, period_number, cohort_size, retained_subscriptions,"
            " retention_rate, cohort_mrr, retained_mrr, mrr_retention_rate"
            " from vw_subscription_cohort_retention order by 1, 2, 3",
        ),
        expected,
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([subscriptions()])
    check_all(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
