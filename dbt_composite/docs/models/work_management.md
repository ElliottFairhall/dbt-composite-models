# Work management models

Last updated: 2026-12-23 · commit 28d0a157d

9 models. Back to the [index](index.md).

### dim_project

Project, engagement, matter or board: client, manager, billing type, status, dates and budget in hours, fees and cost. One row per project, shared by work items, timesheets and milestones. dbt composite model: Type 1 dimension; key project_key is a hash of the business key (project_id); feed INTEGRATED_DB.WORK_MANAGEMENT.stg_dim_project.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORK_MANAGEMENT.stg_dim_project` |
| Key | `project_key`, a hash of the business key |
| Business key | `project_id` |
| Joined from | `dim_project_risk`, `dim_sprint`, `dim_work_item`, `fact_project_milestone`, `fact_resource_booking`, `fact_timesheet_entry` |
| Joins to | `dim_customer`, `dim_employee`, `dim_legal_entity` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `project_manager_key` | `dim_employee` | project_manager_id | version in force at event time; domain `reference_data` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |

Derived columns: `budget_margin_amount`.

Quality rules (warnings, from `meta.dq`): must be filled: `project_key`, `project_id`; zero or more: `budget_hours`, `budget_amount`, `budget_cost`; `start_date` not after `end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `project_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `project_manager_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `budget_margin_amount` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `project_id` | varchar | business key |
| `project_code` | varchar(50) |  |
| `project_name` | varchar(255) |  |
| `customer_id` | varchar |  |
| `project_manager_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `parent_project_id` | varchar |  |
| `opportunity_id` | varchar |  |
| `cost_center_id` | varchar |  |
| `project_type` | varchar(50) |  |
| `practice_area` | varchar(100) |  |
| `billing_type` | varchar(50) |  |
| `status` | varchar(50) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `budget_hours` | number(18,2) |  |
| `budget_amount` | number(18,2) |  |
| `budget_cost` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `is_billable` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_project_risk

Project risk or issue dimension: one row per version of each project risk or issue, with an unknown member.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.WORK_MANAGEMENT.stg_dim_project_risk` |
| Key | `project_risk_key`, a hash of the business key |
| Business key | `project_risk_id` |
| History table | `ods_project_risk` |
| Durable key | `project_risk_durable_key`, the same for every version |
| Joins to | `dim_employee`, `dim_project` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `project_key` | `dim_project` | project_id | domain `work_management` |
| `owner_key` | `dim_employee` | owner_employee_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `project_risk_key`, `project_risk_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `project_risk_key` | derived | added by the model |
| `project_key` | derived | added by the model |
| `owner_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `project_risk_id` | varchar | business key |
| `project_id` | varchar |  |
| `owner_employee_id` | varchar |  |
| `risk_title` | varchar(255) |  |
| `log_type` | varchar(50) |  |
| `severity` | varchar(50) |  |
| `log_status` | varchar(50) |  |
| `raised_date` | date |  |
| `target_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_sprint

Sprint, iteration or cycle: project, team, status, dates, points and items committed and completed, and the share of committed points finished. One row per sprint. dbt composite model: Type 1 dimension; key sprint_key is a hash of the business key (sprint_id); feed INTEGRATED_DB.WORK_MANAGEMENT.stg_dim_sprint.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORK_MANAGEMENT.stg_dim_sprint` |
| Key | `sprint_key`, a hash of the business key |
| Business key | `sprint_id` |
| Joined from | `dim_work_item` |
| Joins to | `dim_project` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `project_key` | `dim_project` | project_id | domain `work_management` |

Derived columns: `completion_pct`.

Quality rules (warnings, from `meta.dq`): must be filled: `sprint_key`, `sprint_id`; zero or more: `committed_points`, `completed_points`, `committed_items`, `completed_items`; `start_date` not after `end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `sprint_key` | derived | added by the model |
| `project_key` | derived | added by the model |
| `completion_pct` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `sprint_id` | varchar | business key |
| `sprint_name` | varchar(255) |  |
| `project_id` | varchar |  |
| `team_name` | varchar(255) |  |
| `status` | varchar(50) |  |
| `goal` | varchar(1000) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `committed_points` | number(9,2) |  |
| `completed_points` | number(9,2) |  |
| `committed_items` | number(9,0) |  |
| `completed_items` | number(9,0) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_work_item

Work item: a task, subtask, epic, story or bug from a work management tool, with status, priority, project, sprint, assignee, dates, estimate against hours logged, and flags for open, complete and late. One row per item, latest values; status moves are in fact_work_item_status_change. dbt composite model: Type 1 dimension; key work_item_key is a hash of the business key (work_item_id); feed INTEGRATED_DB.WORK_MANAGEMENT.stg_dim_work_item.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORK_MANAGEMENT.stg_dim_work_item` |
| Key | `work_item_key`, a hash of the business key |
| Business key | `work_item_id` |
| Joined from | `fact_timesheet_entry`, `fact_work_item_status_change` |
| Joins to | `dim_employee`, `dim_project`, `dim_sprint` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `project_key` | `dim_project` | project_id | domain `work_management` |
| `sprint_key` | `dim_sprint` | sprint_id | domain `work_management` |
| `assignee_key` | `dim_employee` | assignee_employee_id | version in force at event time; domain `reference_data` |
| `reporter_key` | `dim_employee` | reporter_employee_id | version in force at event time; domain `reference_data` |

Derived columns: `is_open`, `is_complete`, `is_late`, `cycle_time_days`, `hours_variance`.

Quality rules (warnings, from `meta.dq`): must be filled: `work_item_key`, `work_item_id`; zero or more: `estimate_hours`, `actual_hours`, `story_points`; `start_date` not after `due_date`; `created_timestamp` not after `completed_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `work_item_key` | derived | added by the model |
| `project_key` | derived | added by the model |
| `sprint_key` | derived | added by the model |
| `assignee_key` | derived | added by the model |
| `reporter_key` | derived | added by the model |
| `is_open` | derived | added by the model |
| `is_complete` | derived | added by the model |
| `is_late` | derived | added by the model |
| `cycle_time_days` | derived | added by the model |
| `hours_variance` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `work_item_id` | varchar | business key |
| `work_item_code` | varchar(100) |  |
| `title` | varchar(1000) |  |
| `item_type` | varchar(50) |  |
| `status` | varchar(50) |  |
| `status_label` | varchar(100) |  |
| `priority` | varchar(50) |  |
| `project_id` | varchar |  |
| `sprint_id` | varchar |  |
| `parent_work_item_id` | varchar |  |
| `section_name` | varchar(255) |  |
| `team_name` | varchar(255) |  |
| `assignee_employee_id` | varchar |  |
| `reporter_employee_id` | varchar |  |
| `created_timestamp` | timestamp_ntz |  |
| `start_date` | date |  |
| `due_date` | date |  |
| `completed_timestamp` | timestamp_ntz |  |
| `estimate_hours` | number(18,2) |  |
| `actual_hours` | number(18,2) |  |
| `story_points` | number(9,2) |  |
| `percent_complete` | number(5,2) |  |
| `is_blocked` | boolean |  |
| `blocked_reason` | varchar(500) |  |
| `labels` | varchar(1000) |  |
| `is_archived` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_resource_booking

One row per person booked to a project for a period.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORK_MANAGEMENT.stg_fact_resource_booking` |
| Key | `resource_booking_key`, a hash of the grain |
| Grain | `booking_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_resource_bookings_monthly` |
| Joins to | `dim_employee`, `dim_project` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `project_key` | `dim_project` | project_id | domain `work_management` |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |

Derived columns: `period_start_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `resource_booking_key`, `booking_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `resource_booking_key` | derived | added by the model |
| `project_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `period_start_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `booking_id` | varchar | business key |
| `project_id` | varchar |  |
| `employee_id` | varchar |  |
| `period_start_date` | date |  |
| `booked_hours` | number(9,2) |  |
| `booking_status` | varchar(50) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_work_item_monthly

Work items by month and project: opened, completed, the open backlog at month end, items completed late, story points completed and average days from creation to completion. Backlog counts items created less items completed, so cancelled items stay in it until they are completed or archived. dbt composite model: table built by its own SQL; key work_item_monthly_key is a hash of the grain (month_start_date, project_key); reads dim_work_item.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `work_item_monthly_key`, `month_start_date`, `project_key`; zero or more: `opened_count`, `completed_count`, `late_completed_count`, `completed_story_points`.

### fact_work_item_status_change

Work item status change fact at move grain: when an item went from one status to another and who moved it. Use it for time in status, cycle time and where work gets stuck. dbt composite model: Fact; key status_change_key is a hash of the grain (status_change_id); feed INTEGRATED_DB.WORK_MANAGEMENT.stg_fact_work_item_status_change.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORK_MANAGEMENT.stg_fact_work_item_status_change` |
| Key | `status_change_key`, a hash of the grain |
| Grain | `status_change_id` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_employee`, `dim_work_item` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `work_item_key` | `dim_work_item` | work_item_id | domain `work_management` |
| `changed_by_key` | `dim_employee` | changed_by_employee_id | version in force at event time; domain `reference_data` |

Derived columns: `changed_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `status_change_key`, `status_change_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `status_change_key` | derived | added by the model |
| `work_item_key` | derived | added by the model |
| `changed_by_key` | derived | added by the model |
| `changed_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `status_change_id` | varchar | business key |
| `work_item_id` | varchar |  |
| `from_status` | varchar(100) |  |
| `to_status` | varchar(100) |  |
| `changed_timestamp` | timestamp_ntz |  |
| `changed_by_employee_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### ods_project_risk

History of the project risk or issue: every version of each record, kept by the SCD2 materialisation.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_project_risk` |

### stg_project_risk

Cleaned feed of the project risk or issue, with the key and change hash the history table needs.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.WORK_MANAGEMENT.stg_dim_project_risk` |
| Business key | `project_risk_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `project_risk_id` | varchar | business key |
| `project_id` | varchar |  |
| `owner_employee_id` | varchar |  |
| `risk_title` | varchar(255) |  |
| `log_type` | varchar(50) |  |
| `severity` | varchar(50) |  |
| `log_status` | varchar(50) |  |
| `raised_date` | date |  |
| `target_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>
