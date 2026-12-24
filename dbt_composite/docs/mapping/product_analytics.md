# Product analytics source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_experiment

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `experiment_key` | varchar | derived | md5 of the business key (experiment_id, source_system); -1 when any part is null. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_experiment.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_experiment.is_deleted | Passed through from the latest row. |  | new |
| `experiment_id` | varchar | stg_dim_experiment.experiment_id | Passed through from the latest row. |  | new |
| `experiment_name` | varchar(255) | stg_dim_experiment.experiment_name | Passed through from the latest row. |  | new |
| `hypothesis` | varchar | stg_dim_experiment.hypothesis | Passed through from the latest row. |  | new |
| `primary_metric` | varchar(255) | stg_dim_experiment.primary_metric | Passed through from the latest row. |  | new |
| `experiment_type` | varchar(50) | stg_dim_experiment.experiment_type | Passed through from the latest row. |  | new |
| `status` | varchar(50) | stg_dim_experiment.status | Passed through from the latest row. |  | new |
| `start_timestamp` | timestamp_ntz | stg_dim_experiment.start_timestamp | Passed through from the latest row. |  | new |
| `end_timestamp` | timestamp_ntz | stg_dim_experiment.end_timestamp | Passed through from the latest row. |  | new |
| `traffic_allocation_pct` | number(5,2) | stg_dim_experiment.traffic_allocation_pct | Passed through from the latest row. |  | new |
| `winning_variant` | varchar(100) | stg_dim_experiment.winning_variant | Passed through from the latest row. |  | new |
| `owner_name` | varchar(255) | stg_dim_experiment.owner_name | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_experiment.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_experiment.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_dim_experiment.source_system | Passed through from the latest row. |  | new |
| `batch_id` | varchar | stg_dim_experiment.batch_id | Passed through from the latest row. |  | staging only |

## dim_feature

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `feature_key` | varchar | derived | md5 of the business key (event_type_id, source_system); -1 when any part is null. | FEATURE_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_event_type.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_event_type.is_deleted | Passed through from the latest row. |  | new |
| `event_type_id` | varchar(100) | stg_dim_event_type.event_type_id | Passed through from the latest row. | EVENT_TYPE_ID | same |
| `source_system` | varchar(100) | stg_dim_event_type.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `event_name` | varchar(255) | stg_dim_event_type.event_name | Passed through from the latest row. | EVENT_NAME | same |
| `feature_category` | varchar(100) | stg_dim_event_type.feature_category | Passed through from the latest row. | FEATURE_CATEGORY | same |
| `display_name` | varchar(255) | stg_dim_event_type.display_name | Passed through from the latest row. | DISPLAY_NAME | same |
| `is_active` | boolean | stg_dim_event_type.is_active | Passed through from the latest row. | IS_ACTIVE | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_event_type.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `batch_id` | number(38,0) | stg_dim_event_type.batch_id | Passed through from the latest row. |  | staging only |

## dim_product_user

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `user_key` | varchar | derived | md5 of the version's row key and its valid_from. | USER_KEY | was a number; now a text hash |
| `user_durable_key` | varchar | derived | md5 of the business key (user_id, source_system). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` current version; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_product_user.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_product_user.is_deleted | Passed through from the version's history row. |  | new |
| `user_id` | varchar | stg_dim_product_user.user_id | Passed through from the version's history row. | USER_ID | type was varchar(100) |
| `source_system` | varchar(100) | stg_dim_product_user.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `customer_id` | varchar | stg_dim_product_user.customer_id | Passed through from the version's history row. | CUSTOMER_ID | type was varchar(100) |
| `platform` | varchar(30) | stg_dim_product_user.platform | Passed through from the version's history row. | PLATFORM | same |
| `country` | varchar(2) | stg_dim_product_user.country | Passed through from the version's history row. | COUNTRY | same |
| `plan_tier` | varchar(50) | stg_dim_product_user.plan_tier | Passed through from the version's history row. | PLAN_TIER | same |
| `is_paying` | boolean | stg_dim_product_user.is_paying | Passed through from the version's history row. | IS_PAYING | same |
| `created_date` | date | stg_dim_product_user.created_date | Passed through from the version's history row. | CREATED_DATE | same |
| `last_seen_date` | date | stg_dim_product_user.last_seen_date | Passed through from the version's history row. | LAST_SEEN_DATE | same |
| `user_properties` | variant | stg_dim_product_user.user_properties | Passed through from the version's history row. | USER_PROPERTIES | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_product_user.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `batch_id` | varchar | stg_dim_product_user.batch_id | Passed through from the version's history row. |  | staging only |

## fact_experiment_assignment

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `experiment_assignment_key` | varchar | derived | md5 of the grain (experiment_id, user_id, source_system); empty parts allowed. |  | new |
| `experiment_key` | varchar | derived | Hash of feed experiment_id, source_system matches `dim_experiment.experiment_key`; -1 when it has not arrived. |  | new |
| `user_key` | varchar | derived | Hash of feed user_id, source_system finds the `dim_product_user` version in force at the event time; -1 when it has not arrived. |  | new |
| `assigned_date_key` | integer | derived | YYYYMMDD of feed assigned_timestamp. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_experiment_assignment.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_experiment_assignment.is_deleted | Passed through from the latest row. |  | new |
| `experiment_id` | varchar | stg_fact_experiment_assignment.experiment_id | Passed through from the latest row. |  | new |
| `user_id` | varchar | stg_fact_experiment_assignment.user_id | Passed through from the latest row. |  | new |
| `variant_name` | varchar(100) | stg_fact_experiment_assignment.variant_name | Passed through from the latest row. |  | new |
| `is_control` | boolean | stg_fact_experiment_assignment.is_control | Passed through from the latest row. |  | new |
| `assigned_timestamp` | timestamp_ntz | stg_fact_experiment_assignment.assigned_timestamp | Passed through from the latest row. |  | new |
| `first_exposure_timestamp` | timestamp_ntz | stg_fact_experiment_assignment.first_exposure_timestamp | Passed through from the latest row. |  | new |
| `exposure_count` | number(9,0) | stg_fact_experiment_assignment.exposure_count | Passed through from the latest row. |  | new |
| `is_converted` | boolean | stg_fact_experiment_assignment.is_converted | Passed through from the latest row. |  | new |
| `conversion_timestamp` | timestamp_ntz | stg_fact_experiment_assignment.conversion_timestamp | Passed through from the latest row. |  | new |
| `conversion_value` | number(18,2) | stg_fact_experiment_assignment.conversion_value | Passed through from the latest row. |  | new |
| `platform` | varchar(50) | stg_fact_experiment_assignment.platform | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_experiment_assignment.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_experiment_assignment.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_experiment_assignment.source_system | Passed through from the latest row. |  | new |
| `batch_id` | varchar | stg_fact_experiment_assignment.batch_id | Passed through from the latest row. |  | staging only |

## fact_experiment_result

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `experiment_result_key` |  | model SQL | See the model SQL. |  | new |
| `value_per_user` |  | model SQL | See the model SQL. |  | new |
| `relative_uplift` |  | model SQL | See the model SQL. |  | new |
| `is_significant_95` |  | model SQL | See the model SQL. |  | new |

## fact_user_event

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `event_key` | varchar | derived | md5 of the grain (event_id, source_system); empty parts allowed. | EVENT_KEY | was a number; now a text hash |
| `user_key` | varchar | derived | Hash of feed user_id, source_system finds the `dim_product_user` version in force at the event time; -1 when it has not arrived. | USER_KEY | was a number; now a text hash |
| `session_key` | varchar | derived | Hash of feed session_id, source_system matches `fact_user_session.session_key`; -1 when it has not arrived. | SESSION_KEY | was a number; now a text hash |
| `feature_key` | varchar | derived | Join `dim_feature` on event_name = feed event_type, source_system = feed source_system; -1 when no row matches. | FEATURE_KEY | was a number; now a text hash |
| `date_key` | integer | derived | YYYYMMDD of feed event_timestamp. | DATE_KEY | type was number(38,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_user_event.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_user_event.is_deleted | Passed through from the latest row. |  | new |
| `event_id` | varchar | stg_fact_user_event.event_id | Passed through from the latest row. | EVENT_ID | type was varchar(100) |
| `source_system` | varchar(100) | stg_fact_user_event.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `user_id` | varchar | stg_fact_user_event.user_id | Passed through from the latest row. | USER_ID | type was varchar(100) |
| `session_id` | varchar | stg_fact_user_event.session_id | Passed through from the latest row. |  | new |
| `event_type` | varchar(100) | stg_fact_user_event.event_type | Passed through from the latest row. | EVENT_TYPE | same |
| `event_timestamp` | timestamp_ntz | stg_fact_user_event.event_timestamp | Passed through from the latest row. | EVENT_TIMESTAMP | same |
| `platform` | varchar(30) | stg_fact_user_event.platform | Passed through from the latest row. | PLATFORM | same |
| `app_version` | varchar(20) | stg_fact_user_event.app_version | Passed through from the latest row. | APP_VERSION | same |
| `event_properties` | variant | stg_fact_user_event.event_properties | Passed through from the latest row. | EVENT_PROPERTIES | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_user_event.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_user_event.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_user_session

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `session_key` | varchar | derived | md5 of the grain (session_id, source_system); empty parts allowed. | SESSION_KEY | was a number; now a text hash |
| `user_key` | varchar | derived | Hash of feed user_id, source_system finds the `dim_product_user` version in force at the event time; -1 when it has not arrived. | USER_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_user_session.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_user_session.is_deleted | Passed through from the latest row. |  | new |
| `session_id` | varchar | stg_fact_user_session.session_id | Passed through from the latest row. | SESSION_ID | type was varchar(100) |
| `source_system` | varchar(100) | stg_fact_user_session.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `user_id` | varchar | stg_fact_user_session.user_id | Passed through from the latest row. | USER_ID | type was varchar(100) |
| `session_start` | timestamp_ntz | stg_fact_user_session.session_start | Passed through from the latest row. | SESSION_START | same |
| `session_end` | timestamp_ntz | stg_fact_user_session.session_end | Passed through from the latest row. | SESSION_END | same |
| `duration_seconds` | number(10,0) | stg_fact_user_session.duration_seconds | Passed through from the latest row. | DURATION_SECONDS | same |
| `event_count` | number(10,0) | stg_fact_user_session.event_count | Passed through from the latest row. | EVENT_COUNT | same |
| `platform` | varchar(30) | stg_fact_user_session.platform | Passed through from the latest row. | PLATFORM | same |
| `entry_screen` | varchar(255) | stg_fact_user_session.entry_screen | Passed through from the latest row. | ENTRY_SCREEN | same |
| `exit_screen` | varchar(255) | stg_fact_user_session.exit_screen | Passed through from the latest row. | EXIT_SCREEN | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_user_session.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_user_session.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
