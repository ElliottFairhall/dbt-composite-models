# Recruiting data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_candidate

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `candidate_key` | varchar | key | Surrogate key — system-generated Text hash in the composite models; -1 when unknown. | must be filled |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `candidate_id` | varchar | business key | Natural key from ATS platform | must be filled |
| `first_name` | varchar(100) | attribute | Candidate first name — apply masking policy for non-HR roles |  |
| `last_name` | varchar(100) | attribute | Candidate last name — apply masking policy for non-HR roles |  |
| `email` | varchar(255) | attribute | Primary contact email — apply masking policy for non-HR roles |  |
| `location` | varchar(100) | attribute | Candidate current location or city |  |
| `years_experience` | number(4,1) | attribute | Total years of professional experience |  |
| `highest_education` | varchar(50) | attribute | Highest education level |  |
| `source_channel` | varchar(100) | attribute | How candidate entered pipeline: referral \| job_board \| linkedin \| career_page \| agency \| event |  |
| `source_system` | varchar(100) | business key | Origin platform identifier | must be filled |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
| `stg_loaded_at` | timestamp_ntz | attribute | When the row reached staging; picks the latest row of each candidate. |  |

## dim_job_opening

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `job_key` | varchar | key | Surrogate key — system-generated Text hash in the composite models; -1 when unknown. | must be filled |
| `is_open` | expression | calculated | Pre-computed: TRUE if STATUS = open |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `job_id` | varchar | business key | Natural key from ATS platform | must be filled |
| `job_title` | varchar(255) | attribute | Job title as posted |  |
| `department` | varchar(100) | attribute | Hiring department |  |
| `team_name` | varchar(100) | attribute | Specific team within department |  |
| `location` | varchar(100) | attribute | Job location or Remote |  |
| `employment_type` | varchar(30) | attribute | Employment type: full_time \| part_time \| contract \| intern |  |
| `seniority_level` | varchar(30) | attribute | Level: intern \| junior \| mid \| senior \| staff \| principal \| lead \| manager \| director \| vp \| exec |  |
| `status` | varchar(20) | attribute | Requisition status: open \| on_hold \| filled \| closed \| cancelled |  |
| `opened_date` | date | attribute | Date requisition was approved and opened |  |
| `filled_date` | date | attribute | Date requisition was filled (NULL if still open) |  |
| `closed_date` | date | attribute | Date requisition was closed or cancelled |  |
| `target_salary_min` | number(12,2) | attribute | Minimum of target salary band |  |
| `target_salary_max` | number(12,2) | attribute | Maximum of target salary band |  |
| `salary_currency` | varchar(3) | attribute | ISO 4217 currency code |  |
| `headcount_target` | number(4,0) | attribute | Number of hires planned for this requisition |  |
| `is_backfill` | boolean | attribute | TRUE if replacing a departing employee |  |
| `source_system` | varchar(100) | business key | Origin platform identifier | must be filled |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
| `stg_loaded_at` | timestamp_ntz | attribute | When the row reached staging; picks the latest row of each job opening. |  |

## fact_application

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `application_key` | varchar | key | Surrogate key — system-generated Text hash in the composite models; -1 when unknown. | must be filled |
| `job_key` | varchar | link | FK → RECRUITING.DIM_JOB_OPENING (-1 = unresolved) Text hash in the composite models; -1 when unknown. |  |
| `candidate_key` | varchar | link | FK → RECRUITING.DIM_CANDIDATE (-1 = unresolved) Text hash in the composite models; -1 when unknown. |  |
| `applied_date_key` | integer | date key | FK → REFERENCE_DATA.DIM_DATE (application submitted date) |  |
| `hired_date_key` | integer | date key | FK → REFERENCE_DATA.DIM_DATE (hire date, NULL until hired) |  |
| `days_to_first_screen` | expression | calculated | Days from APPLIED_AT to SCREENED_AT (pre-computed) |  |
| `days_to_hire` | expression | calculated | Days from APPLIED_AT to HIRED_AT — time-to-hire metric (pre-computed) |  |
| `days_to_offer` | expression | calculated | Days from APPLIED_AT to OFFER_AT (pre-computed) |  |
| `is_active` | expression | calculated | Pre-computed: TRUE if CURRENT_STAGE NOT IN (hired, rejected, withdrawn) |  |
| `is_hired` | expression | calculated | Pre-computed: TRUE if HIRED_AT IS NOT NULL |  |
| `is_rejected` | expression | calculated | Pre-computed: TRUE if REJECTED_AT IS NOT NULL |  |
| `is_withdrawn` | expression | calculated | Pre-computed: TRUE if WITHDRAWN_AT IS NOT NULL |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `application_id` | varchar | business key | Natural key from ATS platform | must be filled |
| `job_id` | varchar | link source | Source job ID for deduplication and debugging |  |
| `candidate_id` | varchar | link source | Source candidate ID for deduplication and debugging |  |
| `current_stage` | varchar(50) | attribute | Current pipeline stage |  |
| `applied_at` | timestamp_ntz | attribute | UTC timestamp application was submitted | not in the future; not after screened_at; not after hired_at; not after offer_at |
| `screened_at` | timestamp_ntz | attribute | UTC timestamp resume screen completed | not before applied_at |
| `phone_interview_at` | timestamp_ntz | attribute | UTC timestamp first phone interview completed |  |
| `technical_at` | timestamp_ntz | attribute | UTC timestamp technical assessment completed |  |
| `onsite_at` | timestamp_ntz | attribute | UTC timestamp onsite interview completed |  |
| `offer_at` | timestamp_ntz | attribute | UTC timestamp offer extended | not before applied_at |
| `hired_at` | timestamp_ntz | attribute | UTC timestamp candidate accepted and hired | not before applied_at |
| `rejected_at` | timestamp_ntz | attribute | UTC timestamp application rejected |  |
| `withdrawn_at` | timestamp_ntz | attribute | UTC timestamp candidate withdrew |  |
| `rejection_reason` | varchar(100) | attribute | Reason for rejection |  |
| `offer_salary` | number(12,2) | attribute | Offered salary amount (NULL until offer stage) |  |
| `offer_currency` | varchar(3) | attribute | ISO 4217 currency code |  |
| `recruiter_id` | varchar | attribute | ID of assigned recruiter |  |
| `hiring_manager_id` | varchar | attribute | ID of hiring manager |  |
| `source_system` | varchar(100) | business key | Origin platform identifier | must be filled |
| `batch_id` | varchar | load metadata | Ingestion batch identifier |  |
| `stg_loaded_at` | timestamp_ntz | attribute | When the row reached staging; picks the latest row of each application. |  |

## fact_interview

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `interview_key` | varchar | key | Surrogate key — system-generated Text hash in the composite models; -1 when unknown. | must be filled |
| `application_key` | varchar | link | FK → RECRUITING.FACT_APPLICATION (-1 = unresolved) Text hash in the composite models; -1 when unknown. |  |
| `candidate_key` | varchar | link | FK → RECRUITING.DIM_CANDIDATE (-1 = unresolved) Text hash in the composite models; -1 when unknown. |  |
| `job_key` | varchar | link | FK → RECRUITING.DIM_JOB_OPENING (-1 = unresolved) Text hash in the composite models; -1 when unknown. |  |
| `scheduled_date_key` | integer | date key | FK → REFERENCE_DATA.DIM_DATE (interview scheduled date) |  |
| `is_completed` | expression | calculated | Pre-computed: TRUE if STATUS = completed |  |
| `is_no_show` | expression | calculated | Pre-computed: TRUE if STATUS = no_show |  |
| `is_positive_recommendation` | expression | calculated | Pre-computed: TRUE if RECOMMENDATION IN (strong_yes, yes) |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `interview_id` | varchar | business key | Natural key from ATS platform | must be filled |
| `application_id` | varchar | link source | Source application ID for deduplication and debugging |  |
| `candidate_id` | varchar | link source | Business identifier of the candidate; used to find `candidate_key`. |  |
| `job_id` | varchar | link source | Business identifier of the job opening; used to find `job_key`. |  |
| `interview_type` | varchar(50) | attribute | Type: phone_screen \| technical \| behavioural \| onsite \| panel \| take_home |  |
| `interview_round` | number(2,0) | attribute | Interview sequence number within application |  |
| `scheduled_at` | timestamp_ntz | attribute | UTC timestamp when interview was scheduled to occur | not after completed_at |
| `completed_at` | timestamp_ntz | attribute | UTC timestamp when interview concluded | not before scheduled_at |
| `duration_minutes` | number(4,0) | attribute | Actual duration of the interview in minutes | zero or more |
| `interviewer_id` | varchar | attribute | ID of the interviewer |  |
| `scorecard_submitted` | boolean | attribute | TRUE if interviewer submitted a scorecard |  |
| `overall_score` | number(2,0) | attribute | Interviewer overall score 1–4 |  |
| `recommendation` | varchar(20) | attribute | Outcome recommendation: strong_yes \| yes \| no \| strong_no \| hold |  |
| `status` | varchar(20) | attribute | Interview status: scheduled \| completed \| cancelled \| no_show |  |
| `source_system` | varchar(100) | business key | Origin platform identifier | must be filled |
| `batch_id` | varchar | load metadata | Ingestion batch identifier |  |
| `stg_loaded_at` | timestamp_ntz | attribute | When the row reached staging; picks the latest row of each interview. |  |
