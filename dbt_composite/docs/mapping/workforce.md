# Workforce source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_course

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `course_key` | varchar | derived | md5 of the version's row key and its valid_from. | COURSE_KEY | was a number; now a text hash |
| `course_durable_key` | varchar | derived | md5 of the business key (course_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `load_timestamp` | timestamp_ntz | stg_dim_course.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_course.is_deleted | Passed through from the version's history row. |  | new |
| `course_id` | varchar | stg_dim_course.course_id | Passed through from the version's history row. | COURSE_ID | type was varchar(100) |
| `course_name` | varchar(255) | stg_dim_course.course_name | Passed through from the version's history row. | COURSE_NAME | same |
| `course_description` | string | stg_dim_course.course_description | Passed through from the version's history row. | COURSE_DESCRIPTION | type was varchar |
| `course_category` | varchar(100) | stg_dim_course.course_category | Passed through from the version's history row. | COURSE_CATEGORY | same |
| `course_type` | varchar(50) | stg_dim_course.course_type | Passed through from the version's history row. | COURSE_TYPE | same |
| `provider` | varchar(100) | stg_dim_course.provider | Passed through from the version's history row. | PROVIDER | same |
| `duration_minutes` | number(5,0) | stg_dim_course.duration_minutes | Passed through from the version's history row. | DURATION_MINUTES | same |
| `difficulty_level` | varchar(20) | stg_dim_course.difficulty_level | Passed through from the version's history row. | DIFFICULTY_LEVEL | same |
| `language` | varchar(50) | stg_dim_course.language | Passed through from the version's history row. | LANGUAGE | same |
| `is_mandatory` | boolean | stg_dim_course.is_mandatory | Passed through from the version's history row. | IS_MANDATORY | same |
| `is_active` | boolean | stg_dim_course.is_active | Passed through from the version's history row. | IS_ACTIVE | same |
| `primary_skill` | varchar(100) | stg_dim_course.primary_skill | Passed through from the version's history row. | PRIMARY_SKILL | same |
| `skill_tags` | variant | stg_dim_course.skill_tags | Passed through from the version's history row. | SKILL_TAGS | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_course.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_course.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_dim_course.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_course.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_goal

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `goal_key` | varchar | derived | md5 of the version's row key and its valid_from. | GOAL_KEY | was a number; now a text hash |
| `goal_durable_key` | varchar | derived | md5 of the business key (goal_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `load_timestamp` | timestamp_ntz | stg_dim_goal.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_goal.is_deleted | Passed through from the version's history row. |  | new |
| `goal_id` | varchar | stg_dim_goal.goal_id | Passed through from the version's history row. | GOAL_ID | type was varchar(100) |
| `goal_name` | varchar(500) | stg_dim_goal.goal_name | Passed through from the version's history row. | GOAL_NAME | same |
| `goal_type` | varchar(50) | stg_dim_goal.goal_type | Passed through from the version's history row. | GOAL_TYPE | same |
| `goal_category` | varchar(50) | stg_dim_goal.goal_category | Passed through from the version's history row. | GOAL_CATEGORY | same |
| `visibility` | varchar(20) | stg_dim_goal.visibility | Passed through from the version's history row. | VISIBILITY | same |
| `start_date` | date | stg_dim_goal.start_date | Passed through from the version's history row. | START_DATE | same |
| `due_date` | date | stg_dim_goal.due_date | Passed through from the version's history row. | DUE_DATE | same |
| `period_name` | varchar(50) | stg_dim_goal.period_name | Passed through from the version's history row. | PERIOD_NAME | same |
| `parent_goal_id` | varchar | stg_dim_goal.parent_goal_id | Passed through from the version's history row. | PARENT_GOAL_ID | type was varchar(100) |
| `alignment_level` | varchar(20) | stg_dim_goal.alignment_level | Passed through from the version's history row. | ALIGNMENT_LEVEL | same |
| `is_active` | boolean | stg_dim_goal.is_active | Passed through from the version's history row. | IS_ACTIVE | same |
| `is_archived` | boolean | stg_dim_goal.is_archived | Passed through from the version's history row. | IS_ARCHIVED | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_goal.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_goal.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_dim_goal.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_goal.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_shift

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `shift_key` | varchar | derived | md5 of the version's row key and its valid_from. | SHIFT_KEY | was a number; now a text hash |
| `shift_durable_key` | varchar | derived | md5 of the business key (shift_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `load_timestamp` | timestamp_ntz | stg_dim_shift.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_shift.is_deleted | Passed through from the version's history row. |  | new |
| `shift_id` | varchar | stg_dim_shift.shift_id | Passed through from the version's history row. | SHIFT_ID | type was varchar(50) |
| `shift_type` | varchar(50) | stg_dim_shift.shift_type | Passed through from the version's history row. | SHIFT_TYPE | same |
| `start_time` | time | stg_dim_shift.start_time | Passed through from the version's history row. | START_TIME | same |
| `end_time` | time | stg_dim_shift.end_time | Passed through from the version's history row. | END_TIME | same |
| `duration_hours` | number(5,2) | stg_dim_shift.duration_hours | Passed through from the version's history row. | DURATION_HOURS | same |
| `break_duration_minutes` | number(3,0) | stg_dim_shift.break_duration_minutes | Passed through from the version's history row. | BREAK_DURATION_MINUTES | same |
| `role_name` | varchar(100) | stg_dim_shift.role_name | Passed through from the version's history row. | ROLE_NAME | same |
| `station_name` | varchar(100) | stg_dim_shift.station_name | Passed through from the version's history row. | STATION_NAME | same |
| `department_name` | varchar(100) | stg_dim_shift.department_name | Passed through from the version's history row. | DEPARTMENT_NAME | same |
| `is_open_shift` | boolean | stg_dim_shift.is_open_shift | Passed through from the version's history row. | IS_OPEN_SHIFT | same |
| `is_sick_cover` | boolean | stg_dim_shift.is_sick_cover | Passed through from the version's history row. | IS_SICK_COVER | same |
| `published_date` | timestamp_ntz | stg_dim_shift.published_date | Passed through from the version's history row. | PUBLISHED_DATE | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_shift.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_shift.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_dim_shift.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_shift.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_survey

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `survey_key` | varchar | derived | md5 of the business key (survey_id); -1 when any part is null. | SURVEY_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_survey.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_survey.is_deleted | Passed through from the latest row. |  | new |
| `survey_id` | varchar | stg_dim_survey.survey_id | Passed through from the latest row. | SURVEY_ID | type was varchar(100) |
| `survey_name` | varchar(255) | stg_dim_survey.survey_name | Passed through from the latest row. | SURVEY_NAME | same |
| `question_text` | varchar(1000) | stg_dim_survey.question_text | Passed through from the latest row. | QUESTION_TEXT | same |
| `question_category` | varchar(100) | stg_dim_survey.question_category | Passed through from the latest row. | QUESTION_CATEGORY | same |
| `response_type` | varchar(50) | stg_dim_survey.response_type | Passed through from the latest row. | RESPONSE_TYPE | same |
| `scale_min` | number(3,0) | stg_dim_survey.scale_min | Passed through from the latest row. | SCALE_MIN | same |
| `scale_max` | number(3,0) | stg_dim_survey.scale_max | Passed through from the latest row. | SCALE_MAX | same |
| `is_anonymous` | boolean | stg_dim_survey.is_anonymous | Passed through from the latest row. | IS_ANONYMOUS | same |
| `frequency` | varchar(50) | stg_dim_survey.frequency | Passed through from the latest row. | FREQUENCY | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_survey.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_survey.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_dim_survey.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_survey.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_benefit_enrolment

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `benefit_enrolment_key` | varchar | derived | md5 of the grain (enrolment_id); empty parts allowed. |  | new |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `enrolled_date_key` | integer | derived | YYYYMMDD of feed enrolled_date. |  | new |
| `ended_date_key` | integer | derived | YYYYMMDD of feed ended_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_benefit_enrolment.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_benefit_enrolment.is_deleted | Passed through from the latest row. |  | new |
| `enrolment_id` | varchar | stg_fact_benefit_enrolment.enrolment_id | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_benefit_enrolment.employee_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_benefit_enrolment.currency_id | Passed through from the latest row. |  | new |
| `benefit_type` | varchar(100) | stg_fact_benefit_enrolment.benefit_type | Passed through from the latest row. |  | new |
| `enrolled_date` | date | stg_fact_benefit_enrolment.enrolled_date | Passed through from the latest row. |  | new |
| `ended_date` | date | stg_fact_benefit_enrolment.ended_date | Passed through from the latest row. |  | new |
| `employee_contribution` | number(18,2) | stg_fact_benefit_enrolment.employee_contribution | Passed through from the latest row. |  | new |
| `employer_contribution` | number(18,2) | stg_fact_benefit_enrolment.employer_contribution | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_benefit_enrolment.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_benefit_enrolment.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_benefit_enrolment.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_benefit_enrolment.batch_id | Passed through from the latest row. |  | staging only |

## fact_employee_change

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `employee_change_key` | varchar | derived | md5 of the grain (employee_change_id); empty parts allowed. |  | new |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `previous_manager_key` | varchar | derived | Hash of feed previous_manager_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `new_manager_key` | varchar | derived | Hash of feed new_manager_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `effective_date_key` | integer | derived | YYYYMMDD of feed effective_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_employee_change.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_employee_change.is_deleted | Passed through from the latest row. |  | new |
| `employee_change_id` | varchar | stg_fact_employee_change.employee_change_id | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_employee_change.employee_id | Passed through from the latest row. |  | new |
| `change_type` | varchar(50) | stg_fact_employee_change.change_type | Passed through from the latest row. |  | new |
| `effective_date` | date | stg_fact_employee_change.effective_date | Passed through from the latest row. |  | new |
| `previous_job_title` | varchar(255) | stg_fact_employee_change.previous_job_title | Passed through from the latest row. |  | new |
| `new_job_title` | varchar(255) | stg_fact_employee_change.new_job_title | Passed through from the latest row. |  | new |
| `previous_department` | varchar(255) | stg_fact_employee_change.previous_department | Passed through from the latest row. |  | new |
| `new_department` | varchar(255) | stg_fact_employee_change.new_department | Passed through from the latest row. |  | new |
| `previous_manager_id` | varchar | stg_fact_employee_change.previous_manager_id | Passed through from the latest row. |  | new |
| `new_manager_id` | varchar | stg_fact_employee_change.new_manager_id | Passed through from the latest row. |  | new |
| `previous_salary` | number(18,2) | stg_fact_employee_change.previous_salary | Passed through from the latest row. |  | new |
| `new_salary` | number(18,2) | stg_fact_employee_change.new_salary | Passed through from the latest row. |  | new |
| `is_voluntary` | boolean | stg_fact_employee_change.is_voluntary | Passed through from the latest row. |  | new |
| `leaver_reason_category` | varchar(100) | stg_fact_employee_change.leaver_reason_category | Passed through from the latest row. |  | new |
| `change_notes` | varchar | stg_fact_employee_change.change_notes | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_employee_change.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_employee_change.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_employee_change.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_employee_change.batch_id | Passed through from the latest row. |  | staging only |

## fact_employee_sentiment

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `sentiment_key` | varchar | derived | md5 of the grain (employee_id, survey_id, date_key); empty parts allowed. | SENTIMENT_KEY | was a number; now a text hash |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` current version; -1 when it has not arrived. | EMPLOYEE_KEY | was a number; now a text hash |
| `survey_key` | varchar | derived | Hash of feed survey_id matches `dim_survey.survey_key`; -1 when it has not arrived. | SURVEY_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_employee_sentiment.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_employee_sentiment.is_deleted | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_employee_sentiment.employee_id | Passed through from the latest row. |  | new |
| `survey_id` | varchar | stg_fact_employee_sentiment.survey_id | Passed through from the latest row. |  | new |
| `date_key` | number(38,0) | stg_fact_employee_sentiment.date_key | Passed through from the latest row. | DATE_KEY | same |
| `response_value_numeric` | number(10,2) | stg_fact_employee_sentiment.response_value_numeric | Passed through from the latest row. | RESPONSE_VALUE_NUMERIC | same |
| `response_text` | string | stg_fact_employee_sentiment.response_text | Passed through from the latest row. | RESPONSE_TEXT | type was varchar |
| `sentiment_score` | number(5,4) | stg_fact_employee_sentiment.sentiment_score | Passed through from the latest row. | SENTIMENT_SCORE | same |
| `sentiment_label` | varchar(20) | stg_fact_employee_sentiment.sentiment_label | Passed through from the latest row. | SENTIMENT_LABEL | same |
| `topics_detected` | variant | stg_fact_employee_sentiment.topics_detected | Passed through from the latest row. | TOPICS_DETECTED | same |
| `record_created_timestamp` | timestamp_ntz | stg_fact_employee_sentiment.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_employee_sentiment.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_employee_sentiment.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_employee_sentiment.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_headcount_monthly

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `headcount_key` |  | model SQL | See the model SQL. |  | new |
| `month_start_date_key` |  | model SQL | See the model SQL. |  | new |
| `attrition_rate` |  | model SQL | See the model SQL. |  | new |

## fact_headcount_plan

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `headcount_plan_key` | varchar | derived | md5 of the grain (headcount_plan_id); empty parts allowed. |  | new |
| `org_unit_key` | varchar | derived | Hash of feed org_unit_id finds the `dim_org_unit` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `period_start_date_key` | integer | derived | YYYYMMDD of feed period_start_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_headcount_plan.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_headcount_plan.is_deleted | Passed through from the latest row. |  | new |
| `headcount_plan_id` | varchar | stg_fact_headcount_plan.headcount_plan_id | Passed through from the latest row. |  | new |
| `org_unit_id` | varchar | stg_fact_headcount_plan.org_unit_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_headcount_plan.currency_id | Passed through from the latest row. |  | new |
| `plan_version` | varchar(50) | stg_fact_headcount_plan.plan_version | Passed through from the latest row. |  | new |
| `period_start_date` | date | stg_fact_headcount_plan.period_start_date | Passed through from the latest row. |  | new |
| `planned_headcount` | number(9,2) | stg_fact_headcount_plan.planned_headcount | Passed through from the latest row. |  | new |
| `planned_salary_cost` | number(18,2) | stg_fact_headcount_plan.planned_salary_cost | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_headcount_plan.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_headcount_plan.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_headcount_plan.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_headcount_plan.batch_id | Passed through from the latest row. |  | staging only |

## fact_leave_request

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `leave_request_key` | varchar | derived | md5 of the grain (leave_request_id); empty parts allowed. |  | new |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `approved_by_employee_key` | varchar | derived | Hash of feed approved_by_employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `start_date_key` | integer | derived | YYYYMMDD of feed start_date. |  | new |
| `end_date_key` | integer | derived | YYYYMMDD of feed end_date. |  | new |
| `requested_date_key` | integer | derived | YYYYMMDD of feed requested_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_leave_request.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_leave_request.is_deleted | Passed through from the latest row. |  | new |
| `leave_request_id` | varchar | stg_fact_leave_request.leave_request_id | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_leave_request.employee_id | Passed through from the latest row. |  | new |
| `leave_category` | varchar(50) | stg_fact_leave_request.leave_category | Passed through from the latest row. |  | new |
| `absence_reason` | varchar | stg_fact_leave_request.absence_reason | Passed through from the latest row. |  | new |
| `start_date` | date | stg_fact_leave_request.start_date | Passed through from the latest row. |  | new |
| `end_date` | date | stg_fact_leave_request.end_date | Passed through from the latest row. |  | new |
| `days_requested` | number(9,2) | stg_fact_leave_request.days_requested | Passed through from the latest row. |  | new |
| `hours_requested` | number(9,2) | stg_fact_leave_request.hours_requested | Passed through from the latest row. |  | new |
| `is_paid` | boolean | stg_fact_leave_request.is_paid | Passed through from the latest row. |  | new |
| `request_status` | varchar(50) | stg_fact_leave_request.request_status | Passed through from the latest row. |  | new |
| `requested_date` | date | stg_fact_leave_request.requested_date | Passed through from the latest row. |  | new |
| `approved_by_employee_id` | varchar | stg_fact_leave_request.approved_by_employee_id | Passed through from the latest row. |  | new |
| `approved_date` | date | stg_fact_leave_request.approved_date | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_leave_request.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_leave_request.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_leave_request.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_leave_request.batch_id | Passed through from the latest row. |  | staging only |

## fact_payroll_summary

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `payroll_summary_key` | varchar | derived | md5 of the grain (employee_id, pay_period_start_date); empty parts allowed. | PAYROLL_SUMMARY_KEY | was a number; now a text hash |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | EMPLOYEE_KEY | was a number; now a text hash |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. | CURRENCY_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_payroll_summary.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_payroll_summary.is_deleted | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_payroll_summary.employee_id | Passed through from the latest row. |  | new |
| `pay_period_start_date` | date | stg_fact_payroll_summary.pay_period_start_date | Passed through from the latest row. | PAY_PERIOD_START_DATE | same |
| `pay_date_key` | number(38,0) | stg_fact_payroll_summary.pay_date_key | Passed through from the latest row. | PAY_DATE_KEY | same |
| `currency_id` | varchar | stg_fact_payroll_summary.currency_id | Passed through from the latest row. |  | new |
| `pay_period_end_date` | date | stg_fact_payroll_summary.pay_period_end_date | Passed through from the latest row. | PAY_PERIOD_END_DATE | same |
| `check_number` | varchar(50) | stg_fact_payroll_summary.check_number | Passed through from the latest row. | CHECK_NUMBER | same |
| `gross_pay` | number(18,2) | stg_fact_payroll_summary.gross_pay | Passed through from the latest row. | GROSS_PAY | same |
| `regular_pay` | number(18,2) | stg_fact_payroll_summary.regular_pay | Passed through from the latest row. | REGULAR_PAY | same |
| `overtime_pay` | number(18,2) | stg_fact_payroll_summary.overtime_pay | Passed through from the latest row. | OVERTIME_PAY | same |
| `bonus_pay` | number(18,2) | stg_fact_payroll_summary.bonus_pay | Passed through from the latest row. | BONUS_PAY | same |
| `pto_pay` | number(18,2) | stg_fact_payroll_summary.pto_pay | Passed through from the latest row. | PTO_PAY | same |
| `total_taxes` | number(18,2) | stg_fact_payroll_summary.total_taxes | Passed through from the latest row. | TOTAL_TAXES | same |
| `federal_tax` | number(18,2) | stg_fact_payroll_summary.federal_tax | Passed through from the latest row. | FEDERAL_TAX | same |
| `state_tax` | number(18,2) | stg_fact_payroll_summary.state_tax | Passed through from the latest row. | STATE_TAX | same |
| `social_security_tax` | number(18,2) | stg_fact_payroll_summary.social_security_tax | Passed through from the latest row. | SOCIAL_SECURITY_TAX | same |
| `medicare_tax` | number(18,2) | stg_fact_payroll_summary.medicare_tax | Passed through from the latest row. | MEDICARE_TAX | same |
| `benefits_deduction` | number(18,2) | stg_fact_payroll_summary.benefits_deduction | Passed through from the latest row. | BENEFITS_DEDUCTION | same |
| `retirement_deduction` | number(18,2) | stg_fact_payroll_summary.retirement_deduction | Passed through from the latest row. | RETIREMENT_DEDUCTION | same |
| `net_pay` | number(18,2) | stg_fact_payroll_summary.net_pay | Passed through from the latest row. | NET_PAY | same |
| `reimbursements` | number(18,2) | stg_fact_payroll_summary.reimbursements | Passed through from the latest row. | REIMBURSEMENTS | same |
| `record_created_timestamp` | timestamp_ntz | stg_fact_payroll_summary.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_payroll_summary.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_payroll_summary.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_payroll_summary.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_performance_review

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `performance_review_key` | varchar | derived | md5 of the grain (employee_id, reviewer_employee_id, review_date_key, review_type); empty parts allowed. | PERFORMANCE_REVIEW_KEY | was a number; now a text hash |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` current version; -1 when it has not arrived. | EMPLOYEE_KEY | was a number; now a text hash |
| `reviewer_employee_key` | varchar | derived | Hash of feed reviewer_employee_id finds the `dim_employee` current version; -1 when it has not arrived. | REVIEWER_EMPLOYEE_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_performance_review.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_performance_review.is_deleted | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_performance_review.employee_id | Passed through from the latest row. |  | new |
| `review_date_key` | number(38,0) | stg_fact_performance_review.review_date_key | Passed through from the latest row. | REVIEW_DATE_KEY | same |
| `reviewer_employee_id` | varchar | stg_fact_performance_review.reviewer_employee_id | Passed through from the latest row. |  | new |
| `review_cycle_name` | varchar(100) | stg_fact_performance_review.review_cycle_name | Passed through from the latest row. | REVIEW_CYCLE_NAME | same |
| `review_type` | varchar(50) | stg_fact_performance_review.review_type | Passed through from the latest row. | REVIEW_TYPE | same |
| `status` | varchar(50) | stg_fact_performance_review.status | Passed through from the latest row. | STATUS | same |
| `overall_rating` | number(3,2) | stg_fact_performance_review.overall_rating | Passed through from the latest row. | OVERALL_RATING | same |
| `potential_rating` | number(3,2) | stg_fact_performance_review.potential_rating | Passed through from the latest row. | POTENTIAL_RATING | same |
| `values_rating` | number(3,2) | stg_fact_performance_review.values_rating | Passed through from the latest row. | VALUES_RATING | same |
| `competency_rating` | number(3,2) | stg_fact_performance_review.competency_rating | Passed through from the latest row. | COMPETENCY_RATING | same |
| `goals_assigned_count` | number(5,0) | stg_fact_performance_review.goals_assigned_count | Passed through from the latest row. | GOALS_ASSIGNED_COUNT | same |
| `goals_completed_count` | number(5,0) | stg_fact_performance_review.goals_completed_count | Passed through from the latest row. | GOALS_COMPLETED_COUNT | same |
| `goal_completion_pct` | number(5,2) | stg_fact_performance_review.goal_completion_pct | Passed through from the latest row. | GOAL_COMPLETION_PCT | same |
| `record_created_timestamp` | timestamp_ntz | stg_fact_performance_review.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_performance_review.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_performance_review.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_performance_review.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_safety_incident

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `safety_incident_key` | varchar | derived | md5 of the grain (safety_incident_id); empty parts allowed. |  | new |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. |  | new |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `incident_date_key` | integer | derived | YYYYMMDD of feed incident_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_safety_incident.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_safety_incident.is_deleted | Passed through from the latest row. |  | new |
| `safety_incident_id` | varchar | stg_fact_safety_incident.safety_incident_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_safety_incident.location_id | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_safety_incident.employee_id | Passed through from the latest row. |  | new |
| `incident_date` | date | stg_fact_safety_incident.incident_date | Passed through from the latest row. |  | new |
| `incident_category` | varchar(100) | stg_fact_safety_incident.incident_category | Passed through from the latest row. |  | new |
| `severity` | varchar(50) | stg_fact_safety_incident.severity | Passed through from the latest row. |  | new |
| `is_reportable` | boolean | stg_fact_safety_incident.is_reportable | Passed through from the latest row. |  | new |
| `days_lost` | number(9,1) | stg_fact_safety_incident.days_lost | Passed through from the latest row. |  | new |
| `incident_description` | varchar(2000) | stg_fact_safety_incident.incident_description | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_safety_incident.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_safety_incident.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_safety_incident.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_safety_incident.batch_id | Passed through from the latest row. |  | staging only |

## fact_shift_labor

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `shift_labor_key` | varchar | derived | md5 of the grain (shift_id, employee_id); empty parts allowed. | SHIFT_LABOR_KEY | was a number; now a text hash |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` current version; -1 when it has not arrived. | EMPLOYEE_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` current version; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_shift_labor.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_shift_labor.is_deleted | Passed through from the latest row. |  | new |
| `shift_id` | varchar | stg_fact_shift_labor.shift_id | Passed through from the latest row. | SHIFT_ID | type was varchar(50) |
| `employee_id` | varchar | stg_fact_shift_labor.employee_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_shift_labor.location_id | Passed through from the latest row. |  | new |
| `date_key` | number(8,0) | stg_fact_shift_labor.date_key | Passed through from the latest row. | DATE_KEY | same |
| `time_key_start` | number(6,0) | stg_fact_shift_labor.time_key_start | Passed through from the latest row. | TIME_KEY_START | same |
| `time_key_end` | number(6,0) | stg_fact_shift_labor.time_key_end | Passed through from the latest row. | TIME_KEY_END | same |
| `role_assigned` | varchar(100) | stg_fact_shift_labor.role_assigned | Passed through from the latest row. | ROLE_ASSIGNED | same |
| `hours_scheduled` | number(6,2) | stg_fact_shift_labor.hours_scheduled | Passed through from the latest row. | HOURS_SCHEDULED | same |
| `hours_worked` | number(6,2) | stg_fact_shift_labor.hours_worked | Passed through from the latest row. | HOURS_WORKED | same |
| `overtime_hours` | number(6,2) | stg_fact_shift_labor.overtime_hours | Passed through from the latest row. | OVERTIME_HOURS | same |
| `wage_cost` | number(12,2) | stg_fact_shift_labor.wage_cost | Passed through from the latest row. | WAGE_COST | same |
| `tip_share_amount` | number(10,2) | stg_fact_shift_labor.tip_share_amount | Passed through from the latest row. | TIP_SHARE_AMOUNT | same |
| `labor_category` | varchar(50) | stg_fact_shift_labor.labor_category | Passed through from the latest row. | LABOR_CATEGORY | same |
| `shift_status` | varchar(20) | stg_fact_shift_labor.shift_status | Passed through from the latest row. | SHIFT_STATUS | same |
| `record_created_timestamp` | timestamp_ntz | stg_fact_shift_labor.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_shift_labor.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_shift_labor.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_shift_labor.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_time_punch

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `time_punch_key` | varchar | derived | md5 of the grain (employee_id, clock_in_timestamp); empty parts allowed. | TIME_PUNCH_KEY | was a number; now a text hash |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | EMPLOYEE_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `shift_key` | varchar | derived | Hash of feed shift_id finds the `dim_shift` version in force at the event time; -1 when it has not arrived. | SHIFT_KEY | was a number; now a text hash |
| `date_key` | integer | derived | YYYYMMDD of feed clock_in_timestamp. | DATE_KEY | type was number(38,0) |
| `time_key` | integer | derived | HHMMSS of feed clock_in_timestamp. | TIME_KEY | type was number(38,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_time_punch.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_time_punch.is_deleted | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_time_punch.employee_id | Passed through from the latest row. |  | new |
| `clock_in_timestamp` | timestamp_ntz | stg_fact_time_punch.clock_in_timestamp | Passed through from the latest row. | CLOCK_IN_TIMESTAMP | same |
| `location_id` | varchar | stg_fact_time_punch.location_id | Passed through from the latest row. |  | new |
| `shift_id` | varchar | stg_fact_time_punch.shift_id | Passed through from the latest row. |  | new |
| `date_key` | number(38,0) | stg_fact_time_punch.date_key | Passed through from the latest row. | DATE_KEY | same |
| `time_key` | number(38,0) | stg_fact_time_punch.time_key | Passed through from the latest row. | TIME_KEY | same |
| `clock_out_timestamp` | timestamp_ntz | stg_fact_time_punch.clock_out_timestamp | Passed through from the latest row. | CLOCK_OUT_TIMESTAMP | same |
| `hours_worked` | number(10,2) | stg_fact_time_punch.hours_worked | Passed through from the latest row. | HOURS_WORKED | same |
| `regular_hours` | number(10,2) | stg_fact_time_punch.regular_hours | Passed through from the latest row. | REGULAR_HOURS | same |
| `overtime_hours` | number(10,2) | stg_fact_time_punch.overtime_hours | Passed through from the latest row. | OVERTIME_HOURS | same |
| `break_hours` | number(10,2) | stg_fact_time_punch.break_hours | Passed through from the latest row. | BREAK_HOURS | same |
| `late_minutes` | number(10,0) | stg_fact_time_punch.late_minutes | Passed through from the latest row. | LATE_MINUTES | same |
| `left_early_minutes` | number(10,0) | stg_fact_time_punch.left_early_minutes | Passed through from the latest row. | LEFT_EARLY_MINUTES | same |
| `missed_break` | boolean | stg_fact_time_punch.missed_break | Passed through from the latest row. | MISSED_BREAK | same |
| `hourly_rate` | number(10,2) | stg_fact_time_punch.hourly_rate | Passed through from the latest row. | HOURLY_RATE | same |
| `estimated_cost` | number(10,2) | stg_fact_time_punch.estimated_cost | Passed through from the latest row. | ESTIMATED_COST | same |
| `record_created_timestamp` | timestamp_ntz | stg_fact_time_punch.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_time_punch.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_time_punch.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_time_punch.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_training_progress

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `training_progress_key` | varchar | derived | md5 of the grain (employee_id, course_id); empty parts allowed. | TRAINING_PROGRESS_KEY | was a number; now a text hash |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. | EMPLOYEE_KEY | was a number; now a text hash |
| `course_key` | varchar | derived | Hash of feed course_id finds the `dim_course` version in force at the event time; -1 when it has not arrived. | COURSE_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_training_progress.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_training_progress.is_deleted | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_training_progress.employee_id | Passed through from the latest row. |  | new |
| `course_id` | varchar | stg_fact_training_progress.course_id | Passed through from the latest row. |  | new |
| `enrolled_date_key` | number(38,0) | stg_fact_training_progress.enrolled_date_key | Passed through from the latest row. | ENROLLED_DATE_KEY | same |
| `completed_date_key` | number(38,0) | stg_fact_training_progress.completed_date_key | Passed through from the latest row. | COMPLETED_DATE_KEY | same |
| `status` | varchar(50) | stg_fact_training_progress.status | Passed through from the latest row. | STATUS | same |
| `progress_pct` | number(5,2) | stg_fact_training_progress.progress_pct | Passed through from the latest row. | PROGRESS_PCT | same |
| `time_spent_minutes` | number(10,0) | stg_fact_training_progress.time_spent_minutes | Passed through from the latest row. | TIME_SPENT_MINUTES | same |
| `score` | number(5,2) | stg_fact_training_progress.score | Passed through from the latest row. | SCORE | same |
| `passed` | boolean | stg_fact_training_progress.passed | Passed through from the latest row. | PASSED | same |
| `certificate_earned` | boolean | stg_fact_training_progress.certificate_earned | Passed through from the latest row. | CERTIFICATE_EARNED | same |
| `certificate_url` | varchar(500) | stg_fact_training_progress.certificate_url | Passed through from the latest row. | CERTIFICATE_URL | same |
| `expires_date` | date | stg_fact_training_progress.expires_date | Passed through from the latest row. | EXPIRES_DATE | same |
| `record_created_timestamp` | timestamp_ntz | stg_fact_training_progress.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_training_progress.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_training_progress.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_training_progress.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
