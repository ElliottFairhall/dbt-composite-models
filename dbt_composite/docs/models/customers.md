# Customers models

Last updated: 2026-12-23 · commit 28d0a157d

6 models. Back to the [index](index.md).

### dim_customer_preference

Customer preference & consent dimension for content interests, channels, and blackout windows. dbt composite model: Type 1 dimension; key preference_key is a hash of the business key (customer_id, preference_type); feed INTEGRATED_DB.CUSTOMERS.stg_dim_customer_preference.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.CUSTOMERS.stg_dim_customer_preference` |
| Key | `preference_key`, a hash of the business key |
| Business key | `customer_id`, `preference_type` |
| Joins to | `dim_customer` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |

Quality rules (warnings, from `meta.dq`): must be filled: `preference_key`, `customer_id`, `preference_type`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `preference_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `customer_id` | varchar | business key |
| `source_system` | varchar(100) |  |
| `preference_type` | varchar(100) | business key |
| `preference_value` | varchar(255) |  |
| `social_platform` | varchar(50) |  |
| `content_interest` | varchar(100) |  |
| `send_frequency` | varchar(50) |  |
| `quiet_hours_start` | time |  |
| `quiet_hours_end` | time |  |
| `blackout_start_date` | date |  |
| `blackout_end_date` | date |  |
| `is_opted_in` | boolean |  |
| `opt_in_source` | varchar(100) |  |
| `opt_in_timestamp` | timestamp_ntz |  |
| `opt_out_timestamp` | timestamp_ntz |  |
| `preference_rank` | number(5,0) |  |
| `notes` | string |  |
| `created_by` | varchar(100) |  |
| `updated_by` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### dim_membership

Membership/loyalty dimension (SCD2) using MD5 hashdiff to reduce unnecessary versioning. dbt composite model: Type 2 dimension; key membership_key is a hash of the business key (membership_id); feed INTEGRATED_DB.CUSTOMERS.stg_dim_membership.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.CUSTOMERS.stg_dim_membership` |
| Key | `membership_key`, a hash of the business key |
| Business key | `membership_id` |
| History table | `ods_membership` |
| Durable key | `membership_durable_key`, the same for every version |
| Reports reading it | `dt_customer_marketing_360`, `dt_loyalty_summary`, `dt_member_engagement`, `dt_membership_status_snapshot`, `vw_stg_membership_status` |
| Joined from | `fact_membership_activity`, `fact_order` |
| Joins to | `dim_customer` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |

Quality rules (warnings, from `meta.dq`): must be filled: `membership_key`, `membership_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `membership_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `membership_id` | varchar | business key |
| `customer_id` | varchar |  |
| `program_name` | varchar(100) |  |
| `program_type` | varchar(50) |  |
| `membership_tier` | varchar(50) |  |
| `tier_rank` | number(3,0) |  |
| `enrollment_date` | date |  |
| `enrollment_channel` | varchar(50) |  |
| `membership_status` | varchar(20) |  |
| `renewal_date` | date |  |
| `expiration_date` | date |  |
| `cancellation_date` | date |  |
| `cancellation_reason` | varchar(255) |  |
| `points_balance` | number(12,0) |  |
| `points_earned_lifetime` | number(12,0) |  |
| `points_redeemed_lifetime` | number(12,0) |  |
| `tier_qualifying_spend` | number(12,2) |  |
| `tier_qualifying_threshold` | number(12,2) |  |
| `is_paid_membership` | boolean |  |
| `subscription_fee` | number(10,2) |  |
| `subscription_frequency` | varchar(20) |  |
| `payment_method` | varchar(50) |  |
| `auto_renew` | boolean |  |
| `last_activity_date` | date |  |
| `days_since_activity` | number(10,0) |  |
| `total_visits` | number(10,0) |  |
| `total_transactions` | number(10,0) |  |
| `member_lifetime_value` | number(18,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_customer_score

Customer scoring fact storing model outputs for propensity, churn, and affinity use cases. dbt composite model: Fact; key customer_score_key is a hash of the grain (customer_id, score_type, score_date, model_run_id); feed INTEGRATED_DB.CUSTOMERS.stg_fact_customer_score.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.CUSTOMERS.stg_fact_customer_score` |
| Key | `customer_score_key`, a hash of the grain |
| Grain | `customer_id`, `score_type`, `score_date`, `model_run_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_churn_risk`, `dt_customer_loyalty_daily` |
| Joins to | `dim_customer` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |

Quality rules (warnings, from `meta.dq`): must be filled: `customer_score_key`, `customer_id`, `score_type`, `score_date`, `model_run_id`; zero or more: `lookback_window_days`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `customer_score_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `customer_id` | varchar | business key |
| `score_type` | varchar(50) | business key |
| `score_name` | varchar(100) |  |
| `score_value` | number(18,6) |  |
| `score_percentile` | number(5,2) |  |
| `score_bucket` | varchar(50) |  |
| `score_date` | date | business key |
| `lookback_window_days` | number(6,0) |  |
| `model_version` | varchar(50) |  |
| `model_run_id` | varchar | business key |
| `threshold_low` | number(18,6) |  |
| `threshold_high` | number(18,6) |  |
| `is_actionable` | boolean |  |
| `next_best_action` | varchar(100) |  |
| `score_explanation` | variant |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |

</details>

### fact_membership_activity

Membership loyalty activity fact capturing earns, redemptions, adjustments, and tier changes. dbt composite model: Fact; key membership_activity_key is a hash of the grain (membership_id, customer_id, date_key, activity_type); feed INTEGRATED_DB.CUSTOMERS.stg_fact_membership_activity.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.CUSTOMERS.stg_fact_membership_activity` |
| Key | `membership_activity_key`, a hash of the grain |
| Grain | `membership_id`, `customer_id`, `date_key`, `activity_type` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_customer_loyalty_daily`, `dt_customer_marketing_360`, `dt_loyalty_summary`, `dt_member_engagement`, `dt_membership_activity_daily`, `vw_stg_loyalty_activity` |
| Joins to | `dim_customer`, `dim_membership`, `dim_promotion` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `membership_key` | `dim_membership` | membership_id | version in force at event time; domain `customers` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `promotion_key` | `dim_promotion` | promotion_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `membership_activity_key`, `membership_id`, `customer_id`, `date_key`, `activity_type`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `membership_activity_key` | derived | added by the model |
| `membership_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `promotion_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `membership_id` | varchar | business key |
| `customer_id` | varchar | business key |
| `date_key` | number(8,0) | business key |
| `time_key` | number(6,0) |  |
| `activity_type` | varchar(50) | business key |
| `activity_subtype` | varchar(50) |  |
| `points_earned` | number(10,0) |  |
| `points_redeemed` | number(10,0) |  |
| `tier_name_before` | varchar(50) |  |
| `tier_name_after` | varchar(50) |  |
| `qualifying_spend_amount` | number(12,2) |  |
| `activity_value_amount` | number(12,2) |  |
| `order_id` | varchar |  |
| `promotion_id` | varchar |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |

</details>

### ods_membership

History of the membership: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_membership.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_membership` |

### stg_membership

Staging view of membership: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.CUSTOMERS.stg_dim_membership` |
| Business key | `membership_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `membership_id` | varchar | business key |
| `customer_id` | varchar |  |
| `program_name` | varchar(100) |  |
| `program_type` | varchar(50) |  |
| `membership_tier` | varchar(50) |  |
| `tier_rank` | number(3,0) |  |
| `enrollment_date` | date |  |
| `enrollment_channel` | varchar(50) |  |
| `membership_status` | varchar(20) |  |
| `renewal_date` | date |  |
| `expiration_date` | date |  |
| `cancellation_date` | date |  |
| `cancellation_reason` | varchar(255) |  |
| `points_balance` | number(12,0) |  |
| `points_earned_lifetime` | number(12,0) |  |
| `points_redeemed_lifetime` | number(12,0) |  |
| `tier_qualifying_spend` | number(12,2) |  |
| `tier_qualifying_threshold` | number(12,2) |  |
| `is_paid_membership` | boolean |  |
| `subscription_fee` | number(10,2) |  |
| `subscription_frequency` | varchar(20) |  |
| `payment_method` | varchar(50) |  |
| `auto_renew` | boolean |  |
| `last_activity_date` | date |  |
| `days_since_activity` | number(10,0) |  |
| `total_visits` | number(10,0) |  |
| `total_transactions` | number(10,0) |  |
| `member_lifetime_value` | number(18,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>
