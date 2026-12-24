# Workforce data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_course

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `course_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `course_durable_key` | varchar | durable key | The same for every version of one course. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True when current row |  |
| `effective_from_date` | date | version | Row start date |  |
| `effective_to_date` | date | version | Row end date |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `course_id` | varchar | business key | LMS Course ID | must be filled |
| `course_name` | varchar(255) | attribute | Course title |  |
| `course_description` | string | attribute | Course description |  |
| `course_category` | varchar(100) | attribute | Category (Compliance, Skills, Onboarding, Product) |  |
| `course_type` | varchar(50) | attribute | Type (E-learning, Classroom, Webinar, Video) |  |
| `provider` | varchar(100) | attribute | Content provider (Internal, LinkedIn Learning, Udemy) |  |
| `duration_minutes` | number(5,0) | attribute | Estimated duration |  |
| `difficulty_level` | varchar(20) | attribute | Beginner, Intermediate, Advanced |  |
| `language` | varchar(50) | attribute | Course language |  |
| `is_mandatory` | boolean | attribute | True if mandatory training |  |
| `is_active` | boolean | attribute | True if course is currently active |  |
| `primary_skill` | varchar(100) | attribute | Primary skill taught |  |
| `skill_tags` | variant | attribute | JSON array of skill tags |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system (360Learning, Absorb LMS) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_goal

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `goal_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `goal_durable_key` | varchar | durable key | The same for every version of one goal. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True when current row |  |
| `effective_from_date` | date | version | Row start date |  |
| `effective_to_date` | date | version | Row end date |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `goal_id` | varchar | business key | 15Five Goal/Objective ID | must be filled |
| `goal_name` | varchar(500) | attribute | Goal title/description |  |
| `goal_type` | varchar(50) | attribute | Type (OKR, KPI, Project, Personal Development) |  |
| `goal_category` | varchar(50) | attribute | Category (Revenue, Product, Customer, Team) |  |
| `visibility` | varchar(20) | attribute | Public, Private, Team |  |
| `start_date` | date | attribute | Goal start date |  |
| `due_date` | date | attribute | Goal due date |  |
| `period_name` | varchar(50) | attribute | Time period (Q1 2024, H1 2024) |  |
| `parent_goal_id` | varchar | attribute | ID of parent goal for alignment |  |
| `alignment_level` | varchar(20) | attribute | Company, Department, Individual |  |
| `is_active` | boolean | attribute | True if goal is active |  |
| `is_archived` | boolean | attribute | True if goal is archived |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system (15Five) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_shift

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `shift_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `shift_durable_key` | varchar | durable key | The same for every version of one shift. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True when current row |  |
| `effective_from_date` | date | version | Row start date |  |
| `effective_to_date` | date | version | Row end date |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `shift_id` | varchar | business key | 7Shifts Shift ID | must be filled |
| `shift_type` | varchar(50) | attribute | Opening, Closing, Mid-Day, Split |  |
| `start_time` | time | attribute | Scheduled start time |  |
| `end_time` | time | attribute | Scheduled end time |  |
| `duration_hours` | number(5,2) | attribute | Scheduled duration in hours |  |
| `break_duration_minutes` | number(3,0) | attribute | Scheduled break duration |  |
| `role_name` | varchar(100) | attribute | Scheduled role (Server, Cook, Bartender) |  |
| `station_name` | varchar(100) | attribute | Assigned station (Patio, Grill, Bar) |  |
| `department_name` | varchar(100) | attribute | Department (FOH, BOH) |  |
| `is_open_shift` | boolean | attribute | True if shift was an open shift picked up |  |
| `is_sick_cover` | boolean | attribute | True if covering for sick employee |  |
| `published_date` | timestamp_ntz | attribute | Date shift was published |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system (7Shifts) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_survey

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `survey_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `survey_id` | varchar | business key | Survey/Question ID | must be filled |
| `survey_name` | varchar(255) | attribute | Name of the survey (e.g., Q1 Pulse) |  |
| `question_text` | varchar(1000) | attribute | Full text of the question |  |
| `question_category` | varchar(100) | attribute | Category (Engagement, Culture, Management, Wellness) |  |
| `response_type` | varchar(50) | attribute | Type (Likert Scale, Yes/No, Open Text, eNPS) |  |
| `scale_min` | number(3,0) | attribute | Minimum scale value (e.g., 1) |  |
| `scale_max` | number(3,0) | attribute | Maximum scale value (e.g., 5 or 10) |  |
| `is_anonymous` | boolean | attribute | True if responses are anonymous |  |
| `frequency` | varchar(50) | attribute | Frequency (Weekly, Monthly, Quarterly) |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system (15Five) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_benefit_enrolment

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `benefit_enrolment_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `employee_key` | varchar | link | FK to DIM_EMPLOYEE; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to DIM_CURRENCY; -1 when unknown. |  |
| `enrolled_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `ended_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `enrolment_id` | varchar | business key | Business identifier; part of the key of the benefit enrolment. | must be filled |
| `employee_id` | varchar | link source | Business identifier of the employee; used to find `employee_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `benefit_type` | varchar(100) | attribute | TODO: describe |  |
| `enrolled_date` | date | attribute | TODO: describe |  |
| `ended_date` | date | attribute | TODO: describe |  |
| `employee_contribution` | number(18,2) | attribute | TODO: describe |  |
| `employer_contribution` | number(18,2) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_employee_change

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `employee_change_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (who changed); -1 when unknown. |  |
| `previous_manager_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (manager before); -1 when unknown. |  |
| `new_manager_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (manager after); -1 when unknown. |  |
| `effective_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `employee_change_id` | varchar | business key | Business identifier; part of the key of the employee change. | must be filled |
| `employee_id` | varchar | link source | Business identifier of the employee; used to find `employee_key`. |  |
| `change_type` | varchar(50) | attribute | Joiner, leaver, promotion or transfer. |  |
| `effective_date` | date | attribute | TODO: describe |  |
| `previous_job_title` | varchar(255) | attribute | TODO: describe |  |
| `new_job_title` | varchar(255) | attribute | TODO: describe |  |
| `previous_department` | varchar(255) | attribute | TODO: describe |  |
| `new_department` | varchar(255) | attribute | TODO: describe |  |
| `previous_manager_id` | varchar | link source | Business identifier of the employee; used to find `previous_manager_key`. |  |
| `new_manager_id` | varchar | link source | Business identifier of the employee; used to find `new_manager_key`. |  |
| `previous_salary` | number(18,2) | attribute | Pay before the change. Masked for ordinary roles. |  |
| `new_salary` | number(18,2) | attribute | Pay after the change. Masked for ordinary roles. |  |
| `is_voluntary` | boolean | attribute | TODO: describe |  |
| `leaver_reason_category` | varchar(100) | attribute | TODO: describe |  |
| `change_notes` | varchar | attribute | Free-text notes. Masked for ordinary roles. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_employee_sentiment

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `sentiment_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE Text hash in the composite models; -1 when unknown. |  |
| `survey_key` | varchar | link | FK to WORKFORCE.DIM_SURVEY Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `employee_id` | varchar | business key | Business identifier; part of the key of the employee sentiment. | must be filled |
| `survey_id` | varchar | business key | Business identifier; part of the key of the employee sentiment. | must be filled |
| `date_key` | number(38,0) | business key | FK to REFERENCE_DATA.DIM_DATE (Response Date) | must be filled |
| `response_value_numeric` | number(10,2) | attribute | Numeric response value (e.g., 1-5) |  |
| `response_text` | string | attribute | Open text response |  |
| `sentiment_score` | number(5,4) | attribute | NLP Sentiment Score (-1.0 to 1.0) |  |
| `sentiment_label` | varchar(20) | attribute | Positive, Negative, Neutral |  |
| `topics_detected` | variant | attribute | JSON array of topics detected in text |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system (15Five) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_headcount_monthly

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `headcount_key` |  | derived | Key of the row: one per month and department. | must be filled |
| `month_start_date_key` |  | derived | TODO: describe |  |
| `attrition_rate` |  | derived | TODO: describe |  |

## fact_headcount_plan

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `headcount_plan_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `org_unit_key` | varchar | link | FK to DIM_ORG_UNIT; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to DIM_CURRENCY; -1 when unknown. |  |
| `period_start_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `headcount_plan_id` | varchar | business key | Business identifier; part of the key of the headcount plan. | must be filled |
| `org_unit_id` | varchar | link source | Business identifier of the org unit; used to find `org_unit_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `plan_version` | varchar(50) | attribute | TODO: describe |  |
| `period_start_date` | date | attribute | TODO: describe |  |
| `planned_headcount` | number(9,2) | attribute | TODO: describe |  |
| `planned_salary_cost` | number(18,2) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_leave_request

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `leave_request_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (who is away); -1 when unknown. |  |
| `approved_by_employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (approver); -1 when unknown. |  |
| `start_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `end_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `requested_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `leave_request_id` | varchar | business key | Business identifier; part of the key of the leave request. | must be filled |
| `employee_id` | varchar | link source | Business identifier of the employee; used to find `employee_key`. |  |
| `leave_category` | varchar(50) | attribute | Annual, sickness, parental, unpaid or other. |  |
| `absence_reason` | varchar | attribute | Free-text reason. May hold health data, so it is masked for ordinary roles. |  |
| `start_date` | date | attribute | TODO: describe |  |
| `end_date` | date | attribute | TODO: describe |  |
| `days_requested` | number(9,2) | attribute | TODO: describe |  |
| `hours_requested` | number(9,2) | attribute | TODO: describe |  |
| `is_paid` | boolean | attribute | TODO: describe |  |
| `request_status` | varchar(50) | attribute | TODO: describe |  |
| `requested_date` | date | attribute | TODO: describe |  |
| `approved_by_employee_id` | varchar | link source | Business identifier of the employee; used to find `approved_by_employee_key`. |  |
| `approved_date` | date | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_payroll_summary

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `payroll_summary_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE Text hash in the composite models; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `employee_id` | varchar | business key | Business identifier; part of the key of the payroll summary. | must be filled |
| `pay_period_start_date` | date | business key | Start of pay period | must be filled |
| `pay_date_key` | number(38,0) | attribute | FK to REFERENCE_DATA.DIM_DATE (Pay Date) |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `pay_period_end_date` | date | attribute | End of pay period |  |
| `check_number` | varchar(50) | attribute | Pay check/advice number |  |
| `gross_pay` | number(18,2) | attribute | Total gross pay |  |
| `regular_pay` | number(18,2) | attribute | Regular earnings |  |
| `overtime_pay` | number(18,2) | attribute | Overtime earnings |  |
| `bonus_pay` | number(18,2) | attribute | Bonus/Commission earnings |  |
| `pto_pay` | number(18,2) | attribute | Paid Time Off earnings |  |
| `total_taxes` | number(18,2) | attribute | Total taxes withheld |  |
| `federal_tax` | number(18,2) | attribute | Federal income tax |  |
| `state_tax` | number(18,2) | attribute | State income tax |  |
| `social_security_tax` | number(18,2) | attribute | Social Security tax |  |
| `medicare_tax` | number(18,2) | attribute | Medicare tax |  |
| `benefits_deduction` | number(18,2) | attribute | Health/Dental/Vision deductions |  |
| `retirement_deduction` | number(18,2) | attribute | 401k/Retirement contribution |  |
| `net_pay` | number(18,2) | attribute | Net pay distributed |  |
| `reimbursements` | number(18,2) | attribute | Expense reimbursements (non-taxable) |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system (ADP) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_performance_review

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `performance_review_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (Reviewee) Text hash in the composite models; -1 when unknown. |  |
| `reviewer_employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (Reviewer) Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `employee_id` | varchar | business key | Business identifier; part of the key of the performance review. | must be filled |
| `review_date_key` | number(38,0) | business key | FK to REFERENCE_DATA.DIM_DATE (Review Date) | must be filled |
| `reviewer_employee_id` | varchar | business key | Business identifier; part of the key of the performance review. | must be filled |
| `review_cycle_name` | varchar(100) | attribute | Name of review cycle (e.g., Q1 2024) |  |
| `review_type` | varchar(50) | business key | Type (Self, Manager, Peer, 360) | must be filled |
| `status` | varchar(50) | attribute | Status (Draft, Submitted, Shared, Signed) |  |
| `overall_rating` | number(3,2) | attribute | Overall performance rating |  |
| `potential_rating` | number(3,2) | attribute | Potential rating (9-box) |  |
| `values_rating` | number(3,2) | attribute | Core values alignment rating |  |
| `competency_rating` | number(3,2) | attribute | Skills/Competency rating |  |
| `goals_assigned_count` | number(5,0) | attribute | Number of goals assigned | zero or more |
| `goals_completed_count` | number(5,0) | attribute | Number of goals completed | zero or more |
| `goal_completion_pct` | number(5,2) | attribute | Percentage of goals completed |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system (15Five) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_safety_incident

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `safety_incident_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `location_key` | varchar | link | FK to DIM_LOCATION; -1 when unknown. |  |
| `employee_key` | varchar | link | FK to DIM_EMPLOYEE; -1 when unknown. |  |
| `incident_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `safety_incident_id` | varchar | business key | Business identifier; part of the key of the safety incident. | must be filled |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `employee_id` | varchar | link source | Business identifier of the employee; used to find `employee_key`. |  |
| `incident_date` | date | attribute | TODO: describe |  |
| `incident_category` | varchar(100) | attribute | TODO: describe |  |
| `severity` | varchar(50) | attribute | TODO: describe |  |
| `is_reportable` | boolean | attribute | TODO: describe |  |
| `days_lost` | number(9,1) | attribute | TODO: describe |  |
| `incident_description` | varchar(2000) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_shift_labor

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `shift_labor_key` | varchar | key | Surrogate key for shift labour record Text hash in the composite models; -1 when unknown. | must be filled |
| `employee_key` | varchar | link | FK to DIM_EMPLOYEE Text hash in the composite models; -1 when unknown. |  |
| `location_key` | varchar | link | FK to DIM_LOCATION Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `shift_id` | varchar | business key | Business shift identifier | must be filled |
| `employee_id` | varchar | business key | Business identifier; part of the key of the shift labour. | must be filled |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `date_key` | number(8,0) | attribute | FK to DIM_DATE for shift date |  |
| `time_key_start` | number(6,0) | attribute | FK to DIM_TIME for shift start |  |
| `time_key_end` | number(6,0) | attribute | FK to DIM_TIME for shift end |  |
| `role_assigned` | varchar(100) | attribute | Role performed during shift |  |
| `hours_scheduled` | number(6,2) | attribute | Scheduled hours |  |
| `hours_worked` | number(6,2) | attribute | Actual hours worked |  |
| `overtime_hours` | number(6,2) | attribute | Overtime hours worked | zero or more |
| `wage_cost` | number(12,2) | attribute | Wage cost for the shift |  |
| `tip_share_amount` | number(10,2) | attribute | Tips distributed for the shift |  |
| `labor_category` | varchar(50) | attribute | Category (FOH, BOH, Management) |  |
| `shift_status` | varchar(20) | attribute | Status (Scheduled, Completed, Missed, Reassigned) |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Labour management system source |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_time_punch

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `time_punch_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE Text hash in the composite models; -1 when unknown. |  |
| `location_key` | varchar | link | FK to REFERENCE_DATA.DIM_LOCATION Text hash in the composite models; -1 when unknown. |  |
| `shift_key` | varchar | link | FK to WORKFORCE.DIM_SHIFT Text hash in the composite models; -1 when unknown. |  |
| `date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE (Clock In Date) |  |
| `time_key` | integer | time key | FK to REFERENCE_DATA.DIM_TIME (Clock In Time) |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `employee_id` | varchar | business key | Business identifier; part of the key of the time punch. | must be filled |
| `clock_in_timestamp` | timestamp_ntz | business key | Actual clock in time | must be filled |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `shift_id` | varchar | link source | Business identifier of the shift; used to find `shift_key`. |  |
| `date_key` | number(38,0) | attribute | FK to REFERENCE_DATA.DIM_DATE (Clock In Date) |  |
| `time_key` | number(38,0) | attribute | FK to REFERENCE_DATA.DIM_TIME (Clock In Time) |  |
| `clock_out_timestamp` | timestamp_ntz | attribute | Actual clock out time |  |
| `hours_worked` | number(10,2) | attribute | Total hours worked |  |
| `regular_hours` | number(10,2) | attribute | Regular hours | zero or more |
| `overtime_hours` | number(10,2) | attribute | Overtime hours | zero or more |
| `break_hours` | number(10,2) | attribute | Unpaid break duration | zero or more |
| `late_minutes` | number(10,0) | attribute | Minutes late for shift | zero or more |
| `left_early_minutes` | number(10,0) | attribute | Minutes left early | zero or more |
| `missed_break` | boolean | attribute | True if required break was missed |  |
| `hourly_rate` | number(10,2) | attribute | Hourly rate at time of punch |  |
| `estimated_cost` | number(10,2) | attribute | Estimated labour cost (Hours * Rate) |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system (7Shifts, ADP) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_training_progress

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `training_progress_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE Text hash in the composite models; -1 when unknown. |  |
| `course_key` | varchar | link | FK to WORKFORCE.DIM_COURSE Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `employee_id` | varchar | business key | Business identifier; part of the key of the training progress. | must be filled |
| `course_id` | varchar | business key | Business identifier; part of the key of the training progress. | must be filled |
| `enrolled_date_key` | number(38,0) | attribute | FK to REFERENCE_DATA.DIM_DATE (Enrolment) |  |
| `completed_date_key` | number(38,0) | attribute | FK to REFERENCE_DATA.DIM_DATE (Completion) |  |
| `status` | varchar(50) | attribute | Status (Not Started, In Progress, Completed, Expired) |  |
| `progress_pct` | number(5,2) | attribute | Completion percentage (0-100) |  |
| `time_spent_minutes` | number(10,0) | attribute | Total time spent on course | zero or more |
| `score` | number(5,2) | attribute | Assessment score |  |
| `passed` | boolean | attribute | True if passed |  |
| `certificate_earned` | boolean | attribute | True if certificate issued |  |
| `certificate_url` | varchar(500) | attribute | Link to certificate |  |
| `expires_date` | date | attribute | Date certification expires |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system (360Learning, Absorb LMS) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
