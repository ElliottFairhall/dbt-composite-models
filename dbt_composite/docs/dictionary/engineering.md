# Engineering data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_engineer

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `engineer_key` | varchar | key | Surrogate key — system-generated Text hash in the composite models; -1 when unknown. | must be filled |
| `engineer_durable_key` | varchar | durable key | The same for every version of one engineer. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | TRUE if this is the active version |  |
| `effective_from_date` | date | version | Date from which this version is valid |  |
| `effective_to_date` | date | version | Date until which this version is valid (NULL = current) |  |
| `md5_hash` | varchar | version | MD5 of SCD2-tracked attributes: TEAM_NAME, ROLE, IS_ACTIVE |  |
| `employee_key` | varchar | link | FK → REFERENCE_DATA.DIM_EMPLOYEE (-1 = not linked) Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `engineer_id` | varchar | business key | Natural key from source platform | must be filled |
| `source_system` | varchar(100) | business key | Origin platform identifier (e.g. github, gitlab) | must be filled |
| `login` | varchar(100) | attribute | Platform username / handle |  |
| `employee_id` | varchar | link source | HR system employee ID where linkage exists |  |
| `display_name` | varchar(255) | attribute | Full display name at time of SCD2 snapshot |  |
| `email` | varchar(255) | attribute | Primary email address |  |
| `team_name` | varchar(100) | attribute | Team assignment at time of SCD2 snapshot |  |
| `role` | varchar(50) | attribute | Engineering role at time of snapshot |  |
| `is_active` | boolean | attribute | FALSE if engineer has left the team |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Timestamp this row was last written by SP_LOAD |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_repository

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `repo_key` | varchar | key | Surrogate key — system-generated Text hash in the composite models; -1 when unknown. | must be filled |
| `is_active` | expression | calculated | FALSE if repository is archived or deleted |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `repo_id` | varchar | business key | Natural key from source platform | must be filled |
| `source_system` | varchar(100) | business key | Origin platform identifier (e.g. github, gitlab) | must be filled |
| `repo_name` | varchar(255) | attribute | Repository name |  |
| `team_name` | varchar(100) | attribute | Engineering team that owns the repository |  |
| `primary_language` | varchar(50) | attribute | Primary programming language |  |
| `visibility` | varchar(20) | attribute | Visibility: public \| private \| internal |  |
| `default_branch` | varchar(100) | attribute | Default branch name |  |
| `is_archived` | boolean | attribute | TRUE if repository is archived |  |
| `created_date` | date | attribute | Date repository was created |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Timestamp this row was last written by SP_LOAD |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_service

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `service_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `service_durable_key` | varchar | durable key | The same for every version of one service. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True on the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `repo_key` | varchar | link | FK to DIM_REPOSITORY; -1 when unknown. |  |
| `owner_key` | varchar | link | FK to DIM_EMPLOYEE; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `service_id` | varchar | business key | Business identifier; part of the key of the service. | must be filled |
| `service_name` | varchar(255) | attribute | TODO: describe |  |
| `team_name` | varchar(255) | attribute | TODO: describe |  |
| `service_tier` | varchar(50) | attribute | TODO: describe |  |
| `repo_id` | varchar | link source | Business identifier of the repository; used to find `repo_key`. |  |
| `owner_employee_id` | varchar | link source | Business identifier of the employee; used to find `owner_key`. |  |
| `is_active` | boolean | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | link source | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_build_run

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `build_run_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `repo_key` | varchar | link | FK to DIM_REPOSITORY; -1 when unknown. |  |
| `run_started_at_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `build_run_id` | varchar | business key | Business identifier; part of the key of the build run. | must be filled |
| `repo_id` | varchar | link source | Business identifier of the repository; used to find `repo_key`. |  |
| `branch_name` | varchar(255) | attribute | TODO: describe |  |
| `run_started_at` | timestamp_ntz | attribute | TODO: describe |  |
| `run_completed_at` | timestamp_ntz | attribute | TODO: describe |  |
| `build_result` | varchar(50) | attribute | TODO: describe |  |
| `test_count` | number(9,0) | attribute | TODO: describe |  |
| `failed_test_count` | number(9,0) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | link source | Business identifier of the repository; used to find `repo_key`. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_deployment

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `deployment_key` | varchar | key | Surrogate key — system-generated Text hash in the composite models; -1 when unknown. | must be filled |
| `repo_key` | varchar | link | FK → ENGINEERING.DIM_REPOSITORY (-1 = unresolved) Text hash in the composite models; -1 when unknown. |  |
| `deployed_date_key` | integer | date key | FK → REFERENCE_DATA.DIM_DATE (deployment date) |  |
| `is_production` | expression | calculated | TRUE if ENVIRONMENT = production — pre-computed for DORA filtering |  |
| `is_success` | expression | calculated | TRUE if STATUS = success — pre-computed for DORA change failure rate |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `deployment_id` | varchar | business key | Natural key from source platform | must be filled |
| `source_system` | varchar(100) | business key | Origin platform identifier | must be filled |
| `repo_id` | varchar | link source | Business identifier of the repository; used to find `repo_key`. |  |
| `environment` | varchar(50) | attribute | Target environment: production \| staging \| development \| preview |  |
| `deployed_at` | timestamp_ntz | attribute | UTC timestamp of deployment start | not in the future |
| `completed_at` | timestamp_ntz | attribute | UTC timestamp of deployment completion |  |
| `deployed_by` | varchar(100) | attribute | Engineer ID or automation actor |  |
| `status` | varchar(20) | attribute | Outcome: success \| failure \| in_progress \| queued \| cancelled |  |
| `rollback_flag` | boolean | attribute | TRUE if this was a rollback deployment |  |
| `commit_sha` | varchar(40) | attribute | Git commit SHA deployed |  |
| `deploy_duration_seconds` | number(10,0) | attribute | Total deployment duration in seconds | zero or more |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `batch_id` | varchar | load metadata | Ingestion batch identifier |  |

## fact_incident

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `incident_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `service_key` | varchar | link | FK to DIM_SERVICE; -1 when unknown. |  |
| `detected_at_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `resolved_at_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `minutes_to_acknowledge` | expression | calculated | Minutes from detection to acknowledgement. |  |
| `minutes_to_resolve` | expression | calculated | Minutes from detection to resolution; empty while open. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `incident_id` | varchar | business key | Business identifier; part of the key of the incident. | must be filled |
| `service_id` | varchar | link source | Business identifier of the service; used to find `service_key`. |  |
| `incident_title` | varchar(255) | attribute | TODO: describe |  |
| `severity` | varchar(50) | attribute | TODO: describe |  |
| `incident_status` | varchar(50) | attribute | TODO: describe |  |
| `detected_at` | timestamp_ntz | attribute | TODO: describe |  |
| `acknowledged_at` | timestamp_ntz | attribute | TODO: describe |  |
| `resolved_at` | timestamp_ntz | attribute | TODO: describe |  |
| `is_customer_facing` | boolean | attribute | TODO: describe |  |
| `resolution_target_minutes` | number(9,0) | attribute | TODO: describe |  |
| `root_cause_category` | varchar(100) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_issue

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `issue_key` | varchar | key | Surrogate key — system-generated Text hash in the composite models; -1 when unknown. | must be filled |
| `repo_key` | varchar | link | FK → ENGINEERING.DIM_REPOSITORY (-1 = project-level or unresolved) Text hash in the composite models; -1 when unknown. |  |
| `assignee_key` | varchar | link | FK → ENGINEERING.DIM_ENGINEER (-1 = unassigned or unresolved) Text hash in the composite models; -1 when unknown. |  |
| `created_date_key` | integer | date key | FK → REFERENCE_DATA.DIM_DATE (issue created date) |  |
| `resolved_date_key` | integer | date key | FK → REFERENCE_DATA.DIM_DATE (resolved date, -1 = open) |  |
| `cycle_time_days` | expression | calculated | Calendar days from created to resolved (NULL if open) |  |
| `is_bug` | expression | calculated | TRUE if ISSUE_TYPE = bug |  |
| `is_incident` | expression | calculated | TRUE if ISSUE_TYPE = incident |  |
| `is_resolved` | expression | calculated | TRUE if RESOLVED_AT is not NULL |  |
| `issue_key_display` | expression | calculated | Human-readable key (e.g. ENG-1234) |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `issue_id` | varchar | business key | Natural key from source platform | must be filled |
| `source_system` | varchar(100) | business key | Origin platform identifier | must be filled |
| `repo_id` | varchar | link source | Business identifier of the repository; used to find `repo_key`. |  |
| `sprint_id` | varchar | attribute | Sprint or iteration identifier |  |
| `sprint_name` | varchar(255) | attribute | Sprint display name |  |
| `issue_type` | varchar(50) | attribute | Type: story \| bug \| task \| epic \| incident \| sub_task |  |
| `status` | varchar(50) | attribute | Current workflow status |  |
| `priority` | varchar(20) | attribute | Priority: critical \| high \| medium \| low |  |
| `assignee_id` | varchar | link source | Business identifier of the engineer; used to find `assignee_key`. |  |
| `story_points` | number(5,0) | attribute | Story point estimate |  |
| `created_at` | timestamp_ntz | attribute | UTC timestamp issue was created | not after resolved_at |
| `updated_at` | timestamp_ntz | attribute | UTC timestamp issue was last updated |  |
| `resolved_at` | timestamp_ntz | attribute | UTC timestamp issue was resolved (NULL if open) | not before created_at |
| `incident_severity` | varchar(5) | attribute | P1 \| P2 \| P3 \| P4 (NULL if not an incident) |  |
| `labels` | variant | attribute | Array of label/tag strings as JSON |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `batch_id` | varchar | load metadata | Ingestion batch identifier |  |

## fact_pull_request

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `pr_key` | varchar | key | Surrogate key — system-generated Text hash in the composite models; -1 when unknown. | must be filled |
| `repo_key` | varchar | link | FK → ENGINEERING.DIM_REPOSITORY (-1 = unresolved) Text hash in the composite models; -1 when unknown. |  |
| `author_key` | varchar | link | FK → ENGINEERING.DIM_ENGINEER (-1 = unresolved) Text hash in the composite models; -1 when unknown. |  |
| `created_date_key` | integer | date key | FK → REFERENCE_DATA.DIM_DATE (PR open date) |  |
| `merged_date_key` | integer | date key | FK → REFERENCE_DATA.DIM_DATE (merge date, -1 = not merged) |  |
| `cycle_time_hours` | expression | calculated | Hours from PR open to merge (NULL if not merged) |  |
| `time_to_first_review_hours` | expression | calculated | Hours from PR open to first review comment |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `pr_id` | varchar | business key | Natural key from source platform | must be filled |
| `source_system` | varchar(100) | business key | Origin platform identifier | must be filled |
| `repo_id` | varchar | link source | Business identifier of the repository; used to find `repo_key`. |  |
| `author_id` | varchar | link source | Business identifier of the engineer; used to find `author_key`. |  |
| `title` | varchar(1000) | attribute | Title given to the pull request by its author. |  |
| `status` | varchar(20) | attribute | Status: open \| closed \| merged |  |
| `base_branch` | varchar(100) | attribute | Target branch |  |
| `created_at` | timestamp_ntz | attribute | UTC timestamp PR was opened | not after merged_at; not after closed_at |
| `first_review_at` | timestamp_ntz | attribute | UTC timestamp of first review |  |
| `merged_at` | timestamp_ntz | attribute | UTC timestamp PR was merged | not before created_at |
| `closed_at` | timestamp_ntz | attribute | UTC timestamp PR was closed without merge | not before created_at |
| `review_count` | number(6,0) | attribute | Number of review comments | zero or more |
| `commit_count` | number(6,0) | attribute | Number of commits | zero or more |
| `files_changed` | number(6,0) | attribute | Number of files changed |  |
| `lines_added` | number(10,0) | attribute | Lines of code added |  |
| `lines_removed` | number(10,0) | attribute | Lines of code removed |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `batch_id` | varchar | load metadata | Ingestion batch identifier |  |
