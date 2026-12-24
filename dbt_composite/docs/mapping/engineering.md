# Engineering source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_engineer

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `engineer_key` | varchar | derived | md5 of the version's row key and its valid_from. | ENGINEER_KEY | was a number; now a text hash |
| `engineer_durable_key` | varchar | derived | md5 of the business key (engineer_id, source_system). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` current version; -1 when it has not arrived. | EMPLOYEE_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_engineer.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_engineer.is_deleted | Passed through from the version's history row. |  | new |
| `engineer_id` | varchar | stg_dim_engineer.engineer_id | Passed through from the version's history row. | ENGINEER_ID | type was varchar(100) |
| `source_system` | varchar(100) | stg_dim_engineer.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `login` | varchar(100) | stg_dim_engineer.login | Passed through from the version's history row. | LOGIN | same |
| `employee_id` | varchar | stg_dim_engineer.employee_id | Passed through from the version's history row. | EMPLOYEE_ID | type was varchar(100) |
| `display_name` | varchar(255) | stg_dim_engineer.display_name | Passed through from the version's history row. | DISPLAY_NAME | same |
| `email` | varchar(255) | stg_dim_engineer.email | Passed through from the version's history row. | EMAIL | same |
| `team_name` | varchar(100) | stg_dim_engineer.team_name | Passed through from the version's history row. | TEAM_NAME | same |
| `role` | varchar(50) | stg_dim_engineer.role | Passed through from the version's history row. | ROLE | same |
| `is_active` | boolean | stg_dim_engineer.is_active | Passed through from the version's history row. | IS_ACTIVE | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_engineer.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `batch_id` | varchar | stg_dim_engineer.batch_id | Passed through from the version's history row. |  | staging only |

## dim_repository

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `repo_key` | varchar | derived | md5 of the business key (repo_id, source_system); -1 when any part is null. | REPO_KEY | was a number; now a text hash |
| `is_active` | expression | derived | (not c.is_archived) | IS_ACTIVE | type was boolean |
| `load_timestamp` | timestamp_ntz | stg_dim_repository.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_repository.is_deleted | Passed through from the latest row. |  | new |
| `repo_id` | varchar | stg_dim_repository.repo_id | Passed through from the latest row. | REPO_ID | type was varchar(100) |
| `source_system` | varchar(100) | stg_dim_repository.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `repo_name` | varchar(255) | stg_dim_repository.repo_name | Passed through from the latest row. | REPO_NAME | same |
| `team_name` | varchar(100) | stg_dim_repository.team_name | Passed through from the latest row. | TEAM_NAME | same |
| `primary_language` | varchar(50) | stg_dim_repository.primary_language | Passed through from the latest row. | PRIMARY_LANGUAGE | same |
| `visibility` | varchar(20) | stg_dim_repository.visibility | Passed through from the latest row. | VISIBILITY | same |
| `default_branch` | varchar(100) | stg_dim_repository.default_branch | Passed through from the latest row. | DEFAULT_BRANCH | same |
| `is_archived` | boolean | stg_dim_repository.is_archived | Passed through from the latest row. | IS_ARCHIVED | same |
| `created_date` | date | stg_dim_repository.created_date | Passed through from the latest row. | CREATED_DATE | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_repository.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `batch_id` | varchar | stg_dim_repository.batch_id | Passed through from the latest row. |  | staging only |

## dim_service

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `service_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `service_durable_key` | varchar | derived | md5 of the business key (service_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `repo_key` | varchar | derived | Hash of feed repo_id, source_system matches `dim_repository.repo_key`; -1 when it has not arrived. |  | new |
| `owner_key` | varchar | derived | Hash of feed owner_employee_id finds the `dim_employee` current version; -1 when it has not arrived. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_service.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_service.is_deleted | Passed through from the version's history row. |  | new |
| `service_id` | varchar | stg_dim_service.service_id | Passed through from the version's history row. |  | new |
| `service_name` | varchar(255) | stg_dim_service.service_name | Passed through from the version's history row. |  | new |
| `team_name` | varchar(255) | stg_dim_service.team_name | Passed through from the version's history row. |  | new |
| `service_tier` | varchar(50) | stg_dim_service.service_tier | Passed through from the version's history row. |  | new |
| `repo_id` | varchar | stg_dim_service.repo_id | Passed through from the version's history row. |  | new |
| `owner_employee_id` | varchar | stg_dim_service.owner_employee_id | Passed through from the version's history row. |  | new |
| `is_active` | boolean | stg_dim_service.is_active | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_service.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_service.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(50) | stg_dim_service.source_system | Passed through from the version's history row. |  | new |
| `batch_id` | varchar | stg_dim_service.batch_id | Passed through from the version's history row. |  | staging only |

## fact_build_run

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `build_run_key` | varchar | derived | md5 of the grain (build_run_id); empty parts allowed. |  | new |
| `repo_key` | varchar | derived | Hash of feed repo_id, source_system matches `dim_repository.repo_key`; -1 when it has not arrived. |  | new |
| `run_started_at_key` | integer | derived | YYYYMMDD of feed run_started_at. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_build_run.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_build_run.is_deleted | Passed through from the latest row. |  | new |
| `build_run_id` | varchar | stg_fact_build_run.build_run_id | Passed through from the latest row. |  | new |
| `repo_id` | varchar | stg_fact_build_run.repo_id | Passed through from the latest row. |  | new |
| `branch_name` | varchar(255) | stg_fact_build_run.branch_name | Passed through from the latest row. |  | new |
| `run_started_at` | timestamp_ntz | stg_fact_build_run.run_started_at | Passed through from the latest row. |  | new |
| `run_completed_at` | timestamp_ntz | stg_fact_build_run.run_completed_at | Passed through from the latest row. |  | new |
| `build_result` | varchar(50) | stg_fact_build_run.build_result | Passed through from the latest row. |  | new |
| `test_count` | number(9,0) | stg_fact_build_run.test_count | Passed through from the latest row. |  | new |
| `failed_test_count` | number(9,0) | stg_fact_build_run.failed_test_count | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_build_run.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_build_run.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_build_run.source_system | Passed through from the latest row. |  | new |
| `batch_id` | varchar | stg_fact_build_run.batch_id | Passed through from the latest row. |  | staging only |

## fact_deployment

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `deployment_key` | varchar | derived | md5 of the grain (deployment_id, source_system); empty parts allowed. | DEPLOYMENT_KEY | was a number; now a text hash |
| `repo_key` | varchar | derived | Hash of feed repo_id, source_system matches `dim_repository.repo_key`; -1 when it has not arrived. | REPO_KEY | was a number; now a text hash |
| `deployed_date_key` | integer | derived | YYYYMMDD of feed deployed_at. | DEPLOYED_DATE_KEY | type was number(38,0) |
| `is_production` | expression | derived | (f.environment = 'production') | IS_PRODUCTION | type was boolean |
| `is_success` | expression | derived | (f.status = 'success') | IS_SUCCESS | type was boolean |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_deployment.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_deployment.is_deleted | Passed through from the latest row. |  | new |
| `deployment_id` | varchar | stg_fact_deployment.deployment_id | Passed through from the latest row. | DEPLOYMENT_ID | type was varchar(100) |
| `source_system` | varchar(100) | stg_fact_deployment.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `repo_id` | varchar | stg_fact_deployment.repo_id | Passed through from the latest row. |  | new |
| `environment` | varchar(50) | stg_fact_deployment.environment | Passed through from the latest row. | ENVIRONMENT | same |
| `deployed_at` | timestamp_ntz | stg_fact_deployment.deployed_at | Passed through from the latest row. | DEPLOYED_AT | same |
| `completed_at` | timestamp_ntz | stg_fact_deployment.completed_at | Passed through from the latest row. | COMPLETED_AT | same |
| `deployed_by` | varchar(100) | stg_fact_deployment.deployed_by | Passed through from the latest row. | DEPLOYED_BY | same |
| `status` | varchar(20) | stg_fact_deployment.status | Passed through from the latest row. | STATUS | same |
| `rollback_flag` | boolean | stg_fact_deployment.rollback_flag | Passed through from the latest row. | ROLLBACK_FLAG | same |
| `commit_sha` | varchar(40) | stg_fact_deployment.commit_sha | Passed through from the latest row. | COMMIT_SHA | same |
| `deploy_duration_seconds` | number(10,0) | stg_fact_deployment.deploy_duration_seconds | Passed through from the latest row. | DEPLOY_DURATION_SECONDS | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_deployment.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_deployment.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_incident

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `incident_key` | varchar | derived | md5 of the grain (incident_id); empty parts allowed. |  | new |
| `service_key` | varchar | derived | Hash of feed service_id finds the `dim_service` version in force at the event time; -1 when it has not arrived. |  | new |
| `detected_at_key` | integer | derived | YYYYMMDD of feed detected_at. |  | new |
| `resolved_at_key` | integer | derived | YYYYMMDD of feed resolved_at. |  | new |
| `minutes_to_acknowledge` | expression | derived | datediff('minute', f.detected_at, f.acknowledged_at) |  | new |
| `minutes_to_resolve` | expression | derived | datediff('minute', f.detected_at, f.resolved_at) |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_incident.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_incident.is_deleted | Passed through from the latest row. |  | new |
| `incident_id` | varchar | stg_fact_incident.incident_id | Passed through from the latest row. |  | new |
| `service_id` | varchar | stg_fact_incident.service_id | Passed through from the latest row. |  | new |
| `incident_title` | varchar(255) | stg_fact_incident.incident_title | Passed through from the latest row. |  | new |
| `severity` | varchar(50) | stg_fact_incident.severity | Passed through from the latest row. |  | new |
| `incident_status` | varchar(50) | stg_fact_incident.incident_status | Passed through from the latest row. |  | new |
| `detected_at` | timestamp_ntz | stg_fact_incident.detected_at | Passed through from the latest row. |  | new |
| `acknowledged_at` | timestamp_ntz | stg_fact_incident.acknowledged_at | Passed through from the latest row. |  | new |
| `resolved_at` | timestamp_ntz | stg_fact_incident.resolved_at | Passed through from the latest row. |  | new |
| `is_customer_facing` | boolean | stg_fact_incident.is_customer_facing | Passed through from the latest row. |  | new |
| `resolution_target_minutes` | number(9,0) | stg_fact_incident.resolution_target_minutes | Passed through from the latest row. |  | new |
| `root_cause_category` | varchar(100) | stg_fact_incident.root_cause_category | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_incident.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_incident.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_incident.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_incident.batch_id | Passed through from the latest row. |  | staging only |

## fact_issue

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `issue_key` | varchar | derived | md5 of the grain (issue_id, source_system); empty parts allowed. | ISSUE_KEY | was a number; now a text hash |
| `repo_key` | varchar | derived | Hash of feed repo_id, source_system matches `dim_repository.repo_key`; -1 when it has not arrived. | REPO_KEY | was a number; now a text hash |
| `assignee_key` | varchar | derived | Hash of feed assignee_id, source_system finds the `dim_engineer` version in force at the event time; -1 when it has not arrived. | ASSIGNEE_KEY | was a number; now a text hash |
| `created_date_key` | integer | derived | YYYYMMDD of feed created_at. | CREATED_DATE_KEY | type was number(38,0) |
| `resolved_date_key` | integer | derived | YYYYMMDD of feed resolved_at. | RESOLVED_DATE_KEY | type was number(38,0) |
| `cycle_time_days` | expression | derived | See the model SQL. | CYCLE_TIME_DAYS | type was number(10,2) |
| `is_bug` | expression | derived | See the model SQL. | IS_BUG | type was boolean |
| `is_incident` | expression | derived | See the model SQL. | IS_INCIDENT | type was boolean |
| `is_resolved` | expression | derived | See the model SQL. | IS_RESOLVED | type was boolean |
| `issue_key_display` | expression | derived | See the model SQL. | ISSUE_KEY_DISPLAY | type was varchar(50) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_issue.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_issue.is_deleted | Passed through from the latest row. |  | new |
| `issue_id` | varchar | stg_fact_issue.issue_id | Passed through from the latest row. | ISSUE_ID | type was varchar(100) |
| `source_system` | varchar(100) | stg_fact_issue.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `repo_id` | varchar | stg_fact_issue.repo_id | Passed through from the latest row. |  | new |
| `sprint_id` | varchar | stg_fact_issue.sprint_id | Passed through from the latest row. | SPRINT_ID | type was varchar(100) |
| `sprint_name` | varchar(255) | stg_fact_issue.sprint_name | Passed through from the latest row. | SPRINT_NAME | same |
| `issue_type` | varchar(50) | stg_fact_issue.issue_type | Passed through from the latest row. | ISSUE_TYPE | same |
| `status` | varchar(50) | stg_fact_issue.status | Passed through from the latest row. | STATUS | same |
| `priority` | varchar(20) | stg_fact_issue.priority | Passed through from the latest row. | PRIORITY | same |
| `assignee_id` | varchar | stg_fact_issue.assignee_id | Passed through from the latest row. |  | new |
| `story_points` | number(5,0) | stg_fact_issue.story_points | Passed through from the latest row. | STORY_POINTS | same |
| `created_at` | timestamp_ntz | stg_fact_issue.created_at | Passed through from the latest row. | CREATED_AT | same |
| `updated_at` | timestamp_ntz | stg_fact_issue.updated_at | Passed through from the latest row. | UPDATED_AT | same |
| `resolved_at` | timestamp_ntz | stg_fact_issue.resolved_at | Passed through from the latest row. | RESOLVED_AT | same |
| `incident_severity` | varchar(5) | stg_fact_issue.incident_severity | Passed through from the latest row. | INCIDENT_SEVERITY | same |
| `labels` | variant | stg_fact_issue.labels | Passed through from the latest row. | LABELS | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_issue.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_issue.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_pull_request

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `pr_key` | varchar | derived | md5 of the grain (pr_id, source_system); empty parts allowed. | PR_KEY | was a number; now a text hash |
| `repo_key` | varchar | derived | Hash of feed repo_id, source_system matches `dim_repository.repo_key`; -1 when it has not arrived. | REPO_KEY | was a number; now a text hash |
| `author_key` | varchar | derived | Hash of feed author_id, source_system finds the `dim_engineer` version in force at the event time; -1 when it has not arrived. | AUTHOR_KEY | was a number; now a text hash |
| `created_date_key` | integer | derived | YYYYMMDD of feed created_at. | CREATED_DATE_KEY | type was number(38,0) |
| `merged_date_key` | integer | derived | YYYYMMDD of feed merged_at. | MERGED_DATE_KEY | type was number(38,0) |
| `cycle_time_hours` | expression | derived | See the model SQL. | CYCLE_TIME_HOURS | type was number(10,2) |
| `time_to_first_review_hours` | expression | derived | See the model SQL. | TIME_TO_FIRST_REVIEW_HOURS | type was number(10,2) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_pull_request.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_pull_request.is_deleted | Passed through from the latest row. |  | new |
| `pr_id` | varchar | stg_fact_pull_request.pr_id | Passed through from the latest row. | PR_ID | type was varchar(100) |
| `source_system` | varchar(100) | stg_fact_pull_request.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `repo_id` | varchar | stg_fact_pull_request.repo_id | Passed through from the latest row. |  | new |
| `author_id` | varchar | stg_fact_pull_request.author_id | Passed through from the latest row. |  | new |
| `title` | varchar(1000) | stg_fact_pull_request.title | Passed through from the latest row. |  | new |
| `status` | varchar(20) | stg_fact_pull_request.status | Passed through from the latest row. | STATUS | same |
| `base_branch` | varchar(100) | stg_fact_pull_request.base_branch | Passed through from the latest row. | BASE_BRANCH | same |
| `created_at` | timestamp_ntz | stg_fact_pull_request.created_at | Passed through from the latest row. | CREATED_AT | same |
| `first_review_at` | timestamp_ntz | stg_fact_pull_request.first_review_at | Passed through from the latest row. | FIRST_REVIEW_AT | same |
| `merged_at` | timestamp_ntz | stg_fact_pull_request.merged_at | Passed through from the latest row. | MERGED_AT | same |
| `closed_at` | timestamp_ntz | stg_fact_pull_request.closed_at | Passed through from the latest row. | CLOSED_AT | same |
| `review_count` | number(6,0) | stg_fact_pull_request.review_count | Passed through from the latest row. | REVIEW_COUNT | same |
| `commit_count` | number(6,0) | stg_fact_pull_request.commit_count | Passed through from the latest row. | COMMIT_COUNT | same |
| `files_changed` | number(6,0) | stg_fact_pull_request.files_changed | Passed through from the latest row. | FILES_CHANGED | same |
| `lines_added` | number(10,0) | stg_fact_pull_request.lines_added | Passed through from the latest row. | LINES_ADDED | same |
| `lines_removed` | number(10,0) | stg_fact_pull_request.lines_removed | Passed through from the latest row. | LINES_REMOVED | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_pull_request.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_pull_request.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
