# Data quality source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dq_metrics

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `run_id` | varchar | model SQL | See the model SQL. |  | new |
| `metric_date` | date | model SQL | See the model SQL. | METRIC_DATE | same |
| `table_name` | varchar | model SQL | See the model SQL. | TABLE_NAME | type was varchar(100) |
| `column_name` | varchar | model SQL | See the model SQL. | COLUMN_NAME | type was varchar(100) |
| `total_records` | bigint | model SQL | See the model SQL. | TOTAL_RECORDS | type was number(38,0) |
| `null_count` | bigint | model SQL | See the model SQL. | NULL_COUNT | type was number(38,0) |
| `completeness_pct` | decimal(7,2) | model SQL | See the model SQL. | COMPLETENESS_PCT | type was number(5,2) |
| `invalid_count` | bigint | model SQL | See the model SQL. | INVALID_COUNT | type was number(38,0) |
| `validity_pct` | decimal(7,2) | model SQL | See the model SQL. | VALIDITY_PCT | type was number(5,2) |
| `duplicate_count` | bigint | model SQL | See the model SQL. | DUPLICATE_COUNT | type was number(38,0) |
| `uniqueness_pct` | decimal(7,2) | model SQL | See the model SQL. | UNIQUENESS_PCT | type was number(5,2) |
| `orphaned_records` | bigint | model SQL | See the model SQL. | ORPHANED_RECORDS | type was number(38,0) |
| `consistency_pct` | decimal(7,2) | model SQL | See the model SQL. | CONSISTENCY_PCT | type was number(5,2) |
| `freshness_hours` | bigint | model SQL | See the model SQL. |  | new |
| `overall_dq_score` | decimal(7,2) | model SQL | See the model SQL. | OVERALL_DQ_SCORE | type was number(5,2) |
| `dq_status` | varchar | model SQL | See the model SQL. | DQ_STATUS | type was varchar(20) |
| `load_timestamp` | timestamp_ntz | model SQL | See the model SQL. | LOAD_TIMESTAMP | same |

## dq_scores

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `table_name` | varchar | model SQL | See the model SQL. |  | new |
| `metric_date` | date | model SQL | See the model SQL. |  | new |
| `total_records` | bigint | model SQL | See the model SQL. |  | new |
| `previous_records` | bigint | model SQL | See the model SQL. |  | new |
| `row_change_pct` | decimal(7,2) | model SQL | See the model SQL. |  | new |
| `duplicate_count` | bigint | model SQL | See the model SQL. |  | new |
| `waiting_for_a_record` | bigint | model SQL | See the model SQL. |  | new |
| `freshness_hours` | bigint | model SQL | See the model SQL. |  | new |
| `columns_checked` | bigint | model SQL | See the model SQL. |  | new |
| `columns_scored` | bigint | model SQL | See the model SQL. |  | new |
| `invalid_values` | bigint | model SQL | See the model SQL. |  | new |
| `worst_column_score` | decimal(7,2) | model SQL | See the model SQL. |  | new |
| `table_score` | decimal(7,2) | model SQL | See the model SQL. |  | new |
| `table_status` | varchar | model SQL | See the model SQL. |  | new |
