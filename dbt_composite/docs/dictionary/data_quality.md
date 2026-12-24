# Data quality data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dq_metrics

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `run_id` | varchar | derived | dbt invocation that recorded the row. |  |
| `metric_date` | date | derived | Day the row was recorded; a day's rows are replaced when the operation runs again. |  |
| `table_name` | varchar | derived | The model measured. |  |
| `column_name` | varchar | derived | The column measured; empty on the row for the whole table. |  |
| `total_records` | bigint | derived | Rows in the model, leaving out the unknown member. |  |
| `null_count` | bigint | derived | Rows where the column is empty. |  |
| `completeness_pct` | decimal(7,2) | derived | Share of rows with a value; scored only for required columns. |  |
| `invalid_count` | bigint | derived | Rows breaking one of the model's rules for the column. |  |
| `validity_pct` | decimal(7,2) | derived | Share of rows passing the rules. |  |
| `duplicate_count` | bigint | derived | Feed rows that did not become a row of the model. |  |
| `uniqueness_pct` | decimal(7,2) | derived | Model rows as a share of feed rows, or of distinct keys. |  |
| `orphaned_records` | bigint | derived | Fact rows still waiting for a linked record. |  |
| `consistency_pct` | decimal(7,2) | derived | Share of fact rows with every link resolved. |  |
| `freshness_hours` | bigint | derived | Hours since the newest load. |  |
| `overall_dq_score` | decimal(7,2) | derived | Mean of the components that apply; empty when none do. |  |
| `dq_status` | varchar | derived | PASS, WARN, FAIL, or INFO when nothing is scored. |  |
| `load_timestamp` | timestamp_ntz | derived | When the row was recorded. |  |

## dq_scores

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `table_name` | varchar | derived | The model. |  |
| `metric_date` | date | derived | Day of the latest recorded run. |  |
| `total_records` | bigint | derived | Rows in the model at that run. |  |
| `previous_records` | bigint | derived | Rows at the run before. |  |
| `row_change_pct` | decimal(7,2) | derived | Change in rows since the run before. |  |
| `duplicate_count` | bigint | derived | Feed rows that did not become a row of the model. |  |
| `waiting_for_a_record` | bigint | derived | Fact rows still waiting for a linked record. |  |
| `freshness_hours` | bigint | derived | Hours since the newest load. |  |
| `columns_checked` | bigint | derived | Columns recorded for the model. |  |
| `columns_scored` | bigint | derived | Columns that carry a score. |  |
| `invalid_values` | bigint | derived | Values breaking a rule, across the columns. |  |
| `worst_column_score` | decimal(7,2) | derived | The lowest column score. |  |
| `table_score` | decimal(7,2) | derived | The lower of the table score and the worst column score. |  |
| `table_status` | varchar | derived | PASS, WARN, FAIL or INFO from table_score and the thresholds. |  |
