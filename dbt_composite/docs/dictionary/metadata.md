# Metadata data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dbt_run_log

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `invocation_id` | varchar | derived | Identifier of the dbt invocation that produced the result. |  |
| `node_id` | varchar | derived | dbt unique id of the model, seed, snapshot or test. |  |
| `node_name` | varchar | derived | Name of the model, seed, snapshot or test. |  |
| `resource_type` | varchar | derived | model, seed, snapshot or test. |  |
| `status` | varchar | derived | dbt result: success, error, skipped, pass, fail or warn. |  |
| `started_at` | timestamp_ntz | derived | When the node began running. |  |
| `completed_at` | timestamp_ntz | derived | When the node finished. |  |
| `execution_seconds` | decimal(12,3) | derived | How long the node took, in seconds. |  |
| `rows_affected` | bigint | derived | Rows reported by the adapter for the statement; empty where the adapter gives none. |  |
| `message` | varchar | derived | dbt's message for the result, cut to 400 characters. |  |
| `trigger_type` | varchar | derived | How the run started (the trigger_type variable): manual unless set. |  |
| `target_name` | varchar | derived | The dbt target the run used. |  |

## fact_alert

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `alert_key` | varchar | derived | Key of the alert: a hash of the alert id. |  |
| `alert_id` | varchar | derived | Invocation and node for a run alert; table and date for a data quality alert. |  |
| `alert_type` | varchar | derived | Pipeline Failure, Pipeline Warning (a model that built with a warning; dbt v2 only), Test Failure, Test Warning or Data Quality. |  |
| `severity` | varchar | derived | Critical, High, Medium or Low. A placeholder scale that needs review. |  |
| `alert_message` | varchar | derived | What happened: the node and dbt's message, or the table and its score. |  |
| `related_pipeline_run_key` | varchar | derived | The failed run in fact_pipeline_run; empty for tests and data quality alerts. |  |
| `date_key` | integer | derived | Date the alert was raised as YYYYMMDD; joins to dim_date. |  |
| `time_key` | integer | derived | Time the alert was raised as HHMMSS; joins to dim_time. |  |
| `owner_team` | varchar | derived | Team that owns the fix: the alert_owner_team variable. |  |
| `status` | varchar | derived | Open, or Resolved when the node passed on a later run. |  |
| `resolution_message` | varchar | derived | Passed on a later run, when resolved. |  |
| `source_system` | varchar | derived | dbt for run alerts, dq_scores for data quality alerts. |  |
| `batch_id` | bigint | derived | Not used; always empty. |  |
| `record_created_timestamp` | timestamp_ntz | derived | When the alert was raised. |  |
| `record_updated_timestamp` | timestamp_ntz | derived | When the alert was raised. |  |

## fact_pipeline_run

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `pipeline_run_key` | varchar | derived | Key of the run: a hash of the invocation and the node. |  |
| `pipeline_name` | varchar | derived | Name of the model, seed or snapshot that ran. |  |
| `pipeline_run_id` | varchar | derived | Invocation id and node name. |  |
| `start_timestamp` | timestamp_ntz | derived | When the node began running. |  |
| `end_timestamp` | timestamp_ntz | derived | When the node finished. |  |
| `status` | varchar | derived | Success, Failed or Skipped. |  |
| `rows_processed` | bigint | derived | Rows reported for the statement. dbt gives one count, so inserted, updated and deleted are not split out. |  |
| `rows_inserted` | bigint | derived | Not available from dbt; always empty. |  |
| `rows_updated` | bigint | derived | Not available from dbt; always empty. |  |
| `rows_deleted` | bigint | derived | Not available from dbt; always empty. |  |
| `error_message` | varchar | derived | dbt's message for the result, where there is one. |  |
| `trigger_type` | varchar | derived | How the run started: manual unless the trigger_type variable is set. |  |
| `source_system` | varchar | derived | Always dbt. |  |
| `target_object` | varchar | derived | The model the run built. |  |
| `batch_id` | bigint | derived | Not used; always empty. |  |
| `record_created_timestamp` | timestamp_ntz | derived | When the node finished. |  |
| `record_updated_timestamp` | timestamp_ntz | derived | When the node finished. |  |

## fact_report_usage

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `report_usage_key` | varchar | derived | Key of the use: a hash of the query id and the report. |  |
| `report_name` | varchar | derived | The report (reporting model) that was read. |  |
| `report_type` | varchar | derived | dynamic_table or view. |  |
| `view_name` | varchar | derived | Same as report_name. |  |
| `user_name` | varchar | derived | Snowflake user who ran the query. |  |
| `user_role` | varchar | derived | Role the query ran under. |  |
| `business_unit_id` | varchar | derived | Not recorded anywhere; always empty. |  |
| `execution_timestamp` | timestamp_ntz | derived | When the query started. |  |
| `rows_returned` | bigint | derived | Rows the query produced. |  |
| `duration_ms` | bigint | derived | Total elapsed time in milliseconds. |  |
| `status` | varchar | derived | Success or Failed. |  |
| `error_message` | varchar | derived | Snowflake's error message for a failed query. |  |
| `source_system` | varchar | derived | snowflake_account_usage. |  |
| `record_created_timestamp` | timestamp_ntz | derived | When the query started. |  |

## normalization_model

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `model_name` | varchar | derived | The dbt model that reads a feed. |  |
| `source_database` | varchar | derived | Database of the feed. |  |
| `source_schema` | varchar | derived | Schema of the feed. |  |
| `source_table` | varchar | derived | The staging feed table. |  |
| `target_database` | varchar | derived | Database the model is built in. |  |
| `target_schema` | varchar | derived | Schema the model is built in. |  |
| `target_table` | varchar | derived | Table the model is built as. |  |
| `source_filter_condition` | varchar | derived | Not used; always empty. |  |
| `partition_by_expression` | varchar | derived | Business key columns that pick the latest row of each record. |  |
| `order_by_expression` | varchar | derived | How the latest row is chosen, newest load first. |  |
| `is_active` | boolean | derived | Always true: only enabled models are listed. |  |
| `model_description` | varchar | derived | Latest row per business key from the feed. |  |
| `created_by` | varchar | derived | Always dbt. |  |
| `updated_by` | varchar | derived | Always dbt. |  |
| `record_created_timestamp` | timestamp_ntz | derived | When dbt built the table. |  |
| `record_updated_timestamp` | timestamp_ntz | derived | When dbt built the table. |  |

## normalization_model_column

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `model_name` | varchar | derived | The dbt model that reads the feed. |  |
| `column_name` | varchar | derived | A column of the feed. |  |
| `source_expression` | varchar | derived | The feed column as it is read: the column name. |  |
| `target_data_type` | varchar | derived | The column's type in the feed. |  |
| `ordinal_position` | integer | derived | Position of the column in the feed. |  |
| `is_business_key` | boolean | derived | True when the column is part of the model's business key. |  |
| `is_required` | boolean | derived | True when the data quality rules require the column to be filled. |  |
| `default_expression` | varchar | derived | Not used; always empty. |  |
| `column_description` | varchar | derived | Not used; always empty. |  |
| `created_by` | varchar | derived | Always dbt. |  |
| `updated_by` | varchar | derived | Always dbt. |  |
| `record_created_timestamp` | timestamp_ntz | derived | When dbt built the table. |  |
| `record_updated_timestamp` | timestamp_ntz | derived | When dbt built the table. |  |
