"""Build every domain on DuckDB from made-up feeds and check that every link resolves.

A stand-in ``INTEGRATED_DB`` is created from the column lists in ``models/sources.yml``
and filled with three rows per feed whose IDs match across feeds. So any link that
points at the unknown member is a fault in a model, not in the data::

    python run_all_domains.py
"""

from __future__ import annotations

import datetime
import logging
import re
import sys
from collections.abc import Iterator

import duckdb
import yaml
from run_scenarios import CHECKS, FAILURES, PROJECT, Run, check, layout

LOG = logging.getLogger("composite_scenarios")
ROWS = 3
MIN_COMMENTS = 3000
FIXED_ROWS = {
    "dim_ad_platform": 9,  # eight platforms and the unknown member
    "dim_date": 9497,  # 2015-01-01 to 2040-12-31
    "dim_time": 86400,  # every second of a day
}
# facts built by their own SQL from other models: totals and snapshots, so the count follows the dates
DERIVED = {
    "fact_purchase_order_match",
    "fact_procure_to_pay_cycle",
    "fact_inventory_balance_monthly",
    "fact_order_to_cash_cycle",
    "fact_quota_attainment",
    "fact_fx_rate_daily",  # a row a day for each pair and rate type, carried forward
    "fact_headcount_monthly",
    "fact_revenue_retention_monthly",
    "fact_customer_lifecycle_monthly",
    "fact_customer_acquisition_monthly",
    "fact_experiment_result",
    # customer matching: the count follows which records look alike
    "stg_identity_customer",
    "bridge_customer_identity",
    "dim_unified_customer",
    "fact_utilization_monthly",
    "fact_work_item_monthly",
}
# pairs of records that look alike: the made-up records are all different
MAY_BE_EMPTY = {"bridge_customer_match"}


def feeds() -> Iterator[tuple[str, str, list[dict[str, str]]]]:
    """Yield ``(schema, table, columns)`` for every declared source."""
    spec = yaml.safe_load(layout.feeds_file().read_text("utf-8"))
    for source in spec["sources"]:
        for table in source["tables"]:
            yield source["schema"], table["name"], table["columns"]


# values reports filter on: a platform from the fixed list, live subscriptions, cancellations
FIXED_VALUES = {
    "source_system": "'sys'",
    "status": "'active'",
    "campaign_type": "'automated'",
    "event_type": "'customer.subscription.deleted'",
    "target_subtype": "'Monthly'",
    "score_type": "'Churn'",
    "account_type": "'Asset'",
    "is_closing_entry": "false",  # a closing entry is left out of the profit and loss
    "is_test_account": "false",  # a test account is not a customer to segment
    "account_sub_type": "'Accounts Receivable'",
    "employment_status": "'Active'",
    "issue_type": "'incident'",
    "incident_severity": "'P1'",
    "effective_end_date": "null",  # targets that have not ended
    "valid_to_date": "null",  # prices still in force
    "request_status": "'approved'",  # absence counts approved leave only
    "is_archived": "false",
    "entry_status": "'Approved'",  # utilisation counts approved and invoiced time
    "scenario": "'Actual'",  # balance sheet, working capital and intercompany read actuals
}


def row_value(column: str, row: int) -> str:
    """A value that depends on the row, or an empty string for the usual rules."""
    if column == "to_currency_code":
        return f"'k{row % ROWS + 1}'"  # another currency's row: a rate between two
    if column == "line_total_amount":
        return str(row * row)  # quantity x price - discount + tax
    if column == "order_total_amount":
        return str(row * row + 2 * row)  # lines, tip and fees, less the order discount
    if column == "order_channel":
        return (
            "'POS'" if row == 1 else "'Online'"
        )  # store and e-commerce reports each read one channel
    if column == "event_name" and row == 1:
        return FIXED_VALUES["event_type"]  # one feature owns the name events use
    return ""


def value(column: str, kind: str, row: int) -> str:
    """SQL literal for one made-up value; the same column and row always match.

    Dates fall in the last few days, because reports look at recent windows.
    """
    day = datetime.date.today() - datetime.timedelta(days=ROWS + 1 - row)
    if column == "is_deleted":
        return "null"  # the made-up rows are live
    if column == "created_date":
        # a record made weeks ago, so a report of complete weeks has some whatever day of the week it is run
        return f"date '{datetime.date.today() - datetime.timedelta(days=28 + row)}'"
    if column == "termination_date" and row > 1:
        return "null"  # one has left; the rest still work there
    if column == "is_cancelled" and row != 2:
        return "false"  # one order is cancelled, and not the only shop one
    if column.endswith("platform"):
        return "'google'"
    if column == "scenario" and row == 2:
        return "'Forecast'"  # one balance to score against the actuals
    if column in {"period_start_date", "period_end_date"} and row == 2:
        # a period finished before this month, for forecast accuracy to score
        last_end = datetime.date.today().replace(day=1) - datetime.timedelta(days=1)
        edge = last_end.replace(day=1) if column == "period_start_date" else last_end
        return f"date '{edge}'"
    if column in FIXED_VALUES:
        return FIXED_VALUES[column]
    special = row_value(column, row)
    if special:
        return special
    if column.endswith("time_key"):
        return str(120000 + row)  # 12:00:0n
    if column.endswith("date_key"):
        return day.strftime("%Y%m%d")
    by_type = {
        "timestamp": f"timestamp '{day} 10:00:00'",
        "date": f"date '{day}'",
        "number": str(row),
        "float": str(row),
        "int": str(row),
        "decimal": str(row),
        "boolean": "true",
    }
    matches = (literal for name, literal in by_type.items() if kind.startswith(name))
    return next(matches, f"'k{row}'")


def column_type(column: str, kind: str) -> str:
    """DuckDB type for a Snowflake column type."""
    if column.endswith("_id"):
        return "varchar"
    if column.endswith(("date_key", "time_key")):
        return "bigint"
    for prefix, duck in (("timestamp", "timestamp"), ("date", "date")):
        if kind.startswith(prefix):
            return duck
    if kind.startswith(("number", "float", "int", "decimal")):
        return "decimal(38,6)"
    return "boolean" if kind.startswith("boolean") else "varchar"


def load_feeds(run: Run) -> int:
    """Create and fill the stand-in staging tables."""
    count = 0
    with duckdb.connect(str(run.work / "integrated_db.duckdb")) as db:
        for schema, table, columns in feeds():
            db.execute(f"create schema if not exists {schema}")
            definitions = ", ".join(
                f'"{c["name"]}" {column_type(c["name"], c["data_type"])}'
                for c in columns
            )
            db.execute(f"create table {schema}.{table} ({definitions})")
            for row in range(1, ROWS + 1):
                values = ", ".join(
                    value(c["name"], c["data_type"], row) for c in columns
                )
                db.execute(f"insert into {schema}.{table} values ({values})")  # noqa: S608
            count += 1
    return count


def models() -> dict[str, tuple[str, list[str]]]:
    """Map each tested model to its key column and its linked columns."""
    found = {}
    for path in layout.model_files("_*.yml"):
        if layout.project_of(path) in {"metadata", "data_quality", "reporting"}:
            continue
        for model in yaml.safe_load(path.read_text("utf-8")).get("models", []):
            columns = model.get("columns")
            if not columns:
                continue
            tests = {c["name"]: str(c.get("data_tests", "")) for c in columns}
            keys = [n for n, t in tests.items() if "unique" in t]
            if not keys:
                continue
            calendar = ("ref('dim_date')", "ref('dim_time')")
            links = [
                n
                for n, t in tests.items()
                if "relationships" in t and not any(c in t for c in calendar)
            ]
            found[model["name"]] = (keys[0], links)
    return found


def unresolved(run: Run) -> list[str]:
    """Linked columns that fell back to the unknown member."""
    bad = []
    for model, (key, links) in models().items():
        for column in links:
            sql = (
                f"select count(*) from {model} "  # noqa: S608
                f"where {column} = '-1' and {key} <> '-1'"
            )
            missed = run.query(sql)[0][0]
            if missed:
                bad.append(f"{model}.{column}: {missed}")
    return bad


def wrong_row_counts(run: Run) -> list[str]:
    """Facts should hold the three rows; dimensions three plus the unknown member.

    Derived facts need at least one row.
    """
    bad = []
    for model in models():
        default = ROWS if model.startswith(("fact_", "bridge_")) else ROWS + 1
        expected = FIXED_ROWS.get(model, default)
        actual = run.query(f"select count(*) from {model}")[0][0]  # noqa: S608
        if model in MAY_BE_EMPTY:
            continue
        if model in DERIVED:
            if not actual:
                bad.append(f"{model}: empty")
        elif actual != expected:
            bad.append(f"{model}: {actual}, expected {expected}")
    return bad


def contents(run: Run) -> list[str]:
    """Every row of every model, for comparing runs."""
    return [
        row
        for model in sorted(models())
        for row in sorted(map(str, run.query(f"select * from {model}")))  # noqa: S608
    ]


# columns a model makes itself, so they are not the feed's value
MADE_HERE = {
    "load_timestamp",
    "record_updated_timestamp",
    "record_created_timestamp",
    "batch_id",
    "is_deleted",
}


def feeds_columns(schema: str, table: str) -> list[dict[str, str]]:
    """The declared columns of one feed."""
    return next(c for s, t, c in feeds() if (s, t) == (schema, table))


# columns a model works out from another, so its value differs from the feed's on purpose:
# a time key comes from the event's timestamp, and an event type is mapped to the code set
WORKED_OUT = {"fact_subscription_mrr_movement.event_type"}


def feed_of(run: Run) -> dict[str, tuple[str, str]]:
    """Each model that reads exactly one feed: ``{model: (schema, table)}``, from the dbt graph."""
    nodes = layout.composed_nodes(run.work)
    sources = layout.composed_sources(run.work)
    found = {}
    for node in nodes.values():
        reads = [
            d
            for d in node.get("depends_on", {}).get("nodes", [])
            if d.startswith("source.") and ".pub_" not in d
        ]
        if node["resource_type"] == "model" and len(reads) == 1:
            source = sources[".".join(reads[0].split(".")[2:])]
            found[node["name"]] = (source["schema"], source["name"])
    return found


def arrived(run: Run) -> tuple[list[str], int]:
    """Values the feed gave that did not reach the model, and how many columns were compared.

    For every dimension and fact that reads one feed, each column the feed and the model share
    must hold the same values (the unknown member aside). A dropped, renamed, mis-typed or
    swapped column shows here.
    """
    bad: list[str] = []
    compared = 0
    tested = models()
    declared = {(s, t): c for s, t, c in feeds()}
    with duckdb.connect(str(run.work / "composite.duckdb"), read_only=True) as db:
        db.execute(
            f"attach '{(run.work / 'integrated_db.duckdb').as_posix()}' as feeds_db (read_only)"
        )
        for model, (schema, table) in sorted(feed_of(run).items()):
            if model not in tested:
                continue
            have = {  # noqa: S608
                r[0].lower()
                for r in db.execute(
                    f"select column_name from information_schema.columns where table_schema = 'main' and table_name = '{model}' and table_catalog <> 'feeds_db'"  # noqa: S608
                ).fetchall()
            }
            shared = [
                c["name"]
                for c in declared[schema, table]
                if c["name"].lower() in have and c["name"] not in MADE_HERE
            ]
            for column in shared:
                sql = (  # noqa: S608
                    "select (select list(v order by v) from (select cast(try_cast({c} as double) as varchar) v from main.{m} where {k} <> '-1'"
                    " and {c} is not null)) is not distinct from (select list(v order by v) from (select cast(try_cast({c} as double) as varchar) v from feeds_db.{s}.{t} where {c} is not null)), "
                    "(select list(v order by v) from (select cast({c} as varchar) v from main.{m} where {k} <> '-1' and {c} is not null)) is not distinct from "
                    "(select list(v order by v) from (select cast({c} as varchar) v from feeds_db.{s}.{t} where {c} is not null))"
                ).format(
                    c=f'"{column}"', m=model, k=tested[model][0], s=schema, t=table
                )
                numeric, text = db.execute(sql).fetchone()
                compared += 1
                if column.endswith("time_key") or f"{model}.{column}" in WORKED_OUT:
                    continue
                if not (numeric and text) and not (
                    numeric
                    and column.endswith(("amount", "price", "total", "cost", "rate"))
                ):
                    bad.append(f"{model}.{column}")
    return bad, compared


def unwatched_facts(run: Run) -> list[str]:
    """Facts that can wait for a record but are not in the ``warn_unresolved_links`` list."""
    built = {
        str(r[0])
        for r in run.query(
            "select table_name from duckdb_columns() where column_name = 'has_unresolved_link'"
        )
    }
    listed = set(
        re.findall(
            r"\('([a-z_0-9]+)', '[a-z_]+', '[a-z_]+'",
            (PROJECT / "tests" / "warn_unresolved_links.sql").read_text("utf-8"),
        )
    )
    return sorted(built - listed)


def comment_gaps(run: Run) -> tuple[list[str], int]:
    """Descriptions in the model yml that did not reach a comment, and how many were checked."""
    tables = {
        str(name): str(comment or "")
        for name, comment in run.query(
            "select table_name, comment from duckdb_tables() where schema_name = 'main' "
            "union all select view_name, comment from duckdb_views() where schema_name = 'main'"
        )
    }
    columns = {
        (str(table), str(column)): str(comment or "").strip()
        for table, column, comment in run.query(
            "select table_name, column_name, comment from duckdb_columns() "
            "where schema_name = 'main'"
        )
    }
    bad: list[str] = []
    checked = 0
    for path in layout.model_files("_*.yml"):
        if layout.project_of(path) == "reporting":
            continue
        for model in yaml.safe_load(path.read_text("utf-8")).get("models", []):
            name = model["name"]
            if name.startswith("ods_") or name not in tables:
                continue
            checked += 1
            if tables[name].strip() != model["description"].strip():
                bad.append(f"table {name}")
            for column in model.get("columns", []):
                text = column.get("description", "").strip()
                if text:
                    checked += 1
                    if columns.get((name, column["name"])) != text:
                        bad.append(f"{name}.{column['name']}")
    return bad, checked


# (damage, models to test, the test that should notice it, and its level)
DAMAGE = [
    (
        "update fact_order set quantity = -3 where quantity is not null",
        "fact_order",
        "dbt_utils_accepted_range_fact_order_quantity",
        "WARN",
    ),
    (
        "update fact_order set order_timestamp = '2099-01-01' where order_timestamp is not null",
        "fact_order",
        "dbt_utils_expression_is_true_fact_order_order_timestamp",
        "WARN",
    ),
    (
        "update fact_order set load_timestamp = '2020-01-01' where load_timestamp is not null",
        "fact_order",
        "dbt_utils_recency_fact_order_",
        "WARN",
    ),
    (
        "update fact_email_campaign_daily set deliveries = sends + 5 where sends is not null",
        "fact_email_campaign_daily",
        "dbt_utils_expression_is_true_fact_email_campaign_daily_deliveries",
        "WARN",
    ),
    (
        "update dim_ticket_category set parent_category_key = 'zzz' where ticket_category_key <> '-1'",
        "dim_ticket_category",
        "relationships_dim_ticket_category_parent_category_key",
        "WARN",
    ),
    (
        "update dim_customer set customer_durable_key = null where customer_key <> '-1'",
        "dim_customer",
        "not_null_dim_customer_customer_durable_key",
        "WARN",
    ),
    (
        "delete from dim_ad_platform where platform_key = '-1'",
        "dim_ad_platform",
        "has_unknown_member_dim_ad_platform_platform_key",
        "ERROR",
    ),
    (
        "update dim_ad_platform set platform = null where platform = 'google'",
        "dim_ad_platform",
        "not_null_dim_ad_platform_platform",
        "WARN",
    ),
    (
        "update dim_ad_platform set platform_category = 'other' where platform = 'tiktok'",
        "dim_ad_platform",
        "accepted_values_dim_ad_platform_platform_category",
        "WARN",
    ),
    (
        "update fact_order set date_key = '19000101' where date_key is not null",
        "fact_order",
        "relationships_fact_order_date_key",
        "WARN",
    ),
    (
        "update ods_ad_account_paid_media set is_current = false",
        "ods_ad_account_paid_media",
        "scd2_one_current_row_ods_ad_account_paid_media",
        "ERROR",
    ),
    (
        "update ods_ad_account_paid_media set valid_to = valid_from",
        "ods_ad_account_paid_media",
        "scd2_valid_range_ods_ad_account_paid_media",
        "ERROR",
    ),
    (
        "insert into ods_ad_account_paid_media select * replace (valid_from + interval 1 day as valid_from) from ods_ad_account_paid_media limit 1",
        "ods_ad_account_paid_media",
        "scd2_contiguous_history_ods_ad_account_paid_media",
        "ERROR",
    ),
    (
        "delete from dim_date where full_date = (select min(full_date) + interval 3 day from dim_date)",
        "calendar_has_no_gaps",
        "calendar_has_no_gaps",
        "ERROR",
    ),
    (
        "delete from dim_time where time_key = 120000",
        "time_has_every_second",
        "time_has_every_second",
        "ERROR",
    ),
    (
        "update code_map set standard_value = 'not a standard value'",
        "code_map_is_valid",
        "code_map_is_valid",
        "ERROR",
    ),
    (
        "update fact_general_ledger set base_currency_debit = coalesce(base_currency_debit, 0) + 500",
        "journal_entries_balance",
        "journal_entries_balance",
        "WARN",
    ),
    (
        "update fact_inventory_transaction set transaction_type = 'Receipt', quantity = -5",
        "stock_movement_sign_matches_type",
        "stock_movement_sign_matches_type",
        "WARN",
    ),
    (
        "insert into normalization_model select * from normalization_model limit 1",
        "metadata_keys_are_unique",
        "metadata_keys_are_unique",
        "ERROR",
    ),
    (
        "insert into dim_feature select * from dim_feature where feature_key <> '-1' limit 1",
        "unique_feature_event_name",
        "unique_feature_event_name",
        "ERROR",
    ),
    (
        "update fact_order set has_unresolved_link = true",
        "warn_unresolved_links",
        "warn_unresolved_links",
        "WARN",
    ),
    (
        "insert into dq_metrics (run_id, metric_date, table_name, column_name, total_records, overall_dq_score)"
        " values ('r1', current_date, 'damaged_table', null, 100, 10)",
        "dq_scores",
        "dq_no_failing_tables_dq_scores",
        "WARN",
    ),
    (
        "insert into dq_metrics (run_id, metric_date, table_name, column_name, total_records, overall_dq_score)"
        " values ('r0', current_date - 1, 'shrunk_table', null, 100, 100), ('r1', current_date, 'shrunk_table', null, 10, 100)",
        "dq_scores",
        "dq_no_volume_drop_dq_scores",
        "WARN",
    ),
    (
        "insert into dim_customer select * replace ('other' as source_system) from dim_customer"
        " where customer_key <> '-1' limit 1",
        "customer_id_in_one_system",
        "customer_id_in_one_system",
        "WARN",
    ),
]


def new_tests_catch_damage(run: Run) -> list[str]:
    """Break the built tables one way at a time; return the damage no test noticed."""
    missed = []
    for sql, selected, test, level in DAMAGE:
        run.execute(sql)
        run.dbt(f"test --select {selected}", 1)
        wanted = {"warn"} if level == "WARN" else {"fail", "error"}
        if not run.tests_with(test, wanted):
            missed.append(f"{test} after: {sql}")
    return missed


def main() -> int:
    """Build all domains twice and check the result."""
    logging.basicConfig(level=logging.INFO, format="%(message)s", stream=sys.stdout)
    run = Run(demo_feeds=False, domains=None)
    LOG.info("%d feeds, %d dimensions and facts", load_feeds(run), len(models()))
    check("every domain builds and its tests pass", run.dbt("build", 1), True)
    if not FAILURES:
        check("every table has the expected rows", wrong_row_counts(run), [])
        check("every link finds its record", unresolved(run), [])
        gaps, checked = comment_gaps(run)
        LOG.info("%d table and column comments compared", checked)
        check("every description reaches a table or column comment", gaps[:5], [])
        check("the comparison covered the models", checked > MIN_COMMENTS, True)
        check(
            "every fact that can wait for a record is watched", unwatched_facts(run), []
        )
        gone, columns = arrived(run)
        LOG.info("%d feed columns compared with their model", columns)
        check("every feed value reaches its model", gone[:15], [])
        before = contents(run)
        check("a second run passes", run.dbt("build", 1), True)
        check("a second run changes nothing", contents(run) == before, True)
        check("the standard tests notice damage", new_tests_catch_damage(run), [])
        stored = run.query("select * from dbt_test__audit.dq_rules_fact_order_")
        check("the failing rows of a business rule are stored", len(stored) > 0, True)
    LOG.info("%d of %d checks passed", len(CHECKS) - len(FAILURES), len(CHECKS))
    return 1 if FAILURES else 0


if __name__ == "__main__":
    raise SystemExit(main())
