# Product analytics models

Last updated: 2026-12-23 · commit 28d0a157d

9 models. Back to the [index](index.md).

### dim_experiment

Experiments (A/B and multivariate tests): hypothesis, primary metric, dates, traffic and outcome. dbt composite model: Type 1 dimension; key experiment_key is a hash of the business key (experiment_id, source_system); feed INTEGRATED_DB.PRODUCT_ANALYTICS.stg_dim_experiment.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PRODUCT_ANALYTICS.stg_dim_experiment` |
| Key | `experiment_key`, a hash of the business key |
| Business key | `experiment_id`, `source_system` |
| Joined from | `fact_experiment_assignment` |

Quality rules (warnings, from `meta.dq`): must be filled: `experiment_key`, `experiment_id`; `start_timestamp` not after `end_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `experiment_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `experiment_id` | varchar | business key |
| `experiment_name` | varchar(255) |  |
| `hypothesis` | varchar |  |
| `primary_metric` | varchar(255) |  |
| `experiment_type` | varchar(50) |  |
| `status` | varchar(50) |  |
| `start_timestamp` | timestamp_ntz |  |
| `end_timestamp` | timestamp_ntz |  |
| `traffic_allocation_pct` | number(5,2) |  |
| `winning_variant` | varchar(100) |  |
| `owner_name` | varchar(255) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) | business key |
| `batch_id` | varchar |  |

</details>

### dim_feature

SCD Type 1 dimension for product event types and feature taxonomy. Natural key: EVENT_TYPE_ID + SOURCE_SYSTEM. No history — current state only. Used by FACT_USER_EVENT for feature adoption analysis. dbt composite model: Type 1 dimension; key feature_key is a hash of the business key (event_type_id, source_system); feed INTEGRATED_DB.PRODUCT_ANALYTICS.stg_dim_event_type.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PRODUCT_ANALYTICS.stg_dim_event_type` |
| Key | `feature_key`, a hash of the business key |
| Business key | `event_type_id`, `source_system` |
| Joined from | `fact_user_event` |

Quality rules (warnings, from `meta.dq`): must be filled: `feature_key`, `event_type_id`, `source_system`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `feature_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `event_type_id` | varchar(100) | business key |
| `source_system` | varchar(100) | business key |
| `event_name` | varchar(255) |  |
| `feature_category` | varchar(100) |  |
| `display_name` | varchar(255) |  |
| `is_active` | boolean |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | number(38,0) |  |

</details>

### dim_product_user

SCD Type 2 dimension for product analytics users. Tracks changes to COUNTRY, PLAN_TIER, and IS_PAYING over time. Natural key: USER_ID + SOURCE_SYSTEM. CUSTOMER_KEY links to REFERENCE_DATA.DIM_CUSTOMER where CRM linkage exists. dbt composite model: Type 2 dimension; key user_key is a hash of the business key (user_id, source_system); feed INTEGRATED_DB.PRODUCT_ANALYTICS.stg_dim_product_user.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.PRODUCT_ANALYTICS.stg_dim_product_user` |
| Key | `user_key`, a hash of the business key |
| Business key | `user_id`, `source_system` |
| History table | `ods_product_user` |
| Durable key | `user_durable_key`, the same for every version |
| Reports reading it | `dt_feature_adoption`, `dt_feature_adoption_monthly`, `vw_user_retention_cohort` |
| Joined from | `fact_experiment_assignment`, `fact_user_event`, `fact_user_session` |
| Joins to | `dim_customer` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |

Quality rules (warnings, from `meta.dq`): must be filled: `user_key`, `user_id`, `source_system`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `user_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `user_id` | varchar | business key |
| `source_system` | varchar(100) | business key |
| `customer_id` | varchar |  |
| `platform` | varchar(30) |  |
| `country` | varchar(2) |  |
| `plan_tier` | varchar(50) |  |
| `is_paying` | boolean |  |
| `created_date` | date |  |
| `last_seen_date` | date |  |
| `user_properties` | variant |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### fact_experiment_assignment

Experiment assignments: which variant each user saw, when, how often, and whether and for how much they converted. Feeds experiment results. dbt composite model: Fact; key experiment_assignment_key is a hash of the grain (experiment_id, user_id, source_system); feed INTEGRATED_DB.PRODUCT_ANALYTICS.stg_fact_experiment_assignment.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PRODUCT_ANALYTICS.stg_fact_experiment_assignment` |
| Key | `experiment_assignment_key`, a hash of the grain |
| Grain | `experiment_id`, `user_id`, `source_system` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_experiment`, `dim_product_user` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `experiment_key` | `dim_experiment` | experiment_id, source_system | domain `product_analytics` |
| `user_key` | `dim_product_user` | user_id, source_system | version in force at event time; domain `product_analytics` |

Derived columns: `assigned_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `experiment_assignment_key`, `experiment_id`, `user_id`; zero or more: `exposure_count`, `conversion_value`; not in the future: `assigned_timestamp`; `assigned_timestamp` not after `conversion_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `experiment_assignment_key` | derived | added by the model |
| `experiment_key` | derived | added by the model |
| `user_key` | derived | added by the model |
| `assigned_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `experiment_id` | varchar | business key |
| `user_id` | varchar | business key |
| `variant_name` | varchar(100) |  |
| `is_control` | boolean |  |
| `assigned_timestamp` | timestamp_ntz |  |
| `first_exposure_timestamp` | timestamp_ntz |  |
| `exposure_count` | number(9,0) |  |
| `is_converted` | boolean |  |
| `conversion_timestamp` | timestamp_ntz |  |
| `conversion_value` | number(18,2) |  |
| `platform` | varchar(50) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) | business key |
| `batch_id` | varchar |  |

</details>

### fact_experiment_result

Experiment results by experiment and variant: users, conversions, conversion rate, value per user, uplift against the control variant, a two-proportion z-score and significance at 95%. dbt composite model: table built by its own SQL; key experiment_result_key is a hash of the grain (experiment_key, variant_name); reads fact_experiment_assignment.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `experiment_result_key`, `experiment_key`, `variant_name`; zero or more: `users`, `conversions`; `conversions` not after `users`.

### fact_user_event

Immutable append-only fact for individual product events. Natural key: EVENT_ID + SOURCE_SYSTEM. Grain: one row per product event. High-volume table — cluster on event date and user for efficient time-series and per-user queries. dbt composite model: Fact; key event_key is a hash of the grain (event_id, source_system); feed INTEGRATED_DB.PRODUCT_ANALYTICS.stg_fact_user_event.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PRODUCT_ANALYTICS.stg_fact_user_event` |
| Key | `event_key`, a hash of the grain |
| Grain | `event_id`, `source_system` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_feature_adoption`, `dt_feature_adoption_monthly`, `dt_product_usage_daily`, `dt_user_activity_daily`, `dt_user_retention_daily`, `vw_user_retention_cohort` |
| Joins to | `dim_feature`, `dim_product_user`, `fact_user_session` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `user_key` | `dim_product_user` | user_id, source_system | version in force at event time; domain `product_analytics` |
| `session_key` | `fact_user_session` | session_id, source_system | a fact, key built from its grain; domain `product_analytics` |
| `feature_key` | `dim_feature` | event_name = feed event_type, source_system = feed source_system | domain `product_analytics` |

Derived columns: `date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `event_key`, `event_id`, `source_system`; not in the future: `event_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `event_key` | derived | added by the model |
| `user_key` | derived | added by the model |
| `session_key` | derived | added by the model |
| `feature_key` | derived | added by the model |
| `date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `event_id` | varchar | business key |
| `source_system` | varchar(100) | business key |
| `user_id` | varchar |  |
| `session_id` | varchar |  |
| `event_type` | varchar(100) |  |
| `event_timestamp` | timestamp_ntz |  |
| `platform` | varchar(30) |  |
| `app_version` | varchar(20) |  |
| `event_properties` | variant |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### fact_user_session

Mutable upsert fact for product user sessions. Natural key: SESSION_ID + SOURCE_SYSTEM. SESSION_END, DURATION_SECONDS, and EVENT_COUNT may update as late events arrive. Grain: one row per session. dbt composite model: Fact; key session_key is a hash of the grain (session_id, source_system); feed INTEGRATED_DB.PRODUCT_ANALYTICS.stg_fact_user_session.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PRODUCT_ANALYTICS.stg_fact_user_session` |
| Key | `session_key`, a hash of the grain |
| Grain | `session_id`, `source_system` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_product_usage_daily`, `dt_user_activity_daily` |
| Joined from | `fact_user_event` |
| Joins to | `dim_product_user` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `user_key` | `dim_product_user` | user_id, source_system | version in force at event time; domain `product_analytics` |

Quality rules (warnings, from `meta.dq`): must be filled: `session_key`, `session_id`, `source_system`; zero or more: `duration_seconds`, `event_count`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `session_key` | derived | added by the model |
| `user_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `session_id` | varchar | business key |
| `source_system` | varchar(100) | business key |
| `user_id` | varchar |  |
| `session_start` | timestamp_ntz |  |
| `session_end` | timestamp_ntz |  |
| `duration_seconds` | number(10,0) |  |
| `event_count` | number(10,0) |  |
| `platform` | varchar(30) |  |
| `entry_screen` | varchar(255) |  |
| `exit_screen` | varchar(255) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### ods_product_user

History of the product user: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_product_user.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_product_user` |

### stg_product_user

Staging view of product user: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.PRODUCT_ANALYTICS.stg_dim_product_user` |
| Business key | `user_id`, `source_system` |
| Left out of history | `load_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `user_id` | varchar | business key |
| `source_system` | varchar(100) | business key |
| `customer_id` | varchar |  |
| `platform` | varchar(30) |  |
| `country` | varchar(2) |  |
| `plan_tier` | varchar(50) |  |
| `is_paying` | boolean |  |
| `created_date` | date |  |
| `last_seen_date` | date |  |
| `user_properties` | variant |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>
