# Data quality

Last updated: 2026-12-12 · commit 455ae2619

What is checked, where each check lives, how the score is worked out and how to read it. Rules and thresholds are
placeholders chosen from column names; they need your review.

## What is checked

| Dimension | Check | Severity | Where it lives |
| --- | --- | --- | --- |
| Completeness | Feed key columns are filled (`dq_completeness`) | Error | `sources.yml`, 203 tests |
| Completeness | Required columns of a model are filled (`not_null`, leaving out the unknown member) | Warning | `_<domain>.yml`, from `meta.dq.required` |
| Uniqueness | Model keys are unique | Error | `_<domain>.yml` |
| Integrity | Every link finds a row (`relationships`) | Error | `_<domain>.yml` |
| Integrity | Every date key finds a row in `dim_date`, every time key one in `dim_time` | Warning | `_<domain>.yml` |
| Integrity | Every dimension holds its unknown member, key `-1` (`has_unknown_member`) | Error | `_<domain>.yml` |
| Validity | Accepted values (`accepted_values`) | Warning | `_<domain>.yml`, from `meta.dq.accepted` |
| Volume | A report returns rows (`has_rows`) | Warning | `reporting/*/_<area>.yml` |
| Integrity | Rows waiting for a dimension record | Score, warning test | `has_unresolved_link` |
| Validity | Counts are zero or more; timestamps not in the future; ordered pairs; accepted values | Warning | `meta.dq` via `dq_rules` |
| Consistency | Sends, deliveries and unique opens in order; hard bounces within bounces | Warning | `meta.dq.ordered` |
| Timeliness | Feed loaded within 48 hours (warn) and 7 days (error) | Warn, error | `source freshness` |
| Timeliness | A fact's newest load is recent (dimensions are left out, see below) | Warning | `meta.dq.freshness` |
| Volume | A table lost more than 50% of rows since the last run | Warning | `dq_no_volume_drop` |
| Consistency | Every journal entry balances in the base currency | Warning | `tests/journal_entries_balance.sql` |
| Consistency | A line total is quantity x price, less discount, plus tax | Warning | `tests/order_line_totals_add_up.sql` |
| Consistency | An order total is its lines, tax, tip and fees, less the order discount | Warning | `tests/order_totals_match_lines.sql` |
| Validity | Stock quantities are signed to match the movement type | Warning | `tests/stock_movement_sign_matches_type.sql` |

Structural problems are errors because the build should stop; business ranges warn because real data can legitimately
break a guess. The split is my default, not your decision: change it in the yml by setting `severity`.

## Standard tests

`generate_tests.py` adds dbt's standard tests from the same `meta.dq` rules and the model's columns, so the yml stays the
one place to read what a model is tested for. It adds only the tests a column or model lacks, so it can be run again
after adding a model. It added 763 tests:

| Test | Added to | Severity |
| --- | --- | --- |
| `not_null` | every required column that is not the key (the key already has `unique` and `not_null`) | Warn |
| `not_null` | the durable key of each history dimension | Warn |
| `relationships` | each date key to `dim_date`, each time key to `dim_time` | Warn |
| `relationships` | each self link (a parent category, page, product, manager) to its own dimension | Warn |
| `relationships` | `fact_alert.related_pipeline_run_key` to `fact_pipeline_run` | Warn |
| `accepted_values` | each `meta.dq.accepted` rule | Warn |
| `dbt_utils.accepted_range` | each `meta.dq.non_negative` column (minimum 0) | Warn |
| `dbt_utils.expression_is_true` | each `meta.dq.not_future` column (not later than tomorrow) and each `meta.dq.ordered` pair | Warn |
| `dbt_utils.recency` | each fact's `meta.dq.freshness` column (48 hours unless the rule says otherwise); not dimensions | Warn |
| `has_unknown_member` | each dimension, and `dim_ad_platform`, which inserts its own unknown member | Error |
| `has_rows` | each of the 122 reports | Warn |
| `unique`, `not_null`, `accepted_values` | keys and status columns of the metadata and data quality models | Warn |

In total the model yml now holds 356 `not_null`, 318 `relationships`, 263 `dbt_utils`, 122 `has_rows`, 113 `unique`,
108 `dq_rules`, 51 `has_unknown_member` and 8 `accepted_values` tests, plus the 96 history tests on the `ods_*` tables.

`not_null` on a dimension skips the unknown member, because that row has no business values by design. The same
exclusion is used for the recorded scores.

Every `meta.dq` rule now has a standard test as well as its part of `dq_rules`. That is deliberate: `dq_rules` feeds the
scores, the standard tests show up in `dbt docs` and in any tool that reads test results. The cost is that a broken rule
warns twice.

Freshness has three levels. `source freshness` checks the feed tables (all 105 have a `loaded_at_field`, warn at 48
hours, error at 7 days). `dbt_utils.recency` and `meta.dq.freshness` check that each fact's own newest load is recent.
Dimensions are not checked this way: a dimension row is rewritten only when the record changes, so a healthy feed of
unchanged records would make the newest load look old. A late dimension feed is caught by `source freshness`.
Reports are not checked for freshness; they read the models.

Sample feeds are the exception. They are loaded once, so their age says nothing about a pipeline and the facts built from
them would warn for ever. When `DBT_FEED_DATABASE` is not the real feeds (`INTEGRATED_DB`), `tools/dbt_pipeline.py` passes
`dq_check_freshness: false`, which the `dq_rules` freshness rule obeys, and leaves out the `dbt_utils.recency` tests with
`--exclude test_name:recency`. Against the real feeds both stay on.

### Packages

`dbt_utils` is the one package (`packages.yml`, version 1.3 to below 2.0; 1.4.2 is locked in `package-lock.yml`). Run
`dbt deps` once after a clone; the check scripts run it themselves when `dbt_packages/` is missing. `dbt_packages/` is
not committed.

Elementary is not installed. Its anomaly tests need about two weeks of history before they say anything, and I could not
confirm that its package runs on DuckDB, where every check here runs. TODO: verify on the Snowflake trial and decide
then. `dbt_expectations` adds nothing that `dbt_utils` and the custom tests do not already cover here.

### Stored failures

`dq_rules`, `dq_no_failing_tables` and `dq_no_volume_drop` store their failing rows (`store_failures`), in the schema
`dbt_test__audit` of the target database (the shared `generate_schema_name` uses a custom schema name as it is), one
table per test: 110 tables. Each is replaced on every test run and is empty when the
test passes. To see why a model's rules fail:

```sql
SELECT rule, violations FROM <database>.dbt_test__audit.dq_rules_fact_order_;
```

The other tests do not store failures: that would be about 1,700 tables. Turn it on for one test with
`config: {store_failures: true}` in the yml, or for a run with `dbt test --store-failures`.

## Rules per model

Each dimension and fact has a `meta.dq` block in its folder's yml. It sits under `config:`, where dbt v2 requires
custom keys:

```yaml
- name: fact_pull_request
  config:
    meta:
      dq:
        key: pr_key
        required: [pr_key, pr_id, source_system]
        non_negative: [review_count, commit_count]
        ordered:
          - [created_at, merged_at]
        freshness: {column: load_timestamp}
        dup_feed: [engineering, stg_fact_pull_request]
  data_tests:
    - dq_rules:
        config: {severity: warn}
```

| Key | Meaning |
| --- | --- |
| `key` | The model's key column |
| `required` | Columns that must be filled; their completeness counts towards the score |
| `non_negative` | Columns that must be zero or more |
| `not_future` | Date or timestamp columns not later than tomorrow |
| `ordered` | `[earlier, later]` pairs; earlier must not be after later |
| `accepted` | `{column: [allowed values]}` |
| `freshness` | `{column, max_age_hours}`; the newest value must be recent |
| `dup_feed` | `[source, table]`, the feed to compare against to count discarded duplicate rows |

The rules were generated from column names (`*_count`, `quantity`, event timestamps and so on). TODO: verify each
domain's rules with someone who knows the data.

## Recorded scores

`dbt run-operation record_dq_metrics` writes `dq_metrics`: one row per model (`column_name` is null) and one per column.
It replaces today's rows, so it can run more than once a day, and keeps earlier days. The table has the shape of the
older `DATA_QUALITY_METRICS` table, plus `run_id` and `freshness_hours`. A full refresh never empties it.

The unknown member `-1` is left out of every measure, because it is a placeholder, not data.

| Column | Meaning |
| --- | --- |
| `completeness_pct` | Share of rows with a value (scored only for required columns) |
| `validity_pct` | Share of rows passing the model's rules |
| `uniqueness_pct` | Model rows against distinct keys, or against the feed rows when `dup_feed` is set |
| `consistency_pct` | Share of fact rows with every link resolved |
| `overall_dq_score` | Mean of the components that apply; null when none apply |
| `dq_status` | `PASS` at or above 99, `WARN` at or above 95, `FAIL` below, `INFO` when nothing is scored |

`dq_scores` is a view with the latest run per table: the worst of the table-level score and its scored columns, the
change in rows since the previous run, waiting links and freshness.

Rationale: scoring only required columns stops optional columns that are legitimately empty from dragging a table down.
This is inferred from how the first run scored a dimension whose optional columns were empty; it is not recorded
elsewhere in the repository.

## Reading it with the other models

- `fact_alert` raises a `Data Quality` alert for every table at WARN or FAIL, and a `Test Failure` or `Test Warning`
  alert from the run log. See [metadata.md](metadata.md).
- A table with a high `waiting_for_a_record` after several runs means the dimension feed is missing records.
- A drop in `row_change_pct` with a healthy score usually means a partial load, not bad data.

## How the checks are proved

`python run_quality_check.py` builds clean feeds (every score clean), then injects nine faults into the feeds and checks
that each fault reaches the test or score meant to catch it:

| Fault | Caught by |
| --- | --- |
| A record created after it was merged | `dq_rules` warning, `invalid_count` |
| A negative count | `dq_rules` warning, `invalid_count` |
| An order for a customer that never arrives | `orphaned_records` |
| A feed not loaded for ten days | `freshness_hours`, `source freshness` |
| An event in the future | `dq_rules` warning, `invalid_count` |
| The same invoice sent twice | `duplicate_count` |
| A vendor with no ID | `dq_completeness` error |
| A line total that is not quantity x price | `order_line_totals_add_up` warning |
| An order total that is not the sum of its lines | `order_totals_match_lines` warning |

`python run_all_domains.py` then breaks the built tables on purpose and checks each new standard test notices:

| Damage | Test that must fire |
| --- | --- |
| The unknown member deleted from `dim_ad_platform` | `has_unknown_member` (error) |
| A required column emptied | `not_null` (warn) |
| A value outside the accepted list | `accepted_values` (warn) |
| A date key outside the calendar | `relationships` to `dim_date` (warn) |
| A negative quantity | `dbt_utils.accepted_range` (warn), and the row stored by `dq_rules` |
| An order timestamp in 2099 | `dbt_utils.expression_is_true` (warn) |
| Loads two years old | `dbt_utils.recency` (warn) |
| More deliveries than sends | `dbt_utils.expression_is_true` on the pair (warn) |
| A parent category that does not exist | `relationships` on the self link (warn) |
| An empty durable key | `not_null` (warn) |

`python run_reporting_check.py` empties `fact_order` and checks `has_rows` warns on a report that reads it. On a clean
build the only report `has_rows` flags is `vw_reporting_health`, which reads `SNOWFLAKE.ACCOUNT_USAGE` and has no rows
on DuckDB.

This is on made-up data in DuckDB. Real data will find cases these do not.

## Not done

- No Elementary and no Snowflake data metric functions (see Packages above).
- Not connected to the older ADMIN_DB data quality framework.
- No alert routing: alerts are rows in `fact_alert`, nothing sends them.
