# Workforce models

Last updated: 2026-12-23 · commit 28d0a157d

22 models. Back to the [index](index.md).

### dim_course

Learning and Development course dimension from LMS. Tracks training catalog, categories, and skills. dbt composite model: Type 2 dimension; key course_key is a hash of the business key (course_id); feed INTEGRATED_DB.WORKFORCE.stg_dim_course.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_dim_course` |
| Key | `course_key`, a hash of the business key |
| Business key | `course_id` |
| History table | `ods_course` |
| Durable key | `course_durable_key`, the same for every version |
| Reports reading it | `dt_training_completion` |
| Joined from | `fact_training_progress` |

Quality rules (warnings, from `meta.dq`): must be filled: `course_key`, `course_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `course_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `course_id` | varchar | business key |
| `course_name` | varchar(255) |  |
| `course_description` | string |  |
| `course_category` | varchar(100) |  |
| `course_type` | varchar(50) |  |
| `provider` | varchar(100) |  |
| `duration_minutes` | number(5,0) |  |
| `difficulty_level` | varchar(20) |  |
| `language` | varchar(50) |  |
| `is_mandatory` | boolean |  |
| `is_active` | boolean |  |
| `primary_skill` | varchar(100) |  |
| `skill_tags` | variant |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_goal

Performance goal dimension from 15Five. Tracks OKRs, KPIs, and personal development goals. dbt composite model: Type 2 dimension; key goal_key is a hash of the business key (goal_id); feed INTEGRATED_DB.WORKFORCE.stg_dim_goal.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_dim_goal` |
| Key | `goal_key`, a hash of the business key |
| Business key | `goal_id` |
| History table | `ods_goal` |
| Durable key | `goal_durable_key`, the same for every version |

Quality rules (warnings, from `meta.dq`): must be filled: `goal_key`, `goal_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `goal_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `goal_id` | varchar | business key |
| `goal_name` | varchar(500) |  |
| `goal_type` | varchar(50) |  |
| `goal_category` | varchar(50) |  |
| `visibility` | varchar(20) |  |
| `start_date` | date |  |
| `due_date` | date |  |
| `period_name` | varchar(50) |  |
| `parent_goal_id` | varchar |  |
| `alignment_level` | varchar(20) |  |
| `is_active` | boolean |  |
| `is_archived` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_shift

Workforce shift dimension from 7Shifts. Defines shift characteristics, roles, and stations for scheduling analysis. dbt composite model: Type 2 dimension; key shift_key is a hash of the business key (shift_id); feed INTEGRATED_DB.WORKFORCE.stg_dim_shift.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_dim_shift` |
| Key | `shift_key`, a hash of the business key |
| Business key | `shift_id` |
| History table | `ods_shift` |
| Durable key | `shift_durable_key`, the same for every version |
| Joined from | `fact_time_punch` |

Quality rules (warnings, from `meta.dq`): must be filled: `shift_key`, `shift_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `shift_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `shift_id` | varchar | business key |
| `shift_type` | varchar(50) |  |
| `start_time` | time |  |
| `end_time` | time |  |
| `duration_hours` | number(5,2) |  |
| `break_duration_minutes` | number(3,0) |  |
| `role_name` | varchar(100) |  |
| `station_name` | varchar(100) |  |
| `department_name` | varchar(100) |  |
| `is_open_shift` | boolean |  |
| `is_sick_cover` | boolean |  |
| `published_date` | timestamp_ntz |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_survey

Survey dimension for employee sentiment analysis. Tracks pulse surveys, engagement questions, and eNPS configurations. dbt composite model: Type 1 dimension; key survey_key is a hash of the business key (survey_id); feed INTEGRATED_DB.WORKFORCE.stg_dim_survey.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_dim_survey` |
| Key | `survey_key`, a hash of the business key |
| Business key | `survey_id` |
| Joined from | `fact_employee_sentiment` |

Quality rules (warnings, from `meta.dq`): must be filled: `survey_key`, `survey_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `survey_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `survey_id` | varchar | business key |
| `survey_name` | varchar(255) |  |
| `question_text` | varchar(1000) |  |
| `question_category` | varchar(100) |  |
| `response_type` | varchar(50) |  |
| `scale_min` | number(3,0) |  |
| `scale_max` | number(3,0) |  |
| `is_anonymous` | boolean |  |
| `frequency` | varchar(50) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_benefit_enrolment

One row per employee and benefit they joined.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_fact_benefit_enrolment` |
| Key | `benefit_enrolment_key`, a hash of the grain |
| Grain | `enrolment_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_benefit_cost` |
| Joins to | `dim_currency`, `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `enrolled_date_key`, `ended_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `benefit_enrolment_key`, `enrolment_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `benefit_enrolment_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `enrolled_date_key` | derived | added by the model |
| `ended_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `enrolment_id` | varchar | business key |
| `employee_id` | varchar |  |
| `currency_id` | varchar |  |
| `benefit_type` | varchar(100) |  |
| `enrolled_date` | date |  |
| `ended_date` | date |  |
| `employee_contribution` | number(18,2) |  |
| `employer_contribution` | number(18,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_employee_change

One row per joiner, leaver, promotion or transfer, with what changed.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_fact_employee_change` |
| Key | `employee_change_key`, a hash of the grain |
| Grain | `employee_change_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_employee_movement_monthly` |
| Joins to | `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `previous_manager_key` | `dim_employee` | previous_manager_id | version in force at event time; domain `reference_data` |
| `new_manager_key` | `dim_employee` | new_manager_id | version in force at event time; domain `reference_data` |

Derived columns: `effective_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `employee_change_key`, `employee_change_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `employee_change_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `previous_manager_key` | derived | added by the model |
| `new_manager_key` | derived | added by the model |
| `effective_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `employee_change_id` | varchar | business key |
| `employee_id` | varchar |  |
| `change_type` | varchar(50) |  |
| `effective_date` | date |  |
| `previous_job_title` | varchar(255) |  |
| `new_job_title` | varchar(255) |  |
| `previous_department` | varchar(255) |  |
| `new_department` | varchar(255) |  |
| `previous_manager_id` | varchar |  |
| `new_manager_id` | varchar |  |
| `previous_salary` | number(18,2) |  |
| `new_salary` | number(18,2) |  |
| `is_voluntary` | boolean |  |
| `leaver_reason_category` | varchar(100) |  |
| `change_notes` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_employee_sentiment

Employee sentiment fact table. Tracks survey responses and NLP sentiment analysis from 15Five Pulse surveys. dbt composite model: Fact; key sentiment_key is a hash of the grain (employee_id, survey_id, date_key); feed INTEGRATED_DB.WORKFORCE.stg_fact_employee_sentiment.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_fact_employee_sentiment` |
| Key | `sentiment_key`, a hash of the grain |
| Grain | `employee_id`, `survey_id`, `date_key` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_employee_engagement_quarterly` |
| Joins to | `dim_employee`, `dim_survey` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `survey_key` | `dim_survey` | survey_id | domain `workforce` |

Quality rules (warnings, from `meta.dq`): must be filled: `sentiment_key`, `employee_id`, `survey_id`, `date_key`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `sentiment_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `survey_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `employee_id` | varchar | business key |
| `survey_id` | varchar | business key |
| `date_key` | number(38,0) | business key |
| `response_value_numeric` | number(10,2) |  |
| `response_text` | string |  |
| `sentiment_score` | number(5,4) |  |
| `sentiment_label` | varchar(20) |  |
| `topics_detected` | variant |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_headcount_monthly

Headcount by month and department from the first hire to the current month: opening and closing headcount, starters, leavers, transfers, the month's attrition rate (leavers over average headcount) and average tenure in months. dbt composite model: table built by its own SQL; key headcount_key is a hash of the grain (month_start_date, department); reads dim_employee, dim_date. Each month counts people in the department they were in then.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `headcount_key`, `month_start_date`, `department`; zero or more: `opening_headcount`, `starters`, `leavers`, `transfers_in`, `transfers_out`, `closing_headcount`.

### fact_headcount_plan

One row per plan, month and unit: the people and cost budgeted.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_fact_headcount_plan` |
| Key | `headcount_plan_key`, a hash of the grain |
| Grain | `headcount_plan_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_headcount_plan_monthly` |
| Joins to | `dim_currency`, `dim_org_unit` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `org_unit_key` | `dim_org_unit` | org_unit_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `period_start_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `headcount_plan_key`, `headcount_plan_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `headcount_plan_key` | derived | added by the model |
| `org_unit_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `period_start_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `headcount_plan_id` | varchar | business key |
| `org_unit_id` | varchar |  |
| `currency_id` | varchar |  |
| `plan_version` | varchar(50) |  |
| `period_start_date` | date |  |
| `planned_headcount` | number(9,2) |  |
| `planned_salary_cost` | number(18,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_leave_request

One row per request for leave or recorded absence.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_fact_leave_request` |
| Key | `leave_request_key`, a hash of the grain |
| Grain | `leave_request_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_absence_monthly` |
| Joins to | `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `approved_by_employee_key` | `dim_employee` | approved_by_employee_id | version in force at event time; domain `reference_data` |

Derived columns: `start_date_key`, `end_date_key`, `requested_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `leave_request_key`, `leave_request_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `leave_request_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `approved_by_employee_key` | derived | added by the model |
| `start_date_key` | derived | added by the model |
| `end_date_key` | derived | added by the model |
| `requested_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `leave_request_id` | varchar | business key |
| `employee_id` | varchar |  |
| `leave_category` | varchar(50) |  |
| `absence_reason` | varchar |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `days_requested` | number(9,2) |  |
| `hours_requested` | number(9,2) |  |
| `is_paid` | boolean |  |
| `request_status` | varchar(50) |  |
| `requested_date` | date |  |
| `approved_by_employee_id` | varchar |  |
| `approved_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_payroll_summary

Payroll summary fact table. Tracks gross-to-net pay, taxes, and deductions per employee per pay period. dbt composite model: Fact; key payroll_summary_key is a hash of the grain (employee_id, pay_period_start_date); feed INTEGRATED_DB.WORKFORCE.stg_fact_payroll_summary.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_fact_payroll_summary` |
| Key | `payroll_summary_key`, a hash of the grain |
| Grain | `employee_id`, `pay_period_start_date` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_payroll_summary_monthly`, `dt_workforce_metrics_monthly` |
| Joins to | `dim_currency`, `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `payroll_summary_key`, `employee_id`, `pay_period_start_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `payroll_summary_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `employee_id` | varchar | business key |
| `pay_period_start_date` | date | business key |
| `pay_date_key` | number(38,0) |  |
| `currency_id` | varchar |  |
| `pay_period_end_date` | date |  |
| `check_number` | varchar(50) |  |
| `gross_pay` | number(18,2) |  |
| `regular_pay` | number(18,2) |  |
| `overtime_pay` | number(18,2) |  |
| `bonus_pay` | number(18,2) |  |
| `pto_pay` | number(18,2) |  |
| `total_taxes` | number(18,2) |  |
| `federal_tax` | number(18,2) |  |
| `state_tax` | number(18,2) |  |
| `social_security_tax` | number(18,2) |  |
| `medicare_tax` | number(18,2) |  |
| `benefits_deduction` | number(18,2) |  |
| `retirement_deduction` | number(18,2) |  |
| `net_pay` | number(18,2) |  |
| `reimbursements` | number(18,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_performance_review

Performance review fact table. Tracks ratings, goal completion, and review status from 15Five. dbt composite model: Fact; key performance_review_key is a hash of the grain (employee_id, reviewer_employee_id, review_date_key, review_type); feed INTEGRATED_DB.WORKFORCE.stg_fact_performance_review.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_fact_performance_review` |
| Key | `performance_review_key`, a hash of the grain |
| Grain | `employee_id`, `reviewer_employee_id`, `review_date_key`, `review_type` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_employee_performance` |
| Joins to | `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `reviewer_employee_key` | `dim_employee` | reviewer_employee_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `performance_review_key`, `employee_id`, `reviewer_employee_id`, `review_date_key`, `review_type`; zero or more: `goals_assigned_count`, `goals_completed_count`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `performance_review_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `reviewer_employee_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `employee_id` | varchar | business key |
| `review_date_key` | number(38,0) | business key |
| `reviewer_employee_id` | varchar | business key |
| `review_cycle_name` | varchar(100) |  |
| `review_type` | varchar(50) | business key |
| `status` | varchar(50) |  |
| `overall_rating` | number(3,2) |  |
| `potential_rating` | number(3,2) |  |
| `values_rating` | number(3,2) |  |
| `competency_rating` | number(3,2) |  |
| `goals_assigned_count` | number(5,0) |  |
| `goals_completed_count` | number(5,0) |  |
| `goal_completion_pct` | number(5,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_safety_incident

One row per health and safety incident or near miss.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_fact_safety_incident` |
| Key | `safety_incident_key`, a hash of the grain |
| Grain | `safety_incident_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_safety_incidents_monthly` |
| Joins to | `dim_employee`, `dim_location` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |

Derived columns: `incident_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `safety_incident_key`, `safety_incident_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `safety_incident_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `incident_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `safety_incident_id` | varchar | business key |
| `location_id` | varchar |  |
| `employee_id` | varchar |  |
| `incident_date` | date |  |
| `incident_category` | varchar(100) |  |
| `severity` | varchar(50) |  |
| `is_reportable` | boolean |  |
| `days_lost` | number(9,1) |  |
| `incident_description` | varchar(2000) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_shift_labor

Labour fact capturing scheduled vs worked hours, overtime, and wage costs per shift. dbt composite model: Fact; key shift_labor_key is a hash of the grain (shift_id, employee_id); feed INTEGRATED_DB.WORKFORCE.stg_fact_shift_labor.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_fact_shift_labor` |
| Key | `shift_labor_key`, a hash of the grain |
| Grain | `shift_id`, `employee_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_labor_cost_daily` |
| Joins to | `dim_employee`, `dim_location` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `shift_labor_key`, `shift_id`, `employee_id`; zero or more: `overtime_hours`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `shift_labor_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `shift_id` | varchar | business key |
| `employee_id` | varchar | business key |
| `location_id` | varchar |  |
| `date_key` | number(8,0) |  |
| `time_key_start` | number(6,0) |  |
| `time_key_end` | number(6,0) |  |
| `role_assigned` | varchar(100) |  |
| `hours_scheduled` | number(6,2) |  |
| `hours_worked` | number(6,2) |  |
| `overtime_hours` | number(6,2) |  |
| `wage_cost` | number(12,2) |  |
| `tip_share_amount` | number(10,2) |  |
| `labor_category` | varchar(50) |  |
| `shift_status` | varchar(20) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_time_punch

Time and attendance fact table. Tracks clock-in/out events, hours worked, overtime, and schedule adherence. dbt composite model: Fact; key time_punch_key is a hash of the grain (employee_id, clock_in_timestamp); feed INTEGRATED_DB.WORKFORCE.stg_fact_time_punch.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_fact_time_punch` |
| Key | `time_punch_key`, a hash of the grain |
| Grain | `employee_id`, `clock_in_timestamp` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_employee`, `dim_location`, `dim_shift` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `shift_key` | `dim_shift` | shift_id | version in force at event time; domain `workforce` |

Derived columns: `date_key`, `time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `time_punch_key`, `employee_id`, `clock_in_timestamp`; zero or more: `regular_hours`, `overtime_hours`, `break_hours`, `late_minutes`, `left_early_minutes`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `time_punch_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `shift_key` | derived | added by the model |
| `date_key` | derived | added by the model |
| `time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `employee_id` | varchar | business key |
| `clock_in_timestamp` | timestamp_ntz | business key |
| `location_id` | varchar |  |
| `shift_id` | varchar |  |
| `date_key` | number(38,0) |  |
| `time_key` | number(38,0) |  |
| `clock_out_timestamp` | timestamp_ntz |  |
| `hours_worked` | number(10,2) |  |
| `regular_hours` | number(10,2) |  |
| `overtime_hours` | number(10,2) |  |
| `break_hours` | number(10,2) |  |
| `late_minutes` | number(10,0) |  |
| `left_early_minutes` | number(10,0) |  |
| `missed_break` | boolean |  |
| `hourly_rate` | number(10,2) |  |
| `estimated_cost` | number(10,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_training_progress

Training progress fact table. Tracks course enrolments, progress, completion, and scores. dbt composite model: Fact; key training_progress_key is a hash of the grain (employee_id, course_id); feed INTEGRATED_DB.WORKFORCE.stg_fact_training_progress.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_fact_training_progress` |
| Key | `training_progress_key`, a hash of the grain |
| Grain | `employee_id`, `course_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_training_completion` |
| Joins to | `dim_course`, `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `course_key` | `dim_course` | course_id | version in force at event time; domain `workforce` |

Quality rules (warnings, from `meta.dq`): must be filled: `training_progress_key`, `employee_id`, `course_id`; zero or more: `time_spent_minutes`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `training_progress_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `course_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `employee_id` | varchar | business key |
| `course_id` | varchar | business key |
| `enrolled_date_key` | number(38,0) |  |
| `completed_date_key` | number(38,0) |  |
| `status` | varchar(50) |  |
| `progress_pct` | number(5,2) |  |
| `time_spent_minutes` | number(10,0) |  |
| `score` | number(5,2) |  |
| `passed` | boolean |  |
| `certificate_earned` | boolean |  |
| `certificate_url` | varchar(500) |  |
| `expires_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### ods_course

History of the course: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_course.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_course` |

### ods_goal

History of the goal: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_goal.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_goal` |

### ods_shift

History of the shift: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_shift.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_shift` |

### stg_course

Staging view of course: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_dim_course` |
| Business key | `course_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `course_id` | varchar | business key |
| `course_name` | varchar(255) |  |
| `course_description` | string |  |
| `course_category` | varchar(100) |  |
| `course_type` | varchar(50) |  |
| `provider` | varchar(100) |  |
| `duration_minutes` | number(5,0) |  |
| `difficulty_level` | varchar(20) |  |
| `language` | varchar(50) |  |
| `is_mandatory` | boolean |  |
| `is_active` | boolean |  |
| `primary_skill` | varchar(100) |  |
| `skill_tags` | variant |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### stg_goal

Staging view of goal: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_dim_goal` |
| Business key | `goal_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `goal_id` | varchar | business key |
| `goal_name` | varchar(500) |  |
| `goal_type` | varchar(50) |  |
| `goal_category` | varchar(50) |  |
| `visibility` | varchar(20) |  |
| `start_date` | date |  |
| `due_date` | date |  |
| `period_name` | varchar(50) |  |
| `parent_goal_id` | varchar |  |
| `alignment_level` | varchar(20) |  |
| `is_active` | boolean |  |
| `is_archived` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### stg_shift

Staging view of shift: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.WORKFORCE.stg_dim_shift` |
| Business key | `shift_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `shift_id` | varchar | business key |
| `shift_type` | varchar(50) |  |
| `start_time` | time |  |
| `end_time` | time |  |
| `duration_hours` | number(5,2) |  |
| `break_duration_minutes` | number(3,0) |  |
| `role_name` | varchar(100) |  |
| `station_name` | varchar(100) |  |
| `department_name` | varchar(100) |  |
| `is_open_shift` | boolean |  |
| `is_sick_cover` | boolean |  |
| `published_date` | timestamp_ntz |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>
