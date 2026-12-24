"""Check that the data quality tests and metrics catch real problems.

Builds every model from clean made-up feeds and records the scores, which must be clean.
Then it injects nine faults into the feeds, builds again, and checks that every fault is
caught by the test or the metric meant to catch it::

    python run_quality_check.py
"""

from __future__ import annotations

import logging
import sys

import duckdb
from run_all_domains import load_feeds, models
from run_scenarios import CHECKS, FAILURES, Run, check

LOG = logging.getLogger("composite_scenarios")

STALE_HOURS = 230  # the feed is made ten days old; allow for the clock

# (feed, the damage, what should catch it)
DAMAGE = [
    (
        "engineering.stg_fact_pull_request",
        "update {t} set created_at = merged_at + interval 5 day where pr_id = 'k1'",
        "created before merged",
    ),
    (
        "paid_media.stg_fact_ad_performance_daily",
        "update {t} set clicks = -5 where clicks = 1",
        "negative count",
    ),
    (
        "orders.stg_fact_order",
        "update {t} set customer_id = 'nobody' where order_id = 'k1'",
        "link to a customer that never arrives",
    ),
    (
        "orders.stg_fact_order",
        "update {t} set line_total_amount = line_total_amount + 5, order_total_amount = order_total_amount + 5 where order_id = 'k2'",
        "line total that is not quantity x price",
    ),
    (
        "orders.stg_fact_order",
        "update {t} set order_total_amount = order_total_amount + 5 where order_id = 'k3'",
        "order total that is not the sum of its lines",
    ),
    (
        "engineering.stg_fact_deployment",
        "update {t} set load_timestamp = current_timestamp - interval 10 day",
        "feed not loaded for ten days",
    ),
    (
        "marketing.stg_fact_web_event",
        "update {t} set event_timestamp = current_timestamp + interval 30 day where web_event_id = 'k1'",
        "event in the future",
    ),
    (
        "subscriptions.stg_fact_invoice",
        "insert into {t} select * from {t} where invoice_id = 'k1'",
        "the same invoice sent twice",
    ),
    (
        "reference_data.stg_dim_vendor",
        "update {t} set vendor_id = null where vendor_id = 'k1'",
        "a vendor with no ID",
    ),
]


def damage_feeds(run: Run) -> None:
    """Apply each fault to its feed."""
    with duckdb.connect(str(run.work / "integrated_db.duckdb")) as db:
        for feed, sql, _ in DAMAGE:
            db.execute(sql.format(t=feed))


def metric(run: Run, table: str, column: str | None, field: str) -> object:
    """One recorded value: a column's, or the table's when column is None."""
    where = "column_name is null" if column is None else f"column_name = '{column}'"
    sql = f"select {field} from dq_metrics where table_name = '{table}' and {where}"  # noqa: S608
    rows = run.query(sql)
    return rows[0][0] if rows else None


def clean_run(run: Run) -> None:
    """Clean feeds: everything passes and every score is clean."""
    LOG.info("clean feeds")
    check("the run log is created", run.dbt("run --select dbt_run_log", 1), True)
    check("build and every test passes", run.dbt("build", 1), True)
    check(
        "the build was written to the run log",
        run.query("select count(*) > 1000 from dbt_run_log")[0][0],
        True,
    )
    check("the metadata facts build", run.dbt("run --select metadata", 1), True)
    check(
        "runs and the normalisation of the feeds are described",
        run.query(
            "select (select count(*) from fact_pipeline_run) > 100, "
            "(select count(*) from normalization_model) > 100, "
            "(select count(*) from normalization_model_column) > 1000"
        )[0],
        (True, True, True),
    )
    check(
        "a clean build raises no alerts",
        run.query("select count(*) from fact_alert where status = 'Open'")[0][0],
        0,
    )
    check("scores are recorded", run.dbt("run-operation record_dq_metrics", 1), True)
    tables = len(models())
    check(
        "every model has a table-level row",
        run.query("select count(*) from dq_metrics where column_name is null")[0][0],
        tables,
    )
    check(
        "columns are recorded too",
        run.query(
            "select count(*) > 1000 from dq_metrics where column_name is not null"
        )[0][0],
        True,
    )
    check(
        "no table is below PASS",
        run.query("select count(*) from dq_scores where table_status = 'FAIL'")[0][0],
        0,
    )
    check(
        "no problems are counted",
        run.query(
            "select coalesce(sum(invalid_values), 0), coalesce(sum(duplicate_count), 0), "
            "coalesce(sum(waiting_for_a_record), 0) from dq_scores"
        )[0],
        (0, 0, 0),
    )
    check("feeds are fresh", run.dbt("source freshness", 1), True)


def damaged_run(run: Run) -> None:
    """Damaged feeds: each fault is caught where it should be."""
    LOG.info("damaged feeds")
    damage_feeds(run)
    check(
        "models still build",
        run.dbt(
            "run --full-refresh --select fact_pull_request fact_ad_performance_daily__paid_media fact_order fact_deployment fact_web_event fact_invoice",
            1,
        ),
        True,
    )
    check("the tests fail, because a key is missing", run.dbt("test", 1), False)
    check(
        "a feed with a missing key is an error",
        bool(
            run.tests_with(
                "source_dq_completeness_reference_data_stg_dim_vendor_vendor_id",
                {"fail", "error"},
            )
        ),
        True,
    )
    for model in (
        "fact_pull_request",
        "fact_ad_performance_daily__paid_media",
        "fact_deployment",
        "fact_web_event",
    ):
        check(
            f"{model} rule violation is a warning",
            bool(run.tests_with(f"dq_rules_{model}_", {"warn"})),
            True,
        )
    for test in ("order_line_totals_add_up", "order_totals_match_lines"):
        check(f"{test} warns", bool(run.tests_with(test, {"warn"})), True)
    check("scores are recorded", run.dbt("run-operation record_dq_metrics", 1), True)
    check(
        "created after merged is counted",
        metric(run, "fact_pull_request", "merged_at", "invalid_count"),
        1,
    )
    check(
        "a negative count is counted",
        metric(run, "fact_ad_performance_daily__paid_media", "clicks", "invalid_count"),
        1,
    )
    check(
        "a fact waiting for its customer is counted",
        metric(run, "fact_order", None, "orphaned_records"),
        1,
    )
    check(
        "a stale feed shows its age",
        float(str(metric(run, "fact_deployment", None, "freshness_hours") or 0))
        >= STALE_HOURS,
        True,
    )
    check(
        "a future event is counted",
        metric(run, "fact_web_event", "event_timestamp", "invalid_count"),
        1,
    )
    check(
        "a repeated invoice is counted",
        metric(run, "fact_invoice", None, "duplicate_count"),
        1,
    )
    check(
        "a damaged table scores below a clean one",
        run.query(
            "select (select table_score from dq_scores where table_name = 'fact_pull_request') "
            "< (select table_score from dq_scores where table_name = 'fact_issue')"
        )[0][0],
        True,
    )
    check(
        "a stale feed fails the freshness check", run.dbt("source freshness", 1), False
    )
    check("the metadata facts rebuild", run.dbt("run --select metadata", 1), True)
    alerts = {
        str(k): int(str(v))
        for k, v in run.query(
            "select alert_type, count(*) from fact_alert "
            "where status = 'Open' group by alert_type"
        )
    }
    check("a failing test raises an alert", alerts.get("Test Failure", 0) >= 1, True)
    check("a test warning raises an alert", alerts.get("Test Warning", 0) >= 1, True)
    check("a failing table raises an alert", alerts.get("Data Quality", 0) >= 1, True)


def main() -> int:
    """Run both halves."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None)
    load_feeds(run)
    clean_run(run)
    if not FAILURES:
        damaged_run(run)
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
