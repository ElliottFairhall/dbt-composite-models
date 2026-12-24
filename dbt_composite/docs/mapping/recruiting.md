# Recruiting source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_candidate

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `candidate_key` | varchar | derived | md5 of the business key (candidate_id, source_system); -1 when any part is null. | CANDIDATE_KEY | was a number; now a text hash |
| `is_deleted` | boolean | stg_dim_candidate.is_deleted | Passed through from the latest row. |  | new |
| `candidate_id` | varchar | stg_dim_candidate.candidate_id | Passed through from the latest row. | CANDIDATE_ID | type was varchar(100) |
| `first_name` | varchar(100) | stg_dim_candidate.first_name | Passed through from the latest row. | FIRST_NAME | same |
| `last_name` | varchar(100) | stg_dim_candidate.last_name | Passed through from the latest row. | LAST_NAME | same |
| `email` | varchar(255) | stg_dim_candidate.email | Passed through from the latest row. | EMAIL | same |
| `location` | varchar(100) | stg_dim_candidate.location | Passed through from the latest row. | LOCATION | same |
| `years_experience` | number(4,1) | stg_dim_candidate.years_experience | Passed through from the latest row. | YEARS_EXPERIENCE | same |
| `highest_education` | varchar(50) | stg_dim_candidate.highest_education | Passed through from the latest row. | HIGHEST_EDUCATION | same |
| `source_channel` | varchar(100) | stg_dim_candidate.source_channel | Passed through from the latest row. | SOURCE_CHANNEL | same |
| `source_system` | varchar(100) | stg_dim_candidate.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_candidate.batch_id | Passed through from the latest row. |  | staging only |
| `stg_loaded_at` | timestamp_ntz | stg_dim_candidate.stg_loaded_at | Passed through from the latest row. |  | new |

## dim_job_opening

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `job_key` | varchar | derived | md5 of the business key (job_id, source_system); -1 when any part is null. | JOB_KEY | was a number; now a text hash |
| `is_open` | expression | derived | (c.status = 'open') | IS_OPEN | type was boolean |
| `is_deleted` | boolean | stg_dim_job_opening.is_deleted | Passed through from the latest row. |  | new |
| `job_id` | varchar | stg_dim_job_opening.job_id | Passed through from the latest row. | JOB_ID | type was varchar(100) |
| `job_title` | varchar(255) | stg_dim_job_opening.job_title | Passed through from the latest row. | JOB_TITLE | same |
| `department` | varchar(100) | stg_dim_job_opening.department | Passed through from the latest row. | DEPARTMENT | same |
| `team_name` | varchar(100) | stg_dim_job_opening.team_name | Passed through from the latest row. | TEAM_NAME | same |
| `location` | varchar(100) | stg_dim_job_opening.location | Passed through from the latest row. | LOCATION | same |
| `employment_type` | varchar(30) | stg_dim_job_opening.employment_type | Passed through from the latest row. | EMPLOYMENT_TYPE | same |
| `seniority_level` | varchar(30) | stg_dim_job_opening.seniority_level | Passed through from the latest row. | SENIORITY_LEVEL | same |
| `status` | varchar(20) | stg_dim_job_opening.status | Passed through from the latest row. | STATUS | same |
| `opened_date` | date | stg_dim_job_opening.opened_date | Passed through from the latest row. | OPENED_DATE | same |
| `filled_date` | date | stg_dim_job_opening.filled_date | Passed through from the latest row. | FILLED_DATE | same |
| `closed_date` | date | stg_dim_job_opening.closed_date | Passed through from the latest row. | CLOSED_DATE | same |
| `target_salary_min` | number(12,2) | stg_dim_job_opening.target_salary_min | Passed through from the latest row. | TARGET_SALARY_MIN | same |
| `target_salary_max` | number(12,2) | stg_dim_job_opening.target_salary_max | Passed through from the latest row. | TARGET_SALARY_MAX | same |
| `salary_currency` | varchar(3) | stg_dim_job_opening.salary_currency | Passed through from the latest row. | SALARY_CURRENCY | same |
| `headcount_target` | number(4,0) | stg_dim_job_opening.headcount_target | Passed through from the latest row. | HEADCOUNT_TARGET | same |
| `is_backfill` | boolean | stg_dim_job_opening.is_backfill | Passed through from the latest row. | IS_BACKFILL | same |
| `source_system` | varchar(100) | stg_dim_job_opening.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_job_opening.batch_id | Passed through from the latest row. |  | staging only |
| `stg_loaded_at` | timestamp_ntz | stg_dim_job_opening.stg_loaded_at | Passed through from the latest row. |  | new |

## fact_application

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `application_key` | varchar | derived | md5 of the grain (application_id, source_system); empty parts allowed. | APPLICATION_KEY | was a number; now a text hash |
| `job_key` | varchar | derived | Hash of feed job_id, source_system matches `dim_job_opening.job_key`; -1 when it has not arrived. | JOB_KEY | was a number; now a text hash |
| `candidate_key` | varchar | derived | Hash of feed candidate_id, source_system matches `dim_candidate.candidate_key`; -1 when it has not arrived. | CANDIDATE_KEY | was a number; now a text hash |
| `applied_date_key` | integer | derived | YYYYMMDD of feed applied_at. | APPLIED_DATE_KEY | type was number(38,0) |
| `hired_date_key` | integer | derived | YYYYMMDD of feed hired_at. | HIRED_DATE_KEY | type was number(38,0) |
| `days_to_first_screen` | expression | derived | See the model SQL. | DAYS_TO_FIRST_SCREEN | type was number(6,0) |
| `days_to_hire` | expression | derived | See the model SQL. | DAYS_TO_HIRE | type was number(6,0) |
| `days_to_offer` | expression | derived | See the model SQL. | DAYS_TO_OFFER | type was number(6,0) |
| `is_active` | expression | derived | See the model SQL. | IS_ACTIVE | type was boolean |
| `is_hired` | expression | derived | See the model SQL. | IS_HIRED | type was boolean |
| `is_rejected` | expression | derived | See the model SQL. | IS_REJECTED | type was boolean |
| `is_withdrawn` | expression | derived | See the model SQL. | IS_WITHDRAWN | type was boolean |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `is_deleted` | boolean | stg_fact_application.is_deleted | Passed through from the latest row. |  | new |
| `application_id` | varchar | stg_fact_application.application_id | Passed through from the latest row. | APPLICATION_ID | type was varchar(100) |
| `job_id` | varchar | stg_fact_application.job_id | Passed through from the latest row. | JOB_ID | type was varchar(100) |
| `candidate_id` | varchar | stg_fact_application.candidate_id | Passed through from the latest row. | CANDIDATE_ID | type was varchar(100) |
| `current_stage` | varchar(50) | stg_fact_application.current_stage | Passed through from the latest row. | CURRENT_STAGE | same |
| `applied_at` | timestamp_ntz | stg_fact_application.applied_at | Passed through from the latest row. | APPLIED_AT | same |
| `screened_at` | timestamp_ntz | stg_fact_application.screened_at | Passed through from the latest row. | SCREENED_AT | same |
| `phone_interview_at` | timestamp_ntz | stg_fact_application.phone_interview_at | Passed through from the latest row. | PHONE_INTERVIEW_AT | same |
| `technical_at` | timestamp_ntz | stg_fact_application.technical_at | Passed through from the latest row. | TECHNICAL_AT | same |
| `onsite_at` | timestamp_ntz | stg_fact_application.onsite_at | Passed through from the latest row. | ONSITE_AT | same |
| `offer_at` | timestamp_ntz | stg_fact_application.offer_at | Passed through from the latest row. | OFFER_AT | same |
| `hired_at` | timestamp_ntz | stg_fact_application.hired_at | Passed through from the latest row. | HIRED_AT | same |
| `rejected_at` | timestamp_ntz | stg_fact_application.rejected_at | Passed through from the latest row. | REJECTED_AT | same |
| `withdrawn_at` | timestamp_ntz | stg_fact_application.withdrawn_at | Passed through from the latest row. | WITHDRAWN_AT | same |
| `rejection_reason` | varchar(100) | stg_fact_application.rejection_reason | Passed through from the latest row. | REJECTION_REASON | same |
| `offer_salary` | number(12,2) | stg_fact_application.offer_salary | Passed through from the latest row. | OFFER_SALARY | same |
| `offer_currency` | varchar(3) | stg_fact_application.offer_currency | Passed through from the latest row. | OFFER_CURRENCY | same |
| `recruiter_id` | varchar | stg_fact_application.recruiter_id | Passed through from the latest row. | RECRUITER_ID | type was varchar(100) |
| `hiring_manager_id` | varchar | stg_fact_application.hiring_manager_id | Passed through from the latest row. | HIRING_MANAGER_ID | type was varchar(100) |
| `source_system` | varchar(100) | stg_fact_application.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_application.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
| `stg_loaded_at` | timestamp_ntz | stg_fact_application.stg_loaded_at | Passed through from the latest row. |  | new |

## fact_interview

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `interview_key` | varchar | derived | md5 of the grain (interview_id, source_system); empty parts allowed. | INTERVIEW_KEY | was a number; now a text hash |
| `application_key` | varchar | derived | Hash of feed application_id, source_system matches `fact_application.application_key`; -1 when it has not arrived. | APPLICATION_KEY | was a number; now a text hash |
| `candidate_key` | varchar | derived | Hash of feed candidate_id, source_system matches `dim_candidate.candidate_key`; -1 when it has not arrived. | CANDIDATE_KEY | was a number; now a text hash |
| `job_key` | varchar | derived | Hash of feed job_id, source_system matches `dim_job_opening.job_key`; -1 when it has not arrived. | JOB_KEY | was a number; now a text hash |
| `scheduled_date_key` | integer | derived | YYYYMMDD of feed scheduled_at. | SCHEDULED_DATE_KEY | type was number(38,0) |
| `is_completed` | expression | derived | (f.status = 'completed') | IS_COMPLETED | type was boolean |
| `is_no_show` | expression | derived | (f.status = 'no_show') | IS_NO_SHOW | type was boolean |
| `is_positive_recommendation` | expression | derived | (f.recommendation in ('strong_yes', 'yes')) | IS_POSITIVE_RECOMMENDATION | type was boolean |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `is_deleted` | boolean | stg_fact_interview.is_deleted | Passed through from the latest row. |  | new |
| `interview_id` | varchar | stg_fact_interview.interview_id | Passed through from the latest row. | INTERVIEW_ID | type was varchar(100) |
| `application_id` | varchar | stg_fact_interview.application_id | Passed through from the latest row. | APPLICATION_ID | type was varchar(100) |
| `candidate_id` | varchar | stg_fact_interview.candidate_id | Passed through from the latest row. |  | new |
| `job_id` | varchar | stg_fact_interview.job_id | Passed through from the latest row. |  | new |
| `interview_type` | varchar(50) | stg_fact_interview.interview_type | Passed through from the latest row. | INTERVIEW_TYPE | same |
| `interview_round` | number(2,0) | stg_fact_interview.interview_round | Passed through from the latest row. | INTERVIEW_ROUND | same |
| `scheduled_at` | timestamp_ntz | stg_fact_interview.scheduled_at | Passed through from the latest row. | SCHEDULED_AT | same |
| `completed_at` | timestamp_ntz | stg_fact_interview.completed_at | Passed through from the latest row. | COMPLETED_AT | same |
| `duration_minutes` | number(4,0) | stg_fact_interview.duration_minutes | Passed through from the latest row. | DURATION_MINUTES | same |
| `interviewer_id` | varchar | stg_fact_interview.interviewer_id | Passed through from the latest row. | INTERVIEWER_ID | type was varchar(100) |
| `scorecard_submitted` | boolean | stg_fact_interview.scorecard_submitted | Passed through from the latest row. | SCORECARD_SUBMITTED | same |
| `overall_score` | number(2,0) | stg_fact_interview.overall_score | Passed through from the latest row. | OVERALL_SCORE | same |
| `recommendation` | varchar(20) | stg_fact_interview.recommendation | Passed through from the latest row. | RECOMMENDATION | same |
| `status` | varchar(20) | stg_fact_interview.status | Passed through from the latest row. | STATUS | same |
| `source_system` | varchar(100) | stg_fact_interview.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_interview.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
| `stg_loaded_at` | timestamp_ntz | stg_fact_interview.stg_loaded_at | Passed through from the latest row. |  | new |
