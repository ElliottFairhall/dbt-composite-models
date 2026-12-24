# Professional services data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## fact_project_milestone

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `milestone_key` | varchar | key | Key of the project milestone: a hash, not a number. | must be filled |
| `project_key` | varchar | link | Key of the project this row refers to; -1 when the record has not arrived. |  |
| `owner_employee_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `due_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `days_late` | expression | calculated | TODO: describe |  |
| `is_complete` | expression | calculated | TODO: describe |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `milestone_id` | varchar | business key | Business identifier of the milestone or deliverable. | must be filled |
| `project_id` | varchar | link source | Project the milestone belongs to (matches project_id in the project feed). |  |
| `milestone_name` | varchar(255) | attribute | Name of the milestone. |  |
| `owner_employee_id` | varchar | link source | Employee responsible for it (matches employee_id in the employee feed). |  |
| `due_date` | date | attribute | Date the milestone is due. |  |
| `completed_date` | date | attribute | Date it was completed; empty while open. |  |
| `status` | varchar(50) | attribute | Not Started, In Progress, Complete or Delayed; other values go through the milestone_status code set. |  |
| `percent_complete` | number(5,2) | attribute | Progress, 0 to 100. |  |
| `is_billing_milestone` | boolean | attribute | True when completing it triggers an invoice. |  |
| `billing_amount` | number(18,2) | attribute | Amount billed on completion. | zero or more |
| `currency_code` | varchar(3) | attribute | Currency of the billing amount (ISO 4217 code). |  |
| `invoice_id` | varchar | attribute | Invoice raised for the milestone (matches invoice_id in the AR invoice feed). |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_timesheet_entry

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `timesheet_entry_key` | varchar | key | Key of the timesheet entry: a hash, not a number. | must be filled |
| `employee_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `project_key` | varchar | link | Key of the project this row refers to; -1 when the record has not arrived. |  |
| `work_item_key` | varchar | link | Key of the work item this row refers to; -1 when the record has not arrived. |  |
| `approved_by_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `work_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `non_billable_hours` | expression | calculated | Calculated: (coalesce(f.hours, 0) - coalesce(f.billable_hours, 0)) |  |
| `is_approved` | expression | calculated | Calculated: (f.entry_status in ('Approved', 'Invoiced')) |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `timesheet_entry_id` | varchar | business key | Business identifier of the time entry: one person, one project, one day. | must be filled |
| `work_date` | date | attribute | Date the work was done. |  |
| `employee_id` | varchar | link source | Employee who did the work (matches employee_id in the employee feed). |  |
| `project_id` | varchar | link source | Project the time is booked to (matches project_id in the project feed). |  |
| `work_item_id` | varchar | link source | Work item the time is booked to, when the time is tracked per task (matches work_item_id in the work item feed). |  |
| `task_name` | varchar(255) | attribute | Task, phase or work package. |  |
| `activity_type` | varchar(50) | attribute | Delivery, Pre-Sales, Training, Admin or Leave. |  |
| `hours` | number(9,2) | attribute | Hours worked. | zero or more |
| `billable_hours` | number(9,2) | attribute | Hours that can be billed to the client. | zero or more |
| `is_billable` | boolean | attribute | True when the entry is billable. |  |
| `bill_rate` | number(18,2) | attribute | Hourly rate charged to the client. | zero or more |
| `cost_rate` | number(18,2) | attribute | Hourly cost of the person. | zero or more |
| `bill_amount` | number(18,2) | attribute | Value of the billable hours at the bill rate. | zero or more |
| `cost_amount` | number(18,2) | attribute | Cost of the hours at the cost rate. | zero or more |
| `currency_code` | varchar(3) | attribute | Currency of the amounts (ISO 4217 code). |  |
| `entry_status` | varchar(50) | attribute | Draft, Submitted, Approved, Rejected or Invoiced; other values go through the timesheet_status code set. |  |
| `submitted_timestamp` | timestamp_ntz | attribute | When the entry was submitted for approval. |  |
| `approved_by_id` | varchar | link source | Employee who approved the entry (matches employee_id in the employee feed). |  |
| `approved_timestamp` | timestamp_ntz | attribute | When the entry was approved. |  |
| `invoice_id` | varchar | attribute | Invoice the time was billed on (matches invoice_id in the AR invoice feed). |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_utilization_monthly

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `utilization_key` |  | derived | Key of the row: one per month and employee. | must be filled |
| `month_start_date_key` |  | derived | TODO: describe |  |
| `non_billable_hours` |  | derived | Total hours less billable hours. | zero or more |
| `utilization_pct` |  | derived | TODO: describe |  |
| `margin_amount` |  | derived | TODO: describe |  |
