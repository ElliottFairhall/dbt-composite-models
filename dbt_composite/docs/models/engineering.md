# Engineering models

Last updated: 2026-12-23 · commit 28d0a157d

12 models. Back to the [index](index.md).

### dim_engineer

SCD Type 2 dimension for engineering team members. Tracks TEAM_NAME, ROLE, and IS_ACTIVE changes over time. Natural key: ENGINEER_ID + SOURCE_SYSTEM. EMPLOYEE_KEY links to REFERENCE_DATA.DIM_EMPLOYEE where HR linkage exists. dbt composite model: Type 2 dimension; key engineer_key is a hash of the business key (engineer_id, source_system); feed INTEGRATED_DB.ENGINEERING.stg_dim_engineer.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.ENGINEERING.stg_dim_engineer` |
| Key | `engineer_key`, a hash of the business key |
| Business key | `engineer_id`, `source_system` |
| History table | `ods_engineer` |
| Durable key | `engineer_durable_key`, the same for every version |
| Joined from | `fact_issue`, `fact_pull_request` |
| Joins to | `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `engineer_key`, `engineer_id`, `source_system`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `engineer_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `engineer_id` | varchar | business key |
| `source_system` | varchar(100) | business key |
| `login` | varchar(100) |  |
| `employee_id` | varchar |  |
| `display_name` | varchar(255) |  |
| `email` | varchar(255) |  |
| `team_name` | varchar(100) |  |
| `role` | varchar(50) |  |
| `is_active` | boolean |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### dim_repository

SCD Type 1 dimension for engineering repositories. Natural key: REPO_ID + SOURCE_SYSTEM. Current state only — history not required for repository metadata. dbt composite model: Type 1 dimension; key repo_key is a hash of the business key (repo_id, source_system); feed INTEGRATED_DB.ENGINEERING.stg_dim_repository.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ENGINEERING.stg_dim_repository` |
| Key | `repo_key`, a hash of the business key |
| Business key | `repo_id`, `source_system` |
| Reports reading it | `vw_engineering_team_scorecard` |
| Joined from | `dim_service`, `fact_build_run`, `fact_deployment`, `fact_issue`, `fact_pull_request` |

Derived columns: `is_active`.

Quality rules (warnings, from `meta.dq`): must be filled: `repo_key`, `repo_id`, `source_system`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `repo_key` | derived | added by the model |
| `is_active` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `repo_id` | varchar | business key |
| `source_system` | varchar(100) | business key |
| `repo_name` | varchar(255) |  |
| `team_name` | varchar(100) |  |
| `primary_language` | varchar(50) |  |
| `visibility` | varchar(20) |  |
| `default_branch` | varchar(100) |  |
| `is_archived` | boolean |  |
| `created_date` | date |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### dim_service

Service dimension: one row per version of each service, with an unknown member.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.ENGINEERING.stg_dim_service` |
| Key | `service_key`, a hash of the business key |
| Business key | `service_id` |
| History table | `ods_service` |
| Durable key | `service_durable_key`, the same for every version |
| Reports reading it | `dt_service_incidents_monthly` |
| Joined from | `fact_incident` |
| Joins to | `dim_employee`, `dim_repository` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `repo_key` | `dim_repository` | repo_id, source_system | domain `engineering` |
| `owner_key` | `dim_employee` | owner_employee_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `service_key`, `service_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `service_key` | derived | added by the model |
| `repo_key` | derived | added by the model |
| `owner_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `service_id` | varchar | business key |
| `service_name` | varchar(255) |  |
| `team_name` | varchar(255) |  |
| `service_tier` | varchar(50) |  |
| `repo_id` | varchar |  |
| `owner_employee_id` | varchar |  |
| `is_active` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_build_run

One row per run of a build and test pipeline.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ENGINEERING.stg_fact_build_run` |
| Key | `build_run_key`, a hash of the grain |
| Grain | `build_run_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_build_health_monthly` |
| Joins to | `dim_repository` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `repo_key` | `dim_repository` | repo_id, source_system | domain `engineering` |

Derived columns: `run_started_at_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `build_run_key`, `build_run_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `build_run_key` | derived | added by the model |
| `repo_key` | derived | added by the model |
| `run_started_at_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `build_run_id` | varchar | business key |
| `repo_id` | varchar |  |
| `branch_name` | varchar(255) |  |
| `run_started_at` | timestamp_ntz |  |
| `run_completed_at` | timestamp_ntz |  |
| `build_result` | varchar(50) |  |
| `test_count` | number(9,0) |  |
| `failed_test_count` | number(9,0) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_deployment

Mutable fact for deployments. Natural key: DEPLOYMENT_ID + SOURCE_SYSTEM. IS_PRODUCTION and IS_SUCCESS computed at load time for efficient DORA metric queries. dbt composite model: Fact; key deployment_key is a hash of the grain (deployment_id, source_system); feed INTEGRATED_DB.ENGINEERING.stg_fact_deployment.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ENGINEERING.stg_fact_deployment` |
| Key | `deployment_key`, a hash of the grain |
| Grain | `deployment_id`, `source_system` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_dora_metrics_monthly`, `dt_dora_metrics_weekly`, `dt_engineering_velocity_daily`, `vw_engineering_team_scorecard` |
| Joins to | `dim_repository` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `repo_key` | `dim_repository` | repo_id, source_system | domain `engineering` |

Derived columns: `deployed_date_key`, `is_production`, `is_success`.

Quality rules (warnings, from `meta.dq`): must be filled: `deployment_key`, `deployment_id`, `source_system`; zero or more: `deploy_duration_seconds`; not in the future: `deployed_at`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `deployment_key` | derived | added by the model |
| `repo_key` | derived | added by the model |
| `deployed_date_key` | derived | added by the model |
| `is_production` | derived | added by the model |
| `is_success` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `deployment_id` | varchar | business key |
| `source_system` | varchar(100) | business key |
| `repo_id` | varchar |  |
| `environment` | varchar(50) |  |
| `deployed_at` | timestamp_ntz |  |
| `completed_at` | timestamp_ntz |  |
| `deployed_by` | varchar(100) |  |
| `status` | varchar(20) |  |
| `rollback_flag` | boolean |  |
| `commit_sha` | varchar(40) |  |
| `deploy_duration_seconds` | number(10,0) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### fact_incident

One row per operational incident on a service.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ENGINEERING.stg_fact_incident` |
| Key | `incident_key`, a hash of the grain |
| Grain | `incident_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_service_incidents_monthly` |
| Joins to | `dim_service` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `service_key` | `dim_service` | service_id | version in force at event time; domain `engineering` |

Derived columns: `detected_at_key`, `resolved_at_key`, `minutes_to_acknowledge`, `minutes_to_resolve`.

Quality rules (warnings, from `meta.dq`): must be filled: `incident_key`, `incident_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `incident_key` | derived | added by the model |
| `service_key` | derived | added by the model |
| `detected_at_key` | derived | added by the model |
| `resolved_at_key` | derived | added by the model |
| `minutes_to_acknowledge` | derived | added by the model |
| `minutes_to_resolve` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `incident_id` | varchar | business key |
| `service_id` | varchar |  |
| `incident_title` | varchar(255) |  |
| `severity` | varchar(50) |  |
| `incident_status` | varchar(50) |  |
| `detected_at` | timestamp_ntz |  |
| `acknowledged_at` | timestamp_ntz |  |
| `resolved_at` | timestamp_ntz |  |
| `is_customer_facing` | boolean |  |
| `resolution_target_minutes` | number(9,0) |  |
| `root_cause_category` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_issue

Accumulating snapshot fact for engineering work items. Natural key: ISSUE_ID + SOURCE_SYSTEM. Upsert on each ISSUE update — STATUS, RESOLVED_AT, UPDATED_AT, ASSIGNEE_KEY, CYCLE_TIME_DAYS all update. Boolean flags pre-computed for DORA/sprint queries. dbt composite model: Fact; key issue_key is a hash of the grain (issue_id, source_system); feed INTEGRATED_DB.ENGINEERING.stg_fact_issue.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ENGINEERING.stg_fact_issue` |
| Key | `issue_key`, a hash of the grain |
| Grain | `issue_id`, `source_system` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_dora_metrics_monthly`, `dt_dora_metrics_weekly`, `dt_incident_metrics_monthly`, `dt_jira_delivery_daily`, `dt_sprint_velocity`, `vw_engineering_team_scorecard` |
| Joins to | `dim_engineer`, `dim_repository` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `repo_key` | `dim_repository` | repo_id, source_system | domain `engineering` |
| `assignee_key` | `dim_engineer` | assignee_id, source_system | version in force at event time; domain `engineering` |

Derived columns: `created_date_key`, `resolved_date_key`, `cycle_time_days`, `is_bug`, `is_incident`, `is_resolved`, `issue_key_display`.

Quality rules (warnings, from `meta.dq`): must be filled: `issue_key`, `issue_id`, `source_system`; `created_at` not after `resolved_at`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `issue_key` | derived | added by the model |
| `repo_key` | derived | added by the model |
| `assignee_key` | derived | added by the model |
| `created_date_key` | derived | added by the model |
| `resolved_date_key` | derived | added by the model |
| `cycle_time_days` | derived | added by the model |
| `is_bug` | derived | added by the model |
| `is_incident` | derived | added by the model |
| `is_resolved` | derived | added by the model |
| `issue_key_display` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `issue_id` | varchar | business key |
| `source_system` | varchar(100) | business key |
| `repo_id` | varchar |  |
| `sprint_id` | varchar |  |
| `sprint_name` | varchar(255) |  |
| `issue_type` | varchar(50) |  |
| `status` | varchar(50) |  |
| `priority` | varchar(20) |  |
| `assignee_id` | varchar |  |
| `story_points` | number(5,0) |  |
| `created_at` | timestamp_ntz |  |
| `updated_at` | timestamp_ntz |  |
| `resolved_at` | timestamp_ntz |  |
| `incident_severity` | varchar(5) |  |
| `labels` | variant |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### fact_pull_request

Mutable fact for pull requests. Natural key: PR_ID + SOURCE_SYSTEM. Upsert pattern — lifecycle timestamps and review counts update as PR progresses. CYCLE_TIME_HOURS and TIME_TO_FIRST_REVIEW_HOURS computed at load time. dbt composite model: Fact; key pr_key is a hash of the grain (pr_id, source_system); feed INTEGRATED_DB.ENGINEERING.stg_fact_pull_request.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ENGINEERING.stg_fact_pull_request` |
| Key | `pr_key`, a hash of the grain |
| Grain | `pr_id`, `source_system` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_dora_metrics_monthly`, `dt_dora_metrics_weekly`, `dt_engineering_velocity_daily`, `vw_engineering_team_scorecard` |
| Joins to | `dim_engineer`, `dim_repository` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `repo_key` | `dim_repository` | repo_id, source_system | domain `engineering` |
| `author_key` | `dim_engineer` | author_id, source_system | version in force at event time; domain `engineering` |

Derived columns: `created_date_key`, `merged_date_key`, `cycle_time_hours`, `time_to_first_review_hours`.

Quality rules (warnings, from `meta.dq`): must be filled: `pr_key`, `pr_id`, `source_system`; zero or more: `review_count`, `commit_count`; `created_at` not after `merged_at`; `created_at` not after `closed_at`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `pr_key` | derived | added by the model |
| `repo_key` | derived | added by the model |
| `author_key` | derived | added by the model |
| `created_date_key` | derived | added by the model |
| `merged_date_key` | derived | added by the model |
| `cycle_time_hours` | derived | added by the model |
| `time_to_first_review_hours` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `pr_id` | varchar | business key |
| `source_system` | varchar(100) | business key |
| `repo_id` | varchar |  |
| `author_id` | varchar |  |
| `title` | varchar(1000) |  |
| `status` | varchar(20) |  |
| `base_branch` | varchar(100) |  |
| `created_at` | timestamp_ntz |  |
| `first_review_at` | timestamp_ntz |  |
| `merged_at` | timestamp_ntz |  |
| `closed_at` | timestamp_ntz |  |
| `review_count` | number(6,0) |  |
| `commit_count` | number(6,0) |  |
| `files_changed` | number(6,0) |  |
| `lines_added` | number(10,0) |  |
| `lines_removed` | number(10,0) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### ods_engineer

History of the engineer: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_engineer.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_engineer` |

### ods_service

History of the service: every version of each record, kept by the SCD2 materialisation.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_service` |

### stg_engineer

Staging view of engineer: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.ENGINEERING.stg_dim_engineer` |
| Business key | `engineer_id`, `source_system` |
| Left out of history | `load_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `engineer_id` | varchar | business key |
| `source_system` | varchar(100) | business key |
| `login` | varchar(100) |  |
| `employee_id` | varchar |  |
| `display_name` | varchar(255) |  |
| `email` | varchar(255) |  |
| `team_name` | varchar(100) |  |
| `role` | varchar(50) |  |
| `is_active` | boolean |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### stg_service

Cleaned feed of the service, with the key and change hash the history table needs.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.ENGINEERING.stg_dim_service` |
| Business key | `service_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `service_id` | varchar | business key |
| `service_name` | varchar(255) |  |
| `team_name` | varchar(255) |  |
| `service_tier` | varchar(50) |  |
| `repo_id` | varchar |  |
| `owner_employee_id` | varchar |  |
| `is_active` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>
