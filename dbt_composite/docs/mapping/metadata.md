# Metadata source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dbt_run_log

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `invocation_id` | varchar | model SQL | See the model SQL. |  | new |
| `node_id` | varchar | model SQL | See the model SQL. |  | new |
| `node_name` | varchar | model SQL | See the model SQL. |  | new |
| `resource_type` | varchar | model SQL | See the model SQL. |  | new |
| `status` | varchar | model SQL | See the model SQL. |  | new |
| `started_at` | timestamp_ntz | model SQL | See the model SQL. |  | new |
| `completed_at` | timestamp_ntz | model SQL | See the model SQL. |  | new |
| `execution_seconds` | decimal(12,3) | model SQL | See the model SQL. |  | new |
| `rows_affected` | bigint | model SQL | See the model SQL. |  | new |
| `message` | varchar | model SQL | See the model SQL. |  | new |
| `trigger_type` | varchar | model SQL | See the model SQL. |  | new |
| `target_name` | varchar | model SQL | See the model SQL. |  | new |

## fact_alert

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `alert_key` | varchar | model SQL | See the model SQL. | ALERT_KEY | type was number(38,0) |
| `alert_id` | varchar | model SQL | See the model SQL. | ALERT_ID | type was varchar(100) |
| `alert_type` | varchar | model SQL | See the model SQL. | ALERT_TYPE | type was varchar(50) |
| `severity` | varchar | model SQL | See the model SQL. | SEVERITY | type was varchar(20) |
| `alert_message` | varchar | model SQL | See the model SQL. | ALERT_MESSAGE | type was string |
| `related_pipeline_run_key` | varchar | model SQL | See the model SQL. | RELATED_PIPELINE_RUN_KEY | type was number(38,0) |
| `date_key` | integer | model SQL | See the model SQL. | DATE_KEY | type was number(8,0) |
| `time_key` | integer | model SQL | See the model SQL. | TIME_KEY | type was number(6,0) |
| `owner_team` | varchar | model SQL | See the model SQL. | OWNER_TEAM | type was varchar(100) |
| `status` | varchar | model SQL | See the model SQL. | STATUS | type was varchar(20) |
| `resolution_message` | varchar | model SQL | See the model SQL. | RESOLUTION_MESSAGE | type was string |
| `source_system` | varchar | model SQL | See the model SQL. | SOURCE_SYSTEM | type was varchar(50) |
| `batch_id` | bigint | model SQL | See the model SQL. | BATCH_ID | type was number(38,0) |
| `record_created_timestamp` | timestamp_ntz | model SQL | See the model SQL. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | model SQL | See the model SQL. | RECORD_UPDATED_TIMESTAMP | same |

## fact_pipeline_run

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `pipeline_run_key` | varchar | model SQL | See the model SQL. | PIPELINE_RUN_KEY | type was number(38,0) |
| `pipeline_name` | varchar | model SQL | See the model SQL. | PIPELINE_NAME | type was varchar(100) |
| `pipeline_run_id` | varchar | model SQL | See the model SQL. | PIPELINE_RUN_ID | type was varchar(100) |
| `start_timestamp` | timestamp_ntz | model SQL | See the model SQL. | START_TIMESTAMP | type was timestamp_tz |
| `end_timestamp` | timestamp_ntz | model SQL | See the model SQL. | END_TIMESTAMP | type was timestamp_tz |
| `status` | varchar | model SQL | See the model SQL. | STATUS | type was varchar(20) |
| `rows_processed` | bigint | model SQL | See the model SQL. | ROWS_PROCESSED | type was number(38,0) |
| `rows_inserted` | bigint | model SQL | See the model SQL. | ROWS_INSERTED | type was number(38,0) |
| `rows_updated` | bigint | model SQL | See the model SQL. | ROWS_UPDATED | type was number(38,0) |
| `rows_deleted` | bigint | model SQL | See the model SQL. | ROWS_DELETED | type was number(38,0) |
| `error_message` | varchar | model SQL | See the model SQL. | ERROR_MESSAGE | type was string |
| `trigger_type` | varchar | model SQL | See the model SQL. | TRIGGER_TYPE | type was varchar(50) |
| `source_system` | varchar | model SQL | See the model SQL. | SOURCE_SYSTEM | type was varchar(50) |
| `target_object` | varchar | model SQL | See the model SQL. | TARGET_OBJECT | type was varchar(150) |
| `batch_id` | bigint | model SQL | See the model SQL. | BATCH_ID | type was number(38,0) |
| `record_created_timestamp` | timestamp_ntz | model SQL | See the model SQL. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | model SQL | See the model SQL. | RECORD_UPDATED_TIMESTAMP | same |

## fact_report_usage

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `report_usage_key` | varchar | model SQL | See the model SQL. | REPORT_USAGE_KEY | type was number(38,0) |
| `report_name` | varchar | model SQL | See the model SQL. | REPORT_NAME | type was varchar(255) |
| `report_type` | varchar | model SQL | See the model SQL. | REPORT_TYPE | type was varchar(50) |
| `view_name` | varchar | model SQL | See the model SQL. | VIEW_NAME | type was varchar(255) |
| `user_name` | varchar | model SQL | See the model SQL. | USER_NAME | type was varchar(100) |
| `user_role` | varchar | model SQL | See the model SQL. | USER_ROLE | type was varchar(100) |
| `business_unit_id` | varchar | model SQL | See the model SQL. | BUSINESS_UNIT_ID | type was varchar(50) |
| `execution_timestamp` | timestamp_ntz | model SQL | See the model SQL. | EXECUTION_TIMESTAMP | same |
| `rows_returned` | bigint | model SQL | See the model SQL. | ROWS_RETURNED | type was number(18,0) |
| `duration_ms` | bigint | model SQL | See the model SQL. | DURATION_MS | type was number(18,0) |
| `status` | varchar | model SQL | See the model SQL. | STATUS | type was varchar(20) |
| `error_message` | varchar | model SQL | See the model SQL. | ERROR_MESSAGE | type was string |
| `source_system` | varchar | model SQL | See the model SQL. | SOURCE_SYSTEM | type was varchar(100) |
| `record_created_timestamp` | timestamp_ntz | model SQL | See the model SQL. | RECORD_CREATED_TIMESTAMP | same |

## normalization_model

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `model_name` | varchar | model SQL | See the model SQL. | MODEL_NAME | type was varchar(200) |
| `source_database` | varchar | model SQL | See the model SQL. | SOURCE_DATABASE | type was varchar(100) |
| `source_schema` | varchar | model SQL | See the model SQL. | SOURCE_SCHEMA | type was varchar(100) |
| `source_table` | varchar | model SQL | See the model SQL. | SOURCE_TABLE | type was varchar(255) |
| `target_database` | varchar | model SQL | See the model SQL. | TARGET_DATABASE | type was varchar(100) |
| `target_schema` | varchar | model SQL | See the model SQL. | TARGET_SCHEMA | type was varchar(100) |
| `target_table` | varchar | model SQL | See the model SQL. | TARGET_TABLE | type was varchar(255) |
| `source_filter_condition` | varchar | model SQL | See the model SQL. | SOURCE_FILTER_CONDITION | type was string |
| `partition_by_expression` | varchar | model SQL | See the model SQL. | PARTITION_BY_EXPRESSION | type was string |
| `order_by_expression` | varchar | model SQL | See the model SQL. | ORDER_BY_EXPRESSION | type was string |
| `is_active` | boolean | model SQL | See the model SQL. | IS_ACTIVE | same |
| `model_description` | varchar | model SQL | See the model SQL. | MODEL_DESCRIPTION | type was string |
| `created_by` | varchar | model SQL | See the model SQL. | CREATED_BY | type was varchar(100) |
| `updated_by` | varchar | model SQL | See the model SQL. | UPDATED_BY | type was varchar(100) |
| `record_created_timestamp` | timestamp_ntz | model SQL | See the model SQL. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | model SQL | See the model SQL. | RECORD_UPDATED_TIMESTAMP | same |

## normalization_model_column

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `model_name` | varchar | model SQL | See the model SQL. | MODEL_NAME | type was varchar(200) |
| `column_name` | varchar | model SQL | See the model SQL. | COLUMN_NAME | type was varchar(255) |
| `source_expression` | varchar | model SQL | See the model SQL. | SOURCE_EXPRESSION | type was string |
| `target_data_type` | varchar | model SQL | See the model SQL. | TARGET_DATA_TYPE | type was varchar(100) |
| `ordinal_position` | integer | model SQL | See the model SQL. | ORDINAL_POSITION | type was number(5,0) |
| `is_business_key` | boolean | model SQL | See the model SQL. | IS_BUSINESS_KEY | same |
| `is_required` | boolean | model SQL | See the model SQL. | IS_REQUIRED | same |
| `default_expression` | varchar | model SQL | See the model SQL. | DEFAULT_EXPRESSION | type was string |
| `column_description` | varchar | model SQL | See the model SQL. | COLUMN_DESCRIPTION | type was string |
| `created_by` | varchar | model SQL | See the model SQL. | CREATED_BY | type was varchar(100) |
| `updated_by` | varchar | model SQL | See the model SQL. | UPDATED_BY | type was varchar(100) |
| `record_created_timestamp` | timestamp_ntz | model SQL | See the model SQL. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | model SQL | See the model SQL. | RECORD_UPDATED_TIMESTAMP | same |
