# Customers source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_customer_preference

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `preference_key` | varchar | derived | md5 of the business key (customer_id, preference_type); -1 when any part is null. | PREFERENCE_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` current version; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_customer_preference.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_customer_preference.is_deleted | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_dim_customer_preference.customer_id | Passed through from the latest row. |  | new |
| `source_system` | varchar(100) | stg_dim_customer_preference.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `preference_type` | varchar(100) | stg_dim_customer_preference.preference_type | Passed through from the latest row. | PREFERENCE_TYPE | same |
| `preference_value` | varchar(255) | stg_dim_customer_preference.preference_value | Passed through from the latest row. | PREFERENCE_VALUE | same |
| `social_platform` | varchar(50) | stg_dim_customer_preference.social_platform | Passed through from the latest row. | SOCIAL_PLATFORM | same |
| `content_interest` | varchar(100) | stg_dim_customer_preference.content_interest | Passed through from the latest row. | CONTENT_INTEREST | same |
| `send_frequency` | varchar(50) | stg_dim_customer_preference.send_frequency | Passed through from the latest row. | SEND_FREQUENCY | same |
| `quiet_hours_start` | time | stg_dim_customer_preference.quiet_hours_start | Passed through from the latest row. | QUIET_HOURS_START | same |
| `quiet_hours_end` | time | stg_dim_customer_preference.quiet_hours_end | Passed through from the latest row. | QUIET_HOURS_END | same |
| `blackout_start_date` | date | stg_dim_customer_preference.blackout_start_date | Passed through from the latest row. | BLACKOUT_START_DATE | same |
| `blackout_end_date` | date | stg_dim_customer_preference.blackout_end_date | Passed through from the latest row. | BLACKOUT_END_DATE | same |
| `is_opted_in` | boolean | stg_dim_customer_preference.is_opted_in | Passed through from the latest row. | IS_OPTED_IN | same |
| `opt_in_source` | varchar(100) | stg_dim_customer_preference.opt_in_source | Passed through from the latest row. | OPT_IN_SOURCE | same |
| `opt_in_timestamp` | timestamp_ntz | stg_dim_customer_preference.opt_in_timestamp | Passed through from the latest row. | OPT_IN_TIMESTAMP | same |
| `opt_out_timestamp` | timestamp_ntz | stg_dim_customer_preference.opt_out_timestamp | Passed through from the latest row. | OPT_OUT_TIMESTAMP | same |
| `preference_rank` | number(5,0) | stg_dim_customer_preference.preference_rank | Passed through from the latest row. | PREFERENCE_RANK | same |
| `notes` | string | stg_dim_customer_preference.notes | Passed through from the latest row. | NOTES | same |
| `created_by` | varchar(100) | stg_dim_customer_preference.created_by | Passed through from the latest row. | CREATED_BY | same |
| `updated_by` | varchar(100) | stg_dim_customer_preference.updated_by | Passed through from the latest row. | UPDATED_BY | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_customer_preference.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_customer_preference.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `batch_id` | varchar | stg_dim_customer_preference.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## dim_membership

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `membership_key` | varchar | derived | md5 of the version's row key and its valid_from. | MEMBERSHIP_KEY | was a number; now a text hash |
| `membership_durable_key` | varchar | derived | md5 of the business key (membership_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` current version; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_membership.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_membership.is_deleted | Passed through from the version's history row. |  | new |
| `membership_id` | varchar | stg_dim_membership.membership_id | Passed through from the version's history row. | MEMBERSHIP_ID | type was varchar(50) |
| `customer_id` | varchar | stg_dim_membership.customer_id | Passed through from the version's history row. | CUSTOMER_ID | type was varchar(50) |
| `program_name` | varchar(100) | stg_dim_membership.program_name | Passed through from the version's history row. | PROGRAM_NAME | same |
| `program_type` | varchar(50) | stg_dim_membership.program_type | Passed through from the version's history row. | PROGRAM_TYPE | same |
| `membership_tier` | varchar(50) | stg_dim_membership.membership_tier | Passed through from the version's history row. | MEMBERSHIP_TIER | same |
| `tier_rank` | number(3,0) | stg_dim_membership.tier_rank | Passed through from the version's history row. | TIER_RANK | same |
| `enrollment_date` | date | stg_dim_membership.enrollment_date | Passed through from the version's history row. | ENROLLMENT_DATE | same |
| `enrollment_channel` | varchar(50) | stg_dim_membership.enrollment_channel | Passed through from the version's history row. | ENROLLMENT_CHANNEL | same |
| `membership_status` | varchar(20) | stg_dim_membership.membership_status | Passed through from the version's history row. | MEMBERSHIP_STATUS | same |
| `renewal_date` | date | stg_dim_membership.renewal_date | Passed through from the version's history row. | RENEWAL_DATE | same |
| `expiration_date` | date | stg_dim_membership.expiration_date | Passed through from the version's history row. | EXPIRATION_DATE | same |
| `cancellation_date` | date | stg_dim_membership.cancellation_date | Passed through from the version's history row. | CANCELLATION_DATE | same |
| `cancellation_reason` | varchar(255) | stg_dim_membership.cancellation_reason | Passed through from the version's history row. | CANCELLATION_REASON | same |
| `points_balance` | number(12,0) | stg_dim_membership.points_balance | Passed through from the version's history row. | POINTS_BALANCE | same |
| `points_earned_lifetime` | number(12,0) | stg_dim_membership.points_earned_lifetime | Passed through from the version's history row. | POINTS_EARNED_LIFETIME | same |
| `points_redeemed_lifetime` | number(12,0) | stg_dim_membership.points_redeemed_lifetime | Passed through from the version's history row. | POINTS_REDEEMED_LIFETIME | same |
| `tier_qualifying_spend` | number(12,2) | stg_dim_membership.tier_qualifying_spend | Passed through from the version's history row. | TIER_QUALIFYING_SPEND | same |
| `tier_qualifying_threshold` | number(12,2) | stg_dim_membership.tier_qualifying_threshold | Passed through from the version's history row. | TIER_QUALIFYING_THRESHOLD | same |
| `is_paid_membership` | boolean | stg_dim_membership.is_paid_membership | Passed through from the version's history row. | IS_PAID_MEMBERSHIP | same |
| `subscription_fee` | number(10,2) | stg_dim_membership.subscription_fee | Passed through from the version's history row. | SUBSCRIPTION_FEE | same |
| `subscription_frequency` | varchar(20) | stg_dim_membership.subscription_frequency | Passed through from the version's history row. | SUBSCRIPTION_FREQUENCY | same |
| `payment_method` | varchar(50) | stg_dim_membership.payment_method | Passed through from the version's history row. | PAYMENT_METHOD | same |
| `auto_renew` | boolean | stg_dim_membership.auto_renew | Passed through from the version's history row. | AUTO_RENEW | same |
| `last_activity_date` | date | stg_dim_membership.last_activity_date | Passed through from the version's history row. | LAST_ACTIVITY_DATE | same |
| `days_since_activity` | number(10,0) | stg_dim_membership.days_since_activity | Passed through from the version's history row. | DAYS_SINCE_ACTIVITY | same |
| `total_visits` | number(10,0) | stg_dim_membership.total_visits | Passed through from the version's history row. | TOTAL_VISITS | same |
| `total_transactions` | number(10,0) | stg_dim_membership.total_transactions | Passed through from the version's history row. | TOTAL_TRANSACTIONS | same |
| `member_lifetime_value` | number(18,2) | stg_dim_membership.member_lifetime_value | Passed through from the version's history row. | MEMBER_LIFETIME_VALUE | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_membership.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_membership.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_membership.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_membership.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## fact_customer_score

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `customer_score_key` | varchar | derived | md5 of the grain (customer_id, score_type, score_date, model_run_id); empty parts allowed. | CUSTOMER_SCORE_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_customer_score.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_customer_score.is_deleted | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_customer_score.customer_id | Passed through from the latest row. |  | new |
| `score_type` | varchar(50) | stg_fact_customer_score.score_type | Passed through from the latest row. | SCORE_TYPE | same |
| `score_name` | varchar(100) | stg_fact_customer_score.score_name | Passed through from the latest row. | SCORE_NAME | same |
| `score_value` | number(18,6) | stg_fact_customer_score.score_value | Passed through from the latest row. | SCORE_VALUE | same |
| `score_percentile` | number(5,2) | stg_fact_customer_score.score_percentile | Passed through from the latest row. | SCORE_PERCENTILE | same |
| `score_bucket` | varchar(50) | stg_fact_customer_score.score_bucket | Passed through from the latest row. | SCORE_BUCKET | same |
| `score_date` | date | stg_fact_customer_score.score_date | Passed through from the latest row. | SCORE_DATE | same |
| `lookback_window_days` | number(6,0) | stg_fact_customer_score.lookback_window_days | Passed through from the latest row. | LOOKBACK_WINDOW_DAYS | same |
| `model_version` | varchar(50) | stg_fact_customer_score.model_version | Passed through from the latest row. | MODEL_VERSION | same |
| `model_run_id` | varchar | stg_fact_customer_score.model_run_id | Passed through from the latest row. | MODEL_RUN_ID | type was varchar(100) |
| `threshold_low` | number(18,6) | stg_fact_customer_score.threshold_low | Passed through from the latest row. | THRESHOLD_LOW | same |
| `threshold_high` | number(18,6) | stg_fact_customer_score.threshold_high | Passed through from the latest row. | THRESHOLD_HIGH | same |
| `is_actionable` | boolean | stg_fact_customer_score.is_actionable | Passed through from the latest row. | IS_ACTIONABLE | same |
| `next_best_action` | varchar(100) | stg_fact_customer_score.next_best_action | Passed through from the latest row. | NEXT_BEST_ACTION | same |
| `score_explanation` | variant | stg_fact_customer_score.score_explanation | Passed through from the latest row. | SCORE_EXPLANATION | same |
| `source_system` | varchar(100) | stg_fact_customer_score.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_customer_score.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
| `record_created_timestamp` | timestamp_ntz | stg_fact_customer_score.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_customer_score.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |

## fact_membership_activity

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `membership_activity_key` | varchar | derived | md5 of the grain (membership_id, customer_id, date_key, activity_type); empty parts allowed. | MEMBERSHIP_ACTIVITY_KEY | was a number; now a text hash |
| `membership_key` | varchar | derived | Hash of feed membership_id finds the `dim_membership` current version; -1 when it has not arrived. | MEMBERSHIP_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` current version; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `promotion_key` | varchar | derived | Hash of feed promotion_id finds the `dim_promotion` current version; -1 when it has not arrived. | PROMOTION_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_membership_activity.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_membership_activity.is_deleted | Passed through from the latest row. |  | new |
| `membership_id` | varchar | stg_fact_membership_activity.membership_id | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_membership_activity.customer_id | Passed through from the latest row. |  | new |
| `date_key` | number(8,0) | stg_fact_membership_activity.date_key | Passed through from the latest row. | DATE_KEY | same |
| `time_key` | number(6,0) | stg_fact_membership_activity.time_key | Passed through from the latest row. | TIME_KEY | same |
| `activity_type` | varchar(50) | stg_fact_membership_activity.activity_type | Passed through from the latest row. | ACTIVITY_TYPE | same |
| `activity_subtype` | varchar(50) | stg_fact_membership_activity.activity_subtype | Passed through from the latest row. | ACTIVITY_SUBTYPE | same |
| `points_earned` | number(10,0) | stg_fact_membership_activity.points_earned | Passed through from the latest row. | POINTS_EARNED | same |
| `points_redeemed` | number(10,0) | stg_fact_membership_activity.points_redeemed | Passed through from the latest row. | POINTS_REDEEMED | same |
| `tier_name_before` | varchar(50) | stg_fact_membership_activity.tier_name_before | Passed through from the latest row. | TIER_NAME_BEFORE | same |
| `tier_name_after` | varchar(50) | stg_fact_membership_activity.tier_name_after | Passed through from the latest row. | TIER_NAME_AFTER | same |
| `qualifying_spend_amount` | number(12,2) | stg_fact_membership_activity.qualifying_spend_amount | Passed through from the latest row. | QUALIFYING_SPEND_AMOUNT | same |
| `activity_value_amount` | number(12,2) | stg_fact_membership_activity.activity_value_amount | Passed through from the latest row. | ACTIVITY_VALUE_AMOUNT | same |
| `order_id` | varchar | stg_fact_membership_activity.order_id | Passed through from the latest row. | ORDER_ID | type was varchar(50) |
| `promotion_id` | varchar | stg_fact_membership_activity.promotion_id | Passed through from the latest row. |  | new |
| `source_system` | varchar(50) | stg_fact_membership_activity.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_membership_activity.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
| `record_created_timestamp` | timestamp_ntz | stg_fact_membership_activity.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_membership_activity.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
