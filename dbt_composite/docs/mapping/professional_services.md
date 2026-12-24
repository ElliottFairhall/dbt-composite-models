# Professional services source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## fact_project_milestone

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `milestone_key` | varchar | derived | md5 of the grain (milestone_id); empty parts allowed. |  | new |
| `project_key` | varchar | derived | Hash of feed project_id matches `dim_project.project_key`; -1 when it has not arrived. |  | new |
| `owner_employee_key` | varchar | derived | Hash of feed owner_employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `due_date_key` | integer | derived | YYYYMMDD of feed due_date. |  | new |
| `days_late` | expression | derived | See the model SQL. |  | new |
| `is_complete` | expression | derived | See the model SQL. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_project_milestone.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_project_milestone.is_deleted | Passed through from the latest row. |  | new |
| `milestone_id` | varchar | stg_fact_project_milestone.milestone_id | Passed through from the latest row. |  | new |
| `project_id` | varchar | stg_fact_project_milestone.project_id | Passed through from the latest row. |  | new |
| `milestone_name` | varchar(255) | stg_fact_project_milestone.milestone_name | Passed through from the latest row. |  | new |
| `owner_employee_id` | varchar | stg_fact_project_milestone.owner_employee_id | Passed through from the latest row. |  | new |
| `due_date` | date | stg_fact_project_milestone.due_date | Passed through from the latest row. |  | new |
| `completed_date` | date | stg_fact_project_milestone.completed_date | Passed through from the latest row. |  | new |
| `status` | varchar(50) | stg_fact_project_milestone.status | Passed through from the latest row. |  | new |
| `percent_complete` | number(5,2) | stg_fact_project_milestone.percent_complete | Passed through from the latest row. |  | new |
| `is_billing_milestone` | boolean | stg_fact_project_milestone.is_billing_milestone | Passed through from the latest row. |  | new |
| `billing_amount` | number(18,2) | stg_fact_project_milestone.billing_amount | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_fact_project_milestone.currency_code | Passed through from the latest row. |  | new |
| `invoice_id` | varchar | stg_fact_project_milestone.invoice_id | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_project_milestone.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_project_milestone.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_project_milestone.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_project_milestone.batch_id | Passed through from the latest row. |  | staging only |

## fact_timesheet_entry

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `timesheet_entry_key` | varchar | derived | md5 of the grain (timesheet_entry_id); empty parts allowed. |  | new |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `project_key` | varchar | derived | Hash of feed project_id matches `dim_project.project_key`; -1 when it has not arrived. |  | new |
| `work_item_key` | varchar | derived | Hash of feed work_item_id matches `dim_work_item.work_item_key`; -1 when it has not arrived. |  | new |
| `approved_by_key` | varchar | derived | Hash of feed approved_by_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `work_date_key` | integer | derived | YYYYMMDD of feed work_date. |  | new |
| `non_billable_hours` | expression | derived | (coalesce(f.hours, 0) - coalesce(f.billable_hours, 0)) |  | new |
| `is_approved` | expression | derived | (f.entry_status in ('Approved', 'Invoiced')) |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_timesheet_entry.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_timesheet_entry.is_deleted | Passed through from the latest row. |  | new |
| `timesheet_entry_id` | varchar | stg_fact_timesheet_entry.timesheet_entry_id | Passed through from the latest row. |  | new |
| `work_date` | date | stg_fact_timesheet_entry.work_date | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_timesheet_entry.employee_id | Passed through from the latest row. |  | new |
| `project_id` | varchar | stg_fact_timesheet_entry.project_id | Passed through from the latest row. |  | new |
| `work_item_id` | varchar | stg_fact_timesheet_entry.work_item_id | Passed through from the latest row. |  | new |
| `task_name` | varchar(255) | stg_fact_timesheet_entry.task_name | Passed through from the latest row. |  | new |
| `activity_type` | varchar(50) | stg_fact_timesheet_entry.activity_type | Passed through from the latest row. |  | new |
| `hours` | number(9,2) | stg_fact_timesheet_entry.hours | Passed through from the latest row. |  | new |
| `billable_hours` | number(9,2) | stg_fact_timesheet_entry.billable_hours | Passed through from the latest row. |  | new |
| `is_billable` | boolean | stg_fact_timesheet_entry.is_billable | Passed through from the latest row. |  | new |
| `bill_rate` | number(18,2) | stg_fact_timesheet_entry.bill_rate | Passed through from the latest row. |  | new |
| `cost_rate` | number(18,2) | stg_fact_timesheet_entry.cost_rate | Passed through from the latest row. |  | new |
| `bill_amount` | number(18,2) | stg_fact_timesheet_entry.bill_amount | Passed through from the latest row. |  | new |
| `cost_amount` | number(18,2) | stg_fact_timesheet_entry.cost_amount | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_fact_timesheet_entry.currency_code | Passed through from the latest row. |  | new |
| `entry_status` | varchar(50) | stg_fact_timesheet_entry.entry_status | Passed through from the latest row. |  | new |
| `submitted_timestamp` | timestamp_ntz | stg_fact_timesheet_entry.submitted_timestamp | Passed through from the latest row. |  | new |
| `approved_by_id` | varchar | stg_fact_timesheet_entry.approved_by_id | Passed through from the latest row. |  | new |
| `approved_timestamp` | timestamp_ntz | stg_fact_timesheet_entry.approved_timestamp | Passed through from the latest row. |  | new |
| `invoice_id` | varchar | stg_fact_timesheet_entry.invoice_id | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_timesheet_entry.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_timesheet_entry.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_timesheet_entry.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_timesheet_entry.batch_id | Passed through from the latest row. |  | staging only |

## fact_utilization_monthly

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `utilization_key` |  | model SQL | See the model SQL. |  | new |
| `month_start_date_key` |  | model SQL | See the model SQL. |  | new |
| `non_billable_hours` |  | model SQL | See the model SQL. |  | new |
| `utilization_pct` |  | model SQL | See the model SQL. |  | new |
| `margin_amount` |  | model SQL | See the model SQL. |  | new |
