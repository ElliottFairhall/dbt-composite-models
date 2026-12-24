# Work management data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_project

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `project_key` | varchar | key | Key of the project: a hash, not a number. | must be filled |
| `customer_key` | varchar | link | Key of the customer this row refers to; -1 when the record has not arrived. |  |
| `project_manager_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `budget_margin_amount` | expression | calculated | Calculated: (c.budget_amount - c.budget_cost) |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `project_id` | varchar | business key | Business identifier of the project, engagement or matter. | must be filled |
| `project_code` | varchar(50) | attribute | Short code of the project. |  |
| `project_name` | varchar(255) | attribute | Display name of the project. |  |
| `customer_id` | varchar | link source | Client the project is for (matches customer_id in the customer feed); empty for internal projects. |  |
| `project_manager_id` | varchar | link source | Employee who manages the project (matches employee_id in the employee feed). |  |
| `legal_entity_id` | varchar | link source | Entity that contracts and bills the project (matches legal_entity_id in the legal entity feed). |  |
| `parent_project_id` | varchar | attribute | Programme or umbrella project above this one; empty at the top. |  |
| `opportunity_id` | varchar | attribute | Sales opportunity the project came from. |  |
| `cost_center_id` | varchar | attribute | Cost centre the project's internal cost goes to. |  |
| `project_type` | varchar(50) | attribute | Client, Internal, Pre-Sales or Support. |  |
| `practice_area` | varchar(100) | attribute | Service line or practice delivering the project. |  |
| `billing_type` | varchar(50) | attribute | Time and Materials, Fixed Fee, Retainer, Milestone or Non-Billable; other values go through the project_billing_type code set. |  |
| `status` | varchar(50) | attribute | Proposed, Active, On Hold, Completed or Cancelled; other values go through the project_status code set. |  |
| `start_date` | date | attribute | Date the project starts. | not after end_date |
| `end_date` | date | attribute | Date the project is planned or was finished. | not before start_date |
| `budget_hours` | number(18,2) | attribute | Hours budgeted for the project. | zero or more |
| `budget_amount` | number(18,2) | attribute | Fees budgeted or contracted for the project. | zero or more |
| `budget_cost` | number(18,2) | attribute | Internal cost budgeted for the project. | zero or more |
| `currency_code` | varchar(3) | attribute | Currency of the amounts (ISO 4217 code). |  |
| `is_billable` | boolean | attribute | True when the project bills the client. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_project_risk

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `project_risk_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `project_risk_durable_key` | varchar | durable key | The same for every version of one project risk or issue. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True on the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `project_key` | varchar | link | FK to DIM_PROJECT; -1 when unknown. |  |
| `owner_key` | varchar | link | FK to DIM_EMPLOYEE; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `project_risk_id` | varchar | business key | Business identifier; part of the key of the project risk. | must be filled |
| `project_id` | varchar | link source | Business identifier of the project; used to find `project_key`. |  |
| `owner_employee_id` | varchar | link source | Business identifier of the employee; used to find `owner_key`. |  |
| `risk_title` | varchar(255) | attribute | TODO: describe |  |
| `log_type` | varchar(50) | attribute | TODO: describe |  |
| `severity` | varchar(50) | attribute | TODO: describe |  |
| `log_status` | varchar(50) | attribute | TODO: describe |  |
| `raised_date` | date | attribute | TODO: describe |  |
| `target_date` | date | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_sprint

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `sprint_key` | varchar | key | Key of the sprint: a hash, not a number. | must be filled |
| `project_key` | varchar | link | Key of the project this row refers to; -1 when the record has not arrived. |  |
| `completion_pct` | expression | calculated | TODO: describe |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `sprint_id` | varchar | business key | Business identifier of the sprint, iteration or cycle. | must be filled |
| `sprint_name` | varchar(255) | attribute | Display name of the sprint. |  |
| `project_id` | varchar | link source | Project or board the sprint belongs to (matches project_id in the project feed). |  |
| `team_name` | varchar(255) | attribute | Team running the sprint. |  |
| `status` | varchar(50) | attribute | Planned, Active, Completed or Cancelled; other values go through the sprint_status code set. |  |
| `goal` | varchar(1000) | attribute | What the sprint is meant to achieve. |  |
| `start_date` | date | attribute | First day of the sprint. | not after end_date |
| `end_date` | date | attribute | Last day of the sprint. | not before start_date |
| `committed_points` | number(9,2) | attribute | Story points the team committed to at the start. | zero or more |
| `completed_points` | number(9,2) | attribute | Story points finished by the end. | zero or more |
| `committed_items` | number(9,0) | attribute | Items the team committed to at the start. | zero or more |
| `completed_items` | number(9,0) | attribute | Items finished by the end. | zero or more |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_work_item

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `work_item_key` | varchar | key | Key of the work item: a hash, not a number. | must be filled |
| `project_key` | varchar | link | Key of the project this row refers to; -1 when the record has not arrived. |  |
| `sprint_key` | varchar | link | Key of the sprint this row refers to; -1 when the record has not arrived. |  |
| `assignee_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `reporter_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `is_open` | expression | calculated | TODO: describe |  |
| `is_complete` | expression | calculated | TODO: describe |  |
| `is_late` | expression | calculated | TODO: describe |  |
| `cycle_time_days` | expression | calculated | TODO: describe |  |
| `hours_variance` | expression | calculated | TODO: describe |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `work_item_id` | varchar | business key | Business identifier of the task, subtask, epic or story in the work management tool. | must be filled |
| `work_item_code` | varchar(100) | attribute | Reference people use for it, for example a task number or ticket key. |  |
| `title` | varchar(1000) | attribute | Short name of the work item. |  |
| `item_type` | varchar(50) | attribute | Task, Subtask, Epic, Story, Bug or Milestone; other values go through the work_item_type code set. |  |
| `status` | varchar(50) | attribute | Not Started, In Progress, In Review, Blocked, Done or Cancelled; other values go through the work_item_status code set. |  |
| `status_label` | varchar(100) | attribute | The status name exactly as the tool shows it, kept for reference. |  |
| `priority` | varchar(50) | attribute | Low, Medium, High or Urgent; other values go through the work_priority code set. |  |
| `project_id` | varchar | link source | Project, board or workspace the item belongs to (matches project_id in the project feed). |  |
| `sprint_id` | varchar | link source | Sprint or iteration the item is planned in (matches sprint_id in the sprint feed). |  |
| `parent_work_item_id` | varchar | attribute | Item above this one: the parent task or the epic; empty at the top. |  |
| `section_name` | varchar(255) | attribute | Board column, section or list the item sits in. |  |
| `team_name` | varchar(255) | attribute | Team that owns the item. |  |
| `assignee_employee_id` | varchar | link source | Employee the item is assigned to (matches employee_id in the employee feed). |  |
| `reporter_employee_id` | varchar | link source | Employee who raised it (matches employee_id in the employee feed). |  |
| `created_timestamp` | timestamp_ntz | attribute | When the item was created. | not after completed_timestamp |
| `start_date` | date | attribute | Date work is planned to start. | not after due_date |
| `due_date` | date | attribute | Date the item is due. | not before start_date |
| `completed_timestamp` | timestamp_ntz | attribute | When the item was completed; empty while open. | not before created_timestamp |
| `estimate_hours` | number(18,2) | attribute | Hours estimated for the item. | zero or more |
| `actual_hours` | number(18,2) | attribute | Hours logged against the item. | zero or more |
| `story_points` | number(9,2) | attribute | Size of the item in story points, if the team estimates that way. | zero or more |
| `percent_complete` | number(5,2) | attribute | Progress, 0 to 100. |  |
| `is_blocked` | boolean | attribute | True while something is stopping the item. |  |
| `blocked_reason` | varchar(500) | attribute | What is stopping the item. |  |
| `labels` | varchar(1000) | attribute | Tags on the item, separated by commas. |  |
| `is_archived` | boolean | attribute | True when the item has been archived or deleted in the tool. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_resource_booking

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `resource_booking_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `project_key` | varchar | link | FK to DIM_PROJECT; -1 when unknown. |  |
| `employee_key` | varchar | link | FK to DIM_EMPLOYEE; -1 when unknown. |  |
| `period_start_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `booking_id` | varchar | business key | Business identifier; part of the key of the resource booking. | must be filled |
| `project_id` | varchar | link source | Business identifier of the project; used to find `project_key`. |  |
| `employee_id` | varchar | link source | Business identifier of the employee; used to find `employee_key`. |  |
| `period_start_date` | date | attribute | TODO: describe |  |
| `booked_hours` | number(9,2) | attribute | TODO: describe |  |
| `booking_status` | varchar(50) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_work_item_monthly

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `work_item_monthly_key` |  | derived | Key of the row: one per month and project. | must be filled |
| `month_start_date_key` |  | derived | TODO: describe |  |
| `backlog_end_count` |  | derived | TODO: describe |  |

## fact_work_item_status_change

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `status_change_key` | varchar | key | Key of the work item status change: a hash, not a number. | must be filled |
| `work_item_key` | varchar | link | Key of the work item this row refers to; -1 when the record has not arrived. |  |
| `changed_by_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `changed_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `status_change_id` | varchar | business key | Business identifier of the status change. | must be filled |
| `work_item_id` | varchar | link source | Item that moved (matches work_item_id in the work item feed). |  |
| `from_status` | varchar(100) | attribute | Status before the move; empty when the item was created. |  |
| `to_status` | varchar(100) | attribute | Status after the move; mapped through the work_item_status code set. |  |
| `changed_timestamp` | timestamp_ntz | attribute | When the move happened. |  |
| `changed_by_employee_id` | varchar | link source | Employee who made the move (matches employee_id in the employee feed). |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
