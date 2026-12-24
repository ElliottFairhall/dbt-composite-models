# Work management source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_project

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `project_key` | varchar | derived | md5 of the business key (project_id); -1 when any part is null. |  | new |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` current version; -1 when it has not arrived. |  | new |
| `project_manager_key` | varchar | derived | Hash of feed project_manager_id finds the `dim_employee` current version; -1 when it has not arrived. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` current version; -1 when it has not arrived. |  | new |
| `budget_margin_amount` | expression | derived | (c.budget_amount - c.budget_cost) |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_project.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_project.is_deleted | Passed through from the latest row. |  | new |
| `project_id` | varchar | stg_dim_project.project_id | Passed through from the latest row. |  | new |
| `project_code` | varchar(50) | stg_dim_project.project_code | Passed through from the latest row. |  | new |
| `project_name` | varchar(255) | stg_dim_project.project_name | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_dim_project.customer_id | Passed through from the latest row. |  | new |
| `project_manager_id` | varchar | stg_dim_project.project_manager_id | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_dim_project.legal_entity_id | Passed through from the latest row. |  | new |
| `parent_project_id` | varchar | stg_dim_project.parent_project_id | Passed through from the latest row. |  | new |
| `opportunity_id` | varchar | stg_dim_project.opportunity_id | Passed through from the latest row. |  | new |
| `cost_center_id` | varchar | stg_dim_project.cost_center_id | Passed through from the latest row. |  | new |
| `project_type` | varchar(50) | stg_dim_project.project_type | Passed through from the latest row. |  | new |
| `practice_area` | varchar(100) | stg_dim_project.practice_area | Passed through from the latest row. |  | new |
| `billing_type` | varchar(50) | stg_dim_project.billing_type | Passed through from the latest row. |  | new |
| `status` | varchar(50) | stg_dim_project.status | Passed through from the latest row. |  | new |
| `start_date` | date | stg_dim_project.start_date | Passed through from the latest row. |  | new |
| `end_date` | date | stg_dim_project.end_date | Passed through from the latest row. |  | new |
| `budget_hours` | number(18,2) | stg_dim_project.budget_hours | Passed through from the latest row. |  | new |
| `budget_amount` | number(18,2) | stg_dim_project.budget_amount | Passed through from the latest row. |  | new |
| `budget_cost` | number(18,2) | stg_dim_project.budget_cost | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_dim_project.currency_code | Passed through from the latest row. |  | new |
| `is_billable` | boolean | stg_dim_project.is_billable | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_project.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_project.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_dim_project.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_dim_project.batch_id | Passed through from the latest row. |  | staging only |

## dim_project_risk

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `project_risk_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `project_risk_durable_key` | varchar | derived | md5 of the business key (project_risk_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `project_key` | varchar | derived | Hash of feed project_id matches `dim_project.project_key`; -1 when it has not arrived. |  | new |
| `owner_key` | varchar | derived | Hash of feed owner_employee_id finds the `dim_employee` current version; -1 when it has not arrived. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_project_risk.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_project_risk.is_deleted | Passed through from the version's history row. |  | new |
| `project_risk_id` | varchar | stg_dim_project_risk.project_risk_id | Passed through from the version's history row. |  | new |
| `project_id` | varchar | stg_dim_project_risk.project_id | Passed through from the version's history row. |  | new |
| `owner_employee_id` | varchar | stg_dim_project_risk.owner_employee_id | Passed through from the version's history row. |  | new |
| `risk_title` | varchar(255) | stg_dim_project_risk.risk_title | Passed through from the version's history row. |  | new |
| `log_type` | varchar(50) | stg_dim_project_risk.log_type | Passed through from the version's history row. |  | new |
| `severity` | varchar(50) | stg_dim_project_risk.severity | Passed through from the version's history row. |  | new |
| `log_status` | varchar(50) | stg_dim_project_risk.log_status | Passed through from the version's history row. |  | new |
| `raised_date` | date | stg_dim_project_risk.raised_date | Passed through from the version's history row. |  | new |
| `target_date` | date | stg_dim_project_risk.target_date | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_project_risk.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_project_risk.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(50) | stg_dim_project_risk.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_project_risk.batch_id | Passed through from the version's history row. |  | staging only |

## dim_sprint

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `sprint_key` | varchar | derived | md5 of the business key (sprint_id); -1 when any part is null. |  | new |
| `project_key` | varchar | derived | Hash of feed project_id matches `dim_project.project_key`; -1 when it has not arrived. |  | new |
| `completion_pct` | expression | derived | See the model SQL. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_sprint.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_sprint.is_deleted | Passed through from the latest row. |  | new |
| `sprint_id` | varchar | stg_dim_sprint.sprint_id | Passed through from the latest row. |  | new |
| `sprint_name` | varchar(255) | stg_dim_sprint.sprint_name | Passed through from the latest row. |  | new |
| `project_id` | varchar | stg_dim_sprint.project_id | Passed through from the latest row. |  | new |
| `team_name` | varchar(255) | stg_dim_sprint.team_name | Passed through from the latest row. |  | new |
| `status` | varchar(50) | stg_dim_sprint.status | Passed through from the latest row. |  | new |
| `goal` | varchar(1000) | stg_dim_sprint.goal | Passed through from the latest row. |  | new |
| `start_date` | date | stg_dim_sprint.start_date | Passed through from the latest row. |  | new |
| `end_date` | date | stg_dim_sprint.end_date | Passed through from the latest row. |  | new |
| `committed_points` | number(9,2) | stg_dim_sprint.committed_points | Passed through from the latest row. |  | new |
| `completed_points` | number(9,2) | stg_dim_sprint.completed_points | Passed through from the latest row. |  | new |
| `committed_items` | number(9,0) | stg_dim_sprint.committed_items | Passed through from the latest row. |  | new |
| `completed_items` | number(9,0) | stg_dim_sprint.completed_items | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_sprint.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_sprint.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_dim_sprint.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_dim_sprint.batch_id | Passed through from the latest row. |  | staging only |

## dim_work_item

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `work_item_key` | varchar | derived | md5 of the business key (work_item_id); -1 when any part is null. |  | new |
| `project_key` | varchar | derived | Hash of feed project_id matches `dim_project.project_key`; -1 when it has not arrived. |  | new |
| `sprint_key` | varchar | derived | Hash of feed sprint_id matches `dim_sprint.sprint_key`; -1 when it has not arrived. |  | new |
| `assignee_key` | varchar | derived | Hash of feed assignee_employee_id finds the `dim_employee` current version; -1 when it has not arrived. |  | new |
| `reporter_key` | varchar | derived | Hash of feed reporter_employee_id finds the `dim_employee` current version; -1 when it has not arrived. |  | new |
| `is_open` | expression | derived | See the model SQL. |  | new |
| `is_complete` | expression | derived | See the model SQL. |  | new |
| `is_late` | expression | derived | See the model SQL. |  | new |
| `cycle_time_days` | expression | derived | See the model SQL. |  | new |
| `hours_variance` | expression | derived | See the model SQL. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_work_item.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_work_item.is_deleted | Passed through from the latest row. |  | new |
| `work_item_id` | varchar | stg_dim_work_item.work_item_id | Passed through from the latest row. |  | new |
| `work_item_code` | varchar(100) | stg_dim_work_item.work_item_code | Passed through from the latest row. |  | new |
| `title` | varchar(1000) | stg_dim_work_item.title | Passed through from the latest row. |  | new |
| `item_type` | varchar(50) | stg_dim_work_item.item_type | Passed through from the latest row. |  | new |
| `status` | varchar(50) | stg_dim_work_item.status | Passed through from the latest row. |  | new |
| `status_label` | varchar(100) | stg_dim_work_item.status_label | Passed through from the latest row. |  | new |
| `priority` | varchar(50) | stg_dim_work_item.priority | Passed through from the latest row. |  | new |
| `project_id` | varchar | stg_dim_work_item.project_id | Passed through from the latest row. |  | new |
| `sprint_id` | varchar | stg_dim_work_item.sprint_id | Passed through from the latest row. |  | new |
| `parent_work_item_id` | varchar | stg_dim_work_item.parent_work_item_id | Passed through from the latest row. |  | new |
| `section_name` | varchar(255) | stg_dim_work_item.section_name | Passed through from the latest row. |  | new |
| `team_name` | varchar(255) | stg_dim_work_item.team_name | Passed through from the latest row. |  | new |
| `assignee_employee_id` | varchar | stg_dim_work_item.assignee_employee_id | Passed through from the latest row. |  | new |
| `reporter_employee_id` | varchar | stg_dim_work_item.reporter_employee_id | Passed through from the latest row. |  | new |
| `created_timestamp` | timestamp_ntz | stg_dim_work_item.created_timestamp | Passed through from the latest row. |  | new |
| `start_date` | date | stg_dim_work_item.start_date | Passed through from the latest row. |  | new |
| `due_date` | date | stg_dim_work_item.due_date | Passed through from the latest row. |  | new |
| `completed_timestamp` | timestamp_ntz | stg_dim_work_item.completed_timestamp | Passed through from the latest row. |  | new |
| `estimate_hours` | number(18,2) | stg_dim_work_item.estimate_hours | Passed through from the latest row. |  | new |
| `actual_hours` | number(18,2) | stg_dim_work_item.actual_hours | Passed through from the latest row. |  | new |
| `story_points` | number(9,2) | stg_dim_work_item.story_points | Passed through from the latest row. |  | new |
| `percent_complete` | number(5,2) | stg_dim_work_item.percent_complete | Passed through from the latest row. |  | new |
| `is_blocked` | boolean | stg_dim_work_item.is_blocked | Passed through from the latest row. |  | new |
| `blocked_reason` | varchar(500) | stg_dim_work_item.blocked_reason | Passed through from the latest row. |  | new |
| `labels` | varchar(1000) | stg_dim_work_item.labels | Passed through from the latest row. |  | new |
| `is_archived` | boolean | stg_dim_work_item.is_archived | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_work_item.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_work_item.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_dim_work_item.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_dim_work_item.batch_id | Passed through from the latest row. |  | staging only |

## fact_resource_booking

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `resource_booking_key` | varchar | derived | md5 of the grain (booking_id); empty parts allowed. |  | new |
| `project_key` | varchar | derived | Hash of feed project_id matches `dim_project.project_key`; -1 when it has not arrived. |  | new |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `period_start_date_key` | integer | derived | YYYYMMDD of feed period_start_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_resource_booking.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_resource_booking.is_deleted | Passed through from the latest row. |  | new |
| `booking_id` | varchar | stg_fact_resource_booking.booking_id | Passed through from the latest row. |  | new |
| `project_id` | varchar | stg_fact_resource_booking.project_id | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_resource_booking.employee_id | Passed through from the latest row. |  | new |
| `period_start_date` | date | stg_fact_resource_booking.period_start_date | Passed through from the latest row. |  | new |
| `booked_hours` | number(9,2) | stg_fact_resource_booking.booked_hours | Passed through from the latest row. |  | new |
| `booking_status` | varchar(50) | stg_fact_resource_booking.booking_status | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_resource_booking.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_resource_booking.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_resource_booking.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_resource_booking.batch_id | Passed through from the latest row. |  | staging only |

## fact_work_item_monthly

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `work_item_monthly_key` |  | model SQL | See the model SQL. |  | new |
| `month_start_date_key` |  | model SQL | See the model SQL. |  | new |
| `backlog_end_count` |  | model SQL | See the model SQL. |  | new |

## fact_work_item_status_change

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `status_change_key` | varchar | derived | md5 of the grain (status_change_id); empty parts allowed. |  | new |
| `work_item_key` | varchar | derived | Hash of feed work_item_id matches `dim_work_item.work_item_key`; -1 when it has not arrived. |  | new |
| `changed_by_key` | varchar | derived | Hash of feed changed_by_employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `changed_date_key` | integer | derived | YYYYMMDD of feed changed_timestamp. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_work_item_status_change.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_work_item_status_change.is_deleted | Passed through from the latest row. |  | new |
| `status_change_id` | varchar | stg_fact_work_item_status_change.status_change_id | Passed through from the latest row. |  | new |
| `work_item_id` | varchar | stg_fact_work_item_status_change.work_item_id | Passed through from the latest row. |  | new |
| `from_status` | varchar(100) | stg_fact_work_item_status_change.from_status | Passed through from the latest row. |  | new |
| `to_status` | varchar(100) | stg_fact_work_item_status_change.to_status | Passed through from the latest row. |  | new |
| `changed_timestamp` | timestamp_ntz | stg_fact_work_item_status_change.changed_timestamp | Passed through from the latest row. |  | new |
| `changed_by_employee_id` | varchar | stg_fact_work_item_status_change.changed_by_employee_id | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_work_item_status_change.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_work_item_status_change.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_work_item_status_change.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_work_item_status_change.batch_id | Passed through from the latest row. |  | staging only |
