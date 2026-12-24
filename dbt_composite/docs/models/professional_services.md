# Professional services models

Last updated: 2026-12-23 · commit 879f6d199

3 models. Back to the [index](index.md).

### fact_project_milestone

Project milestone fact at milestone grain: due and completed dates, days late, progress and the amount billed on completion. Built when the sectors var is unset or lists professional_services. dbt composite model: Fact; key milestone_key is a hash of the grain (milestone_id); feed INTEGRATED_DB.WORKFORCE.stg_fact_project_milestone.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_fact_project_milestone` |
| Key | `milestone_key`, a hash of the grain |
| Grain | `milestone_id` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_employee`, `dim_project` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `project_key` | `dim_project` | project_id | domain `work_management` |
| `owner_employee_key` | `dim_employee` | owner_employee_id | version in force at event time; domain `reference_data` |

Derived columns: `due_date_key`, `days_late`, `is_complete`.

Quality rules (warnings, from `meta.dq`): must be filled: `milestone_key`, `milestone_id`; zero or more: `billing_amount`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `milestone_key` | derived | added by the model |
| `project_key` | derived | added by the model |
| `owner_employee_key` | derived | added by the model |
| `due_date_key` | derived | added by the model |
| `days_late` | derived | added by the model |
| `is_complete` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `milestone_id` | varchar | business key |
| `project_id` | varchar |  |
| `milestone_name` | varchar(255) |  |
| `owner_employee_id` | varchar |  |
| `due_date` | date |  |
| `completed_date` | date |  |
| `status` | varchar(50) |  |
| `percent_complete` | number(5,2) |  |
| `is_billing_milestone` | boolean |  |
| `billing_amount` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `invoice_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_timesheet_entry

Timesheet fact at entry grain (one person, one project, one day): hours, billable hours, rates, bill and cost amounts, approval and the invoice the time was billed on. Built when the sectors var is unset or lists professional_services. dbt composite model: Fact; key timesheet_entry_key is a hash of the grain (timesheet_entry_id); feed INTEGRATED_DB.WORKFORCE.stg_fact_timesheet_entry.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_fact_timesheet_entry` |
| Key | `timesheet_entry_key`, a hash of the grain |
| Grain | `timesheet_entry_id` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_employee`, `dim_project`, `dim_work_item` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `project_key` | `dim_project` | project_id | domain `work_management` |
| `work_item_key` | `dim_work_item` | work_item_id | domain `work_management` |
| `approved_by_key` | `dim_employee` | approved_by_id | version in force at event time; domain `reference_data` |

Derived columns: `work_date_key`, `non_billable_hours`, `is_approved`.

Quality rules (warnings, from `meta.dq`): must be filled: `timesheet_entry_key`, `timesheet_entry_id`; zero or more: `hours`, `billable_hours`, `bill_rate`, `cost_rate`, `bill_amount`, `cost_amount`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `timesheet_entry_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `project_key` | derived | added by the model |
| `work_item_key` | derived | added by the model |
| `approved_by_key` | derived | added by the model |
| `work_date_key` | derived | added by the model |
| `non_billable_hours` | derived | added by the model |
| `is_approved` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `timesheet_entry_id` | varchar | business key |
| `work_date` | date |  |
| `employee_id` | varchar |  |
| `project_id` | varchar |  |
| `work_item_id` | varchar |  |
| `task_name` | varchar(255) |  |
| `activity_type` | varchar(50) |  |
| `hours` | number(9,2) |  |
| `billable_hours` | number(9,2) |  |
| `is_billable` | boolean |  |
| `bill_rate` | number(18,2) |  |
| `cost_rate` | number(18,2) |  |
| `bill_amount` | number(18,2) |  |
| `cost_amount` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `entry_status` | varchar(50) |  |
| `submitted_timestamp` | timestamp_ntz |  |
| `approved_by_id` | varchar |  |
| `approved_timestamp` | timestamp_ntz |  |
| `invoice_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_utilization_monthly

Utilisation by month and employee: hours, billable hours, non-billable hours, the share of logged hours that were billable, and bill and cost amounts, from approved and invoiced time. Utilisation here is billable over logged hours; divide by contracted hours in your own report if you need capacity-based utilisation. Built when the sectors var is unset or lists professional_services. dbt composite model: table built by its own SQL; key utilization_key is a hash of the grain (month_start_date, employee_key); reads fact_timesheet_entry.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `utilization_key`, `month_start_date`, `employee_key`; zero or more: `total_hours`, `billable_hours`, `non_billable_hours`, `bill_amount`, `cost_amount`.
