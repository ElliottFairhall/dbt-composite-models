# Metadata models

Last updated: 2026-12-09 · commit db737284a

The models in `models/metadata/` describe the project's own runs. They feed five operations reports and answer "what ran,
what failed, who uses what". Each is documented on its own below, then together.

## Models

### dbt_run_log

Every model, seed, snapshot and test result of every dbt invocation.

| | |
| --- | --- |
| Materialisation | incremental, `full_refresh: false`, empty select as the table shape |
| Written by | the `on-run-end` hook `log_run_results` |
| Grain | one row per node per invocation |
| Columns | `invocation_id`, `node_id`, `node_name`, `resource_type`, `status`, `started_at`, `completed_at`, `execution_seconds`, `rows_affected`, `message`, `trigger_type`, `target_name` |

The hook does nothing until the table exists (`dbt run --select dbt_run_log`) and for `run-operation`. Set
`--vars '{trigger_type: scheduled}'` to label how a run started. `rows_affected` comes from the adapter; DuckDB does not
give it, so it is empty locally. TODO: verify on Snowflake.

### fact_pipeline_run

One row per model, seed or snapshot run, from the log (tests are left out).

| | |
| --- | --- |
| Key | `pipeline_run_key`, a hash of the invocation and node |
| Status values | `Success`, `Failed`, `Skipped` |
| Read by | `dt_pipeline_health` |

dbt gives one row count per statement, so `rows_processed` is filled and inserted, updated and deleted are not. It reads
the log as it stood before this run, so it shows the previous run.

### fact_alert

Alerts from the log and from the data quality scores.

| Alert type | Raised when | Severity (placeholder) |
| --- | --- | --- |
| Pipeline Failure | a model, seed or snapshot errors | Critical |
| Test Failure | a test fails | High |
| Test Warning | a warn-level test finds rows | Medium |
| Data Quality | `dq_scores` shows WARN or FAIL for a table | Medium (WARN), High (FAIL) |

A log alert is `Resolved` once the same node passes on a later run; otherwise `Open`. Data quality alerts are `Open` while
the latest score is below PASS. `related_pipeline_run_key` joins a failed model to `fact_pipeline_run`. `date_key` and
`time_key` use the same `YYYYMMDD` and `HHMMSS` keys as `dim_date` and `dim_time`. Read by `dt_alert_summary`.

### fact_report_usage

Who ran which report, from `SNOWFLAKE.ACCOUNT_USAGE.ACCESS_HISTORY` and `QUERY_HISTORY` for the reporting objects, over the
last `report_usage_days` days (30).

Needs an Enterprise edition account, `IMPORTED PRIVILEGES` on the `SNOWFLAKE` database for the dbt role, and allows for a
lag of up to three hours. It is empty on DuckDB, so `vw_reporting_health` is the one report the local check lets be empty.
Not run on Snowflake. `business_unit_id` is always null: nothing records it.

### normalization_model and normalization_model_column

A description of each dimension and fact that reads a feed: source table, target table, how duplicates are picked, and the
feed's columns with type, business-key flag and required flag. Generated from the dbt graph at compile time, so it
follows the models and shows only enabled domains. `vw_normalization_view_sql` turns it into the `CREATE VIEW` text.

Unfinished types in `sources.yml` (`number(5,`) are closed with `, 0)` in the output.

## Using them together

![dbt build writes the run log through a hook; the log feeds the pipeline run and alert facts; quality scores feed alerts; account usage feeds report usage](diagrams/metadata-flow.png)

Source: [metadata-flow.drawio](diagrams/metadata-flow.drawio).

- **What failed and how long did it take:** join `fact_alert` to `fact_pipeline_run` on `related_pipeline_run_key`
  (recipe 6 in [using-together.md](using-together.md)).
- **Is it still failing:** `fact_alert.status`; compare the alert's time with the latest `dbt_run_log` row for the node.
- **Which reports nobody opens:** left join the reporting model names (`docs/reports.md`) to `fact_report_usage`.
- **Which feed does a model read and what is required:** `normalization_model_column` filtered on `model_name`.

## Rationale

- The run log is written by an `on-run-end` hook rather than read back from dbt artefacts. This avoids a file load step
  and works with the adapter alone. The reason is inferred from the code; it is not recorded elsewhere in the repository.
- The log table is an incremental model with an empty select so that dbt owns its definition and a full refresh cannot
  lose history; the hook, not the model, adds rows.
- `fact_pipeline_run` and `fact_alert` are plain tables rebuilt from the log. The log is the history, so they hold no state
  of their own.

## Known gaps

- Facts lag one run behind the log.
- Severities and the owner team are placeholders.
- No alert routing; nothing is sent.
- The report-usage and `rows_affected` paths are unverified on Snowflake.
