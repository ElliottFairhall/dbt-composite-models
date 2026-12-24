"""Reports that depend on dates, against hand-written cases with known answers.

Subscription retention, churn and daily figures, days in a status, monthly headcount
and 7-day windows. Run with the snowflake-codebase environment::

    python run_reports_check.py
"""

# ruff: noqa: S608 - the SQL is assembled from constants in this file
from __future__ import annotations

import logging
import sys
from datetime import date, timedelta

import duckdb
from run_accounting_check import load
from run_reporting_check import create_all
from run_scenarios import CHECKS, FAILURES, Run, check

LOG = logging.getLogger("run_reports_check")
TODAY = date.today()
Rows = dict[str, list[dict[str, object]]]


def ago(days: int) -> str:
    """The date that many days before today."""
    return (TODAY - timedelta(days=days)).isoformat()


def month(days: int) -> str:
    """The first day of the month that many days ago."""
    return (TODAY - timedelta(days=days)).replace(day=1).isoformat()


def event(key: str, days: int, kind: str, before: int, after: int) -> dict:
    """One subscription event."""
    return {
        "event_id": f"{key}-{days}",
        "subscription_id": key,
        "event_type": kind,
        "event_timestamp": f"{ago(days)} 10:00:00",
        "previous_mrr": before,
        "new_mrr": after,
        "currency": "GBP",
    }


def subscriptions() -> Rows:
    """S1 grows, S2 cancels after 50 days, S3 is new."""
    record = {"currency": "GBP", "record_created_at": f"{ago(100)} 09:00:00"}
    return {
        "stg_fact_subscription_event": [
            event("S1", 100, "Started", 0, 10),
            event("S1", 40, "Upgraded", 10, 20),
            event("S2", 100, "Started", 0, 30),
            event("S2", 50, "Cancelled", 30, 0),
            event("S3", 20, "Started", 0, 5),
        ],
        "stg_dim_subscription": [
            {**record, "subscription_id": "S1", "status": "active", "mrr": 20},
            {**record, "subscription_id": "S2", "status": "canceled", "mrr": 0},
            {**record, "subscription_id": "S3", "status": "active", "mrr": 5},
        ],
    }


def sale() -> Rows:
    """One order of a product that later costs more."""
    return {
        "stg_dim_product": [
            {"product_id": "P1", "product_name": "Widget", "cost_of_goods": 4}
        ],
        "stg_fact_order": [
            {
                "order_id": "O1",
                "order_line_number": 1,
                "product_id": "P1",
                "order_timestamp": f"{ago(5)} 12:00:00",
                "quantity": 2,
                "unit_price": 10,
                "line_total_amount": 20,
            }
        ],
    }


def others() -> Rows:
    """A leaver and a stayer, and an advertising campaign with a gap in its days."""
    ads = [(10, 70, 7), (9, 7, 1), (1, 14, 2)]
    return {
        "stg_dim_employee": [
            {"employee_id": "E1", "hire_date": ago(800), "employment_status": "Active"},
            {
                "employee_id": "E2",
                "hire_date": ago(400),
                "termination_date": ago(200),
                "employment_status": "Terminated",
            },
        ],
        "stg_dim_ad_campaign": [
            {"campaign_id": "C1", "platform": "google", "campaign_name": "Spring"}
        ],
        "stg_fact_ad_performance_daily": [
            {
                "report_date": ago(days),
                "ad_id": "A1",
                "platform": "google",
                "campaign_id": "C1",
                "spend": spend,
                "conversions": conversions,
            }
            for days, spend, conversions in ads
        ],
    }


def currencies() -> Rows:
    """A dollar account spending beside the pound account on the same day."""
    accounts = [("A-GBP", "GBP"), ("A-USD", "USD")]
    return {
        "stg_dim_ad_account": [
            {"account_id": a, "ad_account_id": a, "platform": "google", "currency": c}
            for a, c in accounts
        ],
    }


def dollar_ad(rows: Rows) -> Rows:
    """Put the pound campaign on its account and add the dollar campaign."""
    for row in rows["stg_dim_ad_campaign"] + rows["stg_fact_ad_performance_daily"]:
        row["account_id"] = "A-GBP"
    usd = {"platform": "google", "campaign_id": "C2", "account_id": "A-USD"}
    rows["stg_dim_ad_campaign"].append({**usd, "campaign_name": "Summer"})
    rows["stg_fact_ad_performance_daily"].append(
        {**usd, "report_date": ago(1), "ad_id": "A2", "spend": 100, "conversions": 4}
    )
    return rows


def spend_by_currency(run: Run, report: str) -> list[tuple[str, float]]:
    """A report's total spend in each currency."""
    rows = run.query(f"select currency, sum(spend) from {report} group by 1 order by 1")
    return [(str(c), float(str(v))) for c, v in rows]


def check_currencies(run: Run) -> None:
    """Paid media spend is never added across currencies."""
    expected = [("GBP", 91.0), ("USD", 100.0)]
    check(
        "dt_media_mix_monthly: spend by currency",
        spend_by_currency(run, "dt_media_mix_monthly"),
        expected,
    )
    check(
        "dt_paid_media_campaign_daily: spend by currency",
        spend_by_currency(run, "dt_paid_media_campaign_daily"),
        expected,
    )
    check(
        "dt_paid_media_performance_daily: spend by currency",
        spend_by_currency(run, "dt_paid_media_performance_daily"),
        expected,
    )
    check(
        "dt_campaign_performance: spend by currency",
        spend_by_currency(run, "dt_campaign_performance"),
        expected,
    )
    check(
        "dt_creative_performance: spend by currency",
        spend_by_currency(run, "dt_creative_performance"),
        expected,
    )
    check(
        "vw_paid_media_platform_summary: spend by currency",
        spend_by_currency(run, "vw_paid_media_platform_summary"),
        expected,
    )
    check(
        "spend shares are within a currency",
        numbers(
            run,
            "select min(spend_share_pct), max(spend_share_pct) from"
            " vw_paid_media_platform_summary",
        ),
        [(100.0, 100.0)],
    )


def numbers(run: Run, sql: str) -> list[tuple[float, ...]]:
    """The rows of a query as plain numbers."""
    return [tuple(float(v or 0) for v in row) for row in run.query(sql)]


def check_retention(run: Run) -> None:
    """Cohorts start when revenue started and lose what was cancelled."""
    cohorts = run.query(
        "select distinct cast(cohort_month as date) from dt_revenue_cohort_monthly"
        " order by 1"
    )
    check(
        "cohorts are the months revenue started",
        [str(r[0]) for r in cohorts],
        [month(100), month(20)],
    )
    for view, columns in (
        ("dt_revenue_cohort_monthly", "retained_subscriptions, retained_mrr"),
        ("vw_subscription_cohort_retention", "retained_subscriptions, cohort_size"),
    ):
        rows = numbers(
            run,
            f"select {columns} from {view} where cast(cohort_month as date) ="
            f" date '{month(100)}' order by period_number",
        )
        first, last = (rows[0], rows[-1]) if rows else ((), ())
        check(
            f"{view}: both are retained at first",
            first,
            (2.0, 40.0 if "mrr" in columns else 2.0),
        )
        check(
            f"{view}: one is left now", last, (1.0, 20.0 if "mrr" in columns else 2.0)
        )


def check_daily(run: Run) -> None:
    """What was active on a given day."""
    for days, expected in ((60, (2.0, 40.0)), (45, (1.0, 10.0)), (10, (2.0, 25.0))):
        check(
            f"active subscriptions and revenue {days} days ago",
            numbers(
                run,
                "select active_subscriptions, mrr from dt_subscription_metrics_daily"
                f" where report_date = date '{ago(days)}'",
            )[:1],
            [expected],
        )
    check(
        "the day of the cancellation: one churned of two",
        numbers(
            run,
            "select churned_subscriptions, active_at_start, mrr_churned from"
            f" dt_subscription_churn_daily where report_date = date '{ago(50)}'",
        ),
        [(1.0, 2.0, 30.0)],
    )


def check_headcount_and_windows(run: Run) -> None:
    """Headcount follows hire and leaving dates; 7 days are 7 days."""
    for days, expected in ((600, 1.0), (300, 2.0), (80, 1.0)):
        check(
            f"headcount {days} days ago",
            numbers(
                run,
                "select headcount from dt_workforce_metrics_monthly where"
                f" date_trunc('month', report_month) = date '{month(days)}'",
            ),
            [(expected,)],
        )
    check(
        "7-day averages count days, not rows",
        numbers(
            run,
            "select round(spend_7d_avg, 2), conversions_7d_sum from"
            " dt_paid_media_campaign_daily where campaign_id = 'C1'"
            " order by report_date",
        ),
        [(10.0, 7.0), (11.0, 8.0), (2.0, 2.0)],
    )


def status_since(run: Run) -> list[tuple[float, ...]]:
    """Days S1 has been in its status."""
    return numbers(
        run,
        "select days_in_current_status from dt_subscription_health"
        " where subscription_id = 'S1'",
    )


def change_something_else(run: Run) -> None:
    """A new version of S1 whose status has not changed, and a dearer product."""
    with duckdb.connect(str(run.work / "integrated_db.duckdb")) as db:
        db.execute(
            "update subscriptions.stg_dim_subscription set collection_method ="
            " 'send_invoice', record_updated_timestamp = current_timestamp::timestamp"
            " where subscription_id = 'S1'"
        )
        db.execute(
            "update products.stg_dim_product set cost_of_goods = 9,"
            " record_updated_timestamp = current_timestamp::timestamp"
        )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None, reporting=False)
    load(run, {**subscriptions(), **dollar_ad(others()), **sale(), **currencies()})
    check("every domain builds", run.dbt("seed", 1) and run.dbt("run", 1), True)
    run.variables["reporting"] = True
    check("the reports compile", run.dbt("compile", 1), True)
    check("every report is created", create_all(run)[1], {})
    check_retention(run)
    check_daily(run)
    check_headcount_and_windows(run)
    check_currencies(run)
    check("days in a status since the start", status_since(run), [(100.0,)])
    change_something_else(run)
    run.variables["reporting"] = False
    check("the change loads", run.dbt("run", 1), True)
    check("another change does not restart it", status_since(run), [(100.0,)])
    check(
        "a sale keeps the cost it was sold at",
        numbers(run, "select estimated_cogs from dt_product_performance_daily"),
        [(8.0,)],
    )
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
