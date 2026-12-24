# Recruiting models

Last updated: 2026-12-23 · commit 28d0a157d

4 models. Back to the [index](index.md).

### dim_candidate

SCD Type 1 dimension for candidate profiles. Natural key: CANDIDATE_ID + SOURCE_SYSTEM. No history — current state only. PII columns (FIRST_NAME, LAST_NAME, EMAIL) should have masking policies applied for non-HR roles. dbt composite model: Type 1 dimension; key candidate_key is a hash of the business key (candidate_id, source_system); feed INTEGRATED_DB.RECRUITING.stg_dim_candidate.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.RECRUITING.stg_dim_candidate` |
| Key | `candidate_key`, a hash of the business key |
| Business key | `candidate_id`, `source_system` |
| Joined from | `fact_application`, `fact_interview` |

Quality rules (warnings, from `meta.dq`): must be filled: `candidate_key`, `candidate_id`, `source_system`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `candidate_key` | derived | added by the model |
| `is_deleted` | boolean |  |
| `candidate_id` | varchar | business key |
| `first_name` | varchar(100) |  |
| `last_name` | varchar(100) |  |
| `email` | varchar(255) |  |
| `location` | varchar(100) |  |
| `years_experience` | number(4,1) |  |
| `highest_education` | varchar(50) |  |
| `source_channel` | varchar(100) |  |
| `source_system` | varchar(100) | business key |
| `batch_id` | varchar |  |
| `stg_loaded_at` | timestamp_ntz |  |

</details>

### dim_job_opening

SCD Type 1 dimension for job requisitions and openings. Natural key: JOB_ID + SOURCE_SYSTEM. No history — current state only. IS_OPEN pre-computed for efficient pipeline dashboards. dbt composite model: Type 1 dimension; key job_key is a hash of the business key (job_id, source_system); feed INTEGRATED_DB.RECRUITING.stg_dim_job_opening.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.RECRUITING.stg_dim_job_opening` |
| Key | `job_key`, a hash of the business key |
| Business key | `job_id`, `source_system` |
| Joined from | `fact_application`, `fact_interview` |

Derived columns: `is_open`.

Quality rules (warnings, from `meta.dq`): must be filled: `job_key`, `job_id`, `source_system`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `job_key` | derived | added by the model |
| `is_open` | derived | added by the model |
| `is_deleted` | boolean |  |
| `job_id` | varchar | business key |
| `job_title` | varchar(255) |  |
| `department` | varchar(100) |  |
| `team_name` | varchar(100) |  |
| `location` | varchar(100) |  |
| `employment_type` | varchar(30) |  |
| `seniority_level` | varchar(30) |  |
| `status` | varchar(20) |  |
| `opened_date` | date |  |
| `filled_date` | date |  |
| `closed_date` | date |  |
| `target_salary_min` | number(12,2) |  |
| `target_salary_max` | number(12,2) |  |
| `salary_currency` | varchar(3) |  |
| `headcount_target` | number(4,0) |  |
| `is_backfill` | boolean |  |
| `source_system` | varchar(100) | business key |
| `batch_id` | varchar |  |
| `stg_loaded_at` | timestamp_ntz |  |

</details>

### fact_application

Accumulating snapshot fact for job applications. Natural key: APPLICATION_ID + SOURCE_SYSTEM. All stage timestamps update as candidate progresses. Pre-computed flags and time metrics for efficient pipeline reporting. Grain: one row per application. dbt composite model: Fact; key application_key is a hash of the grain (application_id, source_system); feed INTEGRATED_DB.RECRUITING.stg_fact_application.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.RECRUITING.stg_fact_application` |
| Key | `application_key`, a hash of the grain |
| Grain | `application_id`, `source_system` |
| Freshness column | `stg_loaded_at` |
| Reports reading it | `dt_hiring_funnel_daily`, `dt_pipeline_health_daily`, `dt_recruiting_source_monthly`, `dt_source_channel_monthly`, `dt_time_to_hire_monthly`, `dt_time_to_hire_weekly`, `vw_recruiter_scorecard` |
| Joined from | `fact_interview` |
| Joins to | `dim_candidate`, `dim_job_opening` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `job_key` | `dim_job_opening` | job_id, source_system | domain `recruiting` |
| `candidate_key` | `dim_candidate` | candidate_id, source_system | domain `recruiting` |

Derived columns: `applied_date_key`, `hired_date_key`, `days_to_first_screen`, `days_to_hire`, `days_to_offer`, `is_active`, `is_hired`, `is_rejected`, `is_withdrawn`.

Quality rules (warnings, from `meta.dq`): must be filled: `application_key`, `application_id`, `source_system`; not in the future: `applied_at`; `applied_at` not after `screened_at`; `applied_at` not after `hired_at`; `applied_at` not after `offer_at`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `application_key` | derived | added by the model |
| `job_key` | derived | added by the model |
| `candidate_key` | derived | added by the model |
| `applied_date_key` | derived | added by the model |
| `hired_date_key` | derived | added by the model |
| `days_to_first_screen` | derived | added by the model |
| `days_to_hire` | derived | added by the model |
| `days_to_offer` | derived | added by the model |
| `is_active` | derived | added by the model |
| `is_hired` | derived | added by the model |
| `is_rejected` | derived | added by the model |
| `is_withdrawn` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `is_deleted` | boolean |  |
| `application_id` | varchar | business key |
| `job_id` | varchar |  |
| `candidate_id` | varchar |  |
| `current_stage` | varchar(50) |  |
| `applied_at` | timestamp_ntz |  |
| `screened_at` | timestamp_ntz |  |
| `phone_interview_at` | timestamp_ntz |  |
| `technical_at` | timestamp_ntz |  |
| `onsite_at` | timestamp_ntz |  |
| `offer_at` | timestamp_ntz |  |
| `hired_at` | timestamp_ntz |  |
| `rejected_at` | timestamp_ntz |  |
| `withdrawn_at` | timestamp_ntz |  |
| `rejection_reason` | varchar(100) |  |
| `offer_salary` | number(12,2) |  |
| `offer_currency` | varchar(3) |  |
| `recruiter_id` | varchar |  |
| `hiring_manager_id` | varchar |  |
| `source_system` | varchar(100) | business key |
| `batch_id` | varchar |  |
| `stg_loaded_at` | timestamp_ntz |  |

</details>

### fact_interview

Mutable upsert fact for individual interview events. Natural key: INTERVIEW_ID + SOURCE_SYSTEM. COMPLETED_AT, OVERALL_SCORE, SCORECARD_SUBMITTED, and STATUS update as scorecards are submitted. Pre-computed flags for efficient interviewer analysis. Grain: one row per interview. dbt composite model: Fact; key interview_key is a hash of the grain (interview_id, source_system); feed INTEGRATED_DB.RECRUITING.stg_fact_interview.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.RECRUITING.stg_fact_interview` |
| Key | `interview_key`, a hash of the grain |
| Grain | `interview_id`, `source_system` |
| Freshness column | `stg_loaded_at` |
| Reports reading it | `vw_recruiter_scorecard` |
| Joins to | `dim_candidate`, `dim_job_opening`, `fact_application` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `application_key` | `fact_application` | application_id, source_system | a fact, key built from its grain; domain `recruiting` |
| `candidate_key` | `dim_candidate` | candidate_id, source_system | domain `recruiting` |
| `job_key` | `dim_job_opening` | job_id, source_system | domain `recruiting` |

Derived columns: `scheduled_date_key`, `is_completed`, `is_no_show`, `is_positive_recommendation`.

Quality rules (warnings, from `meta.dq`): must be filled: `interview_key`, `interview_id`, `source_system`; zero or more: `duration_minutes`; `scheduled_at` not after `completed_at`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `interview_key` | derived | added by the model |
| `application_key` | derived | added by the model |
| `candidate_key` | derived | added by the model |
| `job_key` | derived | added by the model |
| `scheduled_date_key` | derived | added by the model |
| `is_completed` | derived | added by the model |
| `is_no_show` | derived | added by the model |
| `is_positive_recommendation` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `is_deleted` | boolean |  |
| `interview_id` | varchar | business key |
| `application_id` | varchar |  |
| `candidate_id` | varchar |  |
| `job_id` | varchar |  |
| `interview_type` | varchar(50) |  |
| `interview_round` | number(2,0) |  |
| `scheduled_at` | timestamp_ntz |  |
| `completed_at` | timestamp_ntz |  |
| `duration_minutes` | number(4,0) |  |
| `interviewer_id` | varchar |  |
| `scorecard_submitted` | boolean |  |
| `overall_score` | number(2,0) |  |
| `recommendation` | varchar(20) |  |
| `status` | varchar(20) |  |
| `source_system` | varchar(100) | business key |
| `batch_id` | varchar |  |
| `stg_loaded_at` | timestamp_ntz |  |

</details>
