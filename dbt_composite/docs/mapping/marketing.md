# Marketing source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_ad__marketing

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `ad_key` | varchar | derived | md5 of the version's row key and its valid_from. | AD_KEY | was a number; now a text hash |
| `ad_durable_key` | varchar | derived | md5 of the business key (ad_id, platform). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `ad_set_key` | varchar | derived | Hash of feed ad_set_id, platform finds the `dim_ad_set` current version; -1 when it has not arrived. | AD_SET_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` current version; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `creative_key` | varchar | derived | Hash of feed creative_id finds the `dim_creative` current version; -1 when it has not arrived. | CREATIVE_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_ad.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_ad.is_deleted | Passed through from the version's history row. |  | new |
| `ad_id` | varchar | stg_dim_ad.ad_id | Passed through from the version's history row. | AD_ID | type was varchar(100) |
| `ad_name` | varchar(500) | stg_dim_ad.ad_name | Passed through from the version's history row. | AD_NAME | same |
| `platform` | varchar(50) | stg_dim_ad.platform | Passed through from the version's history row. | PLATFORM | same |
| `ad_set_id` | varchar | stg_dim_ad.ad_set_id | Passed through from the version's history row. |  | new |
| `campaign_id` | varchar | stg_dim_ad.campaign_id | Passed through from the version's history row. |  | new |
| `creative_id` | varchar | stg_dim_ad.creative_id | Passed through from the version's history row. |  | new |
| `ad_status` | varchar(50) | stg_dim_ad.ad_status | Passed through from the version's history row. | AD_STATUS | same |
| `ad_format` | varchar(100) | stg_dim_ad.ad_format | Passed through from the version's history row. | AD_FORMAT | same |
| `ad_type` | varchar(100) | stg_dim_ad.ad_type | Passed through from the version's history row. | AD_TYPE | same |
| `headline` | varchar(1000) | stg_dim_ad.headline | Passed through from the version's history row. | HEADLINE | same |
| `description` | varchar | stg_dim_ad.description | Passed through from the version's history row. | DESCRIPTION | same |
| `call_to_action` | varchar(100) | stg_dim_ad.call_to_action | Passed through from the version's history row. | CALL_TO_ACTION | same |
| `display_url` | varchar(500) | stg_dim_ad.display_url | Passed through from the version's history row. | DISPLAY_URL | same |
| `final_url` | varchar | stg_dim_ad.final_url | Passed through from the version's history row. | FINAL_URL | same |
| `tracking_template` | varchar | stg_dim_ad.tracking_template | Passed through from the version's history row. | TRACKING_TEMPLATE | same |
| `utm_source` | varchar(100) | stg_dim_ad.utm_source | Passed through from the version's history row. | UTM_SOURCE | same |
| `utm_medium` | varchar(100) | stg_dim_ad.utm_medium | Passed through from the version's history row. | UTM_MEDIUM | same |
| `utm_campaign` | varchar(255) | stg_dim_ad.utm_campaign | Passed through from the version's history row. | UTM_CAMPAIGN | same |
| `utm_content` | varchar(255) | stg_dim_ad.utm_content | Passed through from the version's history row. | UTM_CONTENT | same |
| `utm_term` | varchar(255) | stg_dim_ad.utm_term | Passed through from the version's history row. | UTM_TERM | same |
| `review_status` | varchar(50) | stg_dim_ad.review_status | Passed through from the version's history row. | REVIEW_STATUS | same |
| `rejection_reason` | varchar | stg_dim_ad.rejection_reason | Passed through from the version's history row. | REJECTION_REASON | same |
| `policy_violations` | varchar | stg_dim_ad.policy_violations | Passed through from the version's history row. | POLICY_VIOLATIONS | same |
| `source_system` | varchar(100) | stg_dim_ad.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `source_system_id` | varchar | stg_dim_ad.source_system_id | Passed through from the version's history row. | SOURCE_SYSTEM_ID | type was varchar(255) |
| `record_created_timestamp` | timestamp_ntz | stg_dim_ad.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_ad.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `batch_id` | varchar | stg_dim_ad.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_ad_account__marketing

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `ad_account_key` | varchar | derived | md5 of the version's row key and its valid_from. | AD_ACCOUNT_KEY | was a number; now a text hash |
| `ad_account_durable_key` | varchar | derived | md5 of the business key (ad_account_id, platform). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `load_timestamp` | timestamp_ntz | stg_dim_ad_account.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_ad_account.is_deleted | Passed through from the version's history row. |  | new |
| `ad_account_id` | varchar | stg_dim_ad_account.ad_account_id | Passed through from the version's history row. | AD_ACCOUNT_ID | type was varchar(100) |
| `ad_account_name` | varchar(255) | stg_dim_ad_account.ad_account_name | Passed through from the version's history row. | AD_ACCOUNT_NAME | same |
| `platform` | varchar(50) | stg_dim_ad_account.platform | Passed through from the version's history row. | PLATFORM | same |
| `account_status` | varchar(50) | stg_dim_ad_account.account_status | Passed through from the version's history row. | ACCOUNT_STATUS | same |
| `currency_code` | varchar(3) | stg_dim_ad_account.currency_code | Passed through from the version's history row. | CURRENCY_CODE | same |
| `time_zone` | varchar(100) | stg_dim_ad_account.time_zone | Passed through from the version's history row. | TIME_ZONE | same |
| `account_type` | varchar(50) | stg_dim_ad_account.account_type | Passed through from the version's history row. | ACCOUNT_TYPE | same |
| `business_name` | varchar(255) | stg_dim_ad_account.business_name | Passed through from the version's history row. | BUSINESS_NAME | same |
| `business_id` | varchar | stg_dim_ad_account.business_id | Passed through from the version's history row. | BUSINESS_ID | type was varchar(100) |
| `record_created_timestamp` | timestamp_ntz | stg_dim_ad_account.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_ad_account.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(100) | stg_dim_ad_account.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_ad_account.batch_id | Passed through from the version's history row. |  | staging only |

## dim_ad_set

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `ad_set_key` | varchar | derived | md5 of the version's row key and its valid_from. | AD_SET_KEY | was a number; now a text hash |
| `ad_set_durable_key` | varchar | derived | md5 of the business key (ad_set_id, platform). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` current version; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `ad_account_key` | varchar | derived | Hash of feed ad_account_id, platform finds the `dim_ad_account__marketing` current version; -1 when it has not arrived. | AD_ACCOUNT_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_ad_set.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_ad_set.is_deleted | Passed through from the version's history row. |  | new |
| `ad_set_id` | varchar | stg_dim_ad_set.ad_set_id | Passed through from the version's history row. | AD_SET_ID | type was varchar(100) |
| `ad_set_name` | varchar(255) | stg_dim_ad_set.ad_set_name | Passed through from the version's history row. | AD_SET_NAME | same |
| `platform` | varchar(50) | stg_dim_ad_set.platform | Passed through from the version's history row. | PLATFORM | same |
| `campaign_id` | varchar | stg_dim_ad_set.campaign_id | Passed through from the version's history row. |  | new |
| `ad_account_id` | varchar | stg_dim_ad_set.ad_account_id | Passed through from the version's history row. |  | new |
| `ad_set_status` | varchar(50) | stg_dim_ad_set.ad_set_status | Passed through from the version's history row. | AD_SET_STATUS | same |
| `ad_set_type` | varchar(50) | stg_dim_ad_set.ad_set_type | Passed through from the version's history row. | AD_SET_TYPE | same |
| `objective` | varchar(100) | stg_dim_ad_set.objective | Passed through from the version's history row. | OBJECTIVE | same |
| `bid_strategy` | varchar(100) | stg_dim_ad_set.bid_strategy | Passed through from the version's history row. | BID_STRATEGY | same |
| `bid_amount` | number(10,2) | stg_dim_ad_set.bid_amount | Passed through from the version's history row. | BID_AMOUNT | same |
| `daily_budget` | number(10,2) | stg_dim_ad_set.daily_budget | Passed through from the version's history row. | DAILY_BUDGET | same |
| `lifetime_budget` | number(10,2) | stg_dim_ad_set.lifetime_budget | Passed through from the version's history row. | LIFETIME_BUDGET | same |
| `budget_type` | varchar(50) | stg_dim_ad_set.budget_type | Passed through from the version's history row. | BUDGET_TYPE | same |
| `targeting_spec` | variant | stg_dim_ad_set.targeting_spec | Passed through from the version's history row. | TARGETING_SPEC | same |
| `geo_locations` | varchar | stg_dim_ad_set.geo_locations | Passed through from the version's history row. | GEO_LOCATIONS | same |
| `age_min` | number(3,0) | stg_dim_ad_set.age_min | Passed through from the version's history row. | AGE_MIN | same |
| `age_max` | number(3,0) | stg_dim_ad_set.age_max | Passed through from the version's history row. | AGE_MAX | same |
| `gender` | varchar(20) | stg_dim_ad_set.gender | Passed through from the version's history row. | GENDER | same |
| `device_platforms` | varchar(100) | stg_dim_ad_set.device_platforms | Passed through from the version's history row. | DEVICE_PLATFORMS | same |
| `placements` | varchar | stg_dim_ad_set.placements | Passed through from the version's history row. | PLACEMENTS | same |
| `start_date` | date | stg_dim_ad_set.start_date | Passed through from the version's history row. | START_DATE | same |
| `end_date` | date | stg_dim_ad_set.end_date | Passed through from the version's history row. | END_DATE | same |
| `source_system` | varchar(100) | stg_dim_ad_set.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `source_system_id` | varchar | stg_dim_ad_set.source_system_id | Passed through from the version's history row. | SOURCE_SYSTEM_ID | type was varchar(255) |
| `record_created_timestamp` | timestamp_ntz | stg_dim_ad_set.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_ad_set.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `batch_id` | varchar | stg_dim_ad_set.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_audience

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `audience_key` | varchar | derived | md5 of the version's row key and its valid_from. | AUDIENCE_KEY | was a number; now a text hash |
| `audience_durable_key` | varchar | derived | md5 of the business key (audience_id, platform). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `ad_account_key` | varchar | derived | Hash of feed ad_account_id, platform finds the `dim_ad_account__marketing` current version; -1 when it has not arrived. | AD_ACCOUNT_KEY | was a number; now a text hash |
| `source_audience_key` | varchar | derived | Hash of feed source_audience_id, platform gives the parent's durable key. | SOURCE_AUDIENCE_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_audience.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_audience.is_deleted | Passed through from the version's history row. |  | new |
| `audience_id` | varchar | stg_dim_audience.audience_id | Passed through from the version's history row. | AUDIENCE_ID | type was varchar(100) |
| `audience_name` | varchar(500) | stg_dim_audience.audience_name | Passed through from the version's history row. | AUDIENCE_NAME | same |
| `platform` | varchar(50) | stg_dim_audience.platform | Passed through from the version's history row. | PLATFORM | same |
| `ad_account_id` | varchar | stg_dim_audience.ad_account_id | Passed through from the version's history row. |  | new |
| `audience_type` | varchar(100) | stg_dim_audience.audience_type | Passed through from the version's history row. | AUDIENCE_TYPE | same |
| `audience_sub_type` | varchar(100) | stg_dim_audience.audience_sub_type | Passed through from the version's history row. | AUDIENCE_SUB_TYPE | same |
| `audience_status` | varchar(50) | stg_dim_audience.audience_status | Passed through from the version's history row. | AUDIENCE_STATUS | same |
| `approximate_size` | number(18,0) | stg_dim_audience.approximate_size | Passed through from the version's history row. | APPROXIMATE_SIZE | same |
| `size_lower_bound` | number(18,0) | stg_dim_audience.size_lower_bound | Passed through from the version's history row. | SIZE_LOWER_BOUND | same |
| `size_upper_bound` | number(18,0) | stg_dim_audience.size_upper_bound | Passed through from the version's history row. | SIZE_UPPER_BOUND | same |
| `definition` | variant | stg_dim_audience.definition | Passed through from the version's history row. | DEFINITION | same |
| `description` | varchar | stg_dim_audience.description | Passed through from the version's history row. | DESCRIPTION | same |
| `rule_summary` | varchar | stg_dim_audience.rule_summary | Passed through from the version's history row. | RULE_SUMMARY | same |
| `source_audience_id` | varchar | stg_dim_audience.source_audience_id | Passed through from the version's history row. |  | new |
| `lookalike_percentage` | number(5,2) | stg_dim_audience.lookalike_percentage | Passed through from the version's history row. | LOOKALIKE_PERCENTAGE | same |
| `seed_list_size` | number(18,0) | stg_dim_audience.seed_list_size | Passed through from the version's history row. | SEED_LIST_SIZE | same |
| `data_source` | varchar(100) | stg_dim_audience.data_source | Passed through from the version's history row. | DATA_SOURCE | same |
| `retention_days` | number(5,0) | stg_dim_audience.retention_days | Passed through from the version's history row. | RETENTION_DAYS | same |
| `is_matched_to_customers` | boolean | stg_dim_audience.is_matched_to_customers | Passed through from the version's history row. | IS_MATCHED_TO_CUSTOMERS | same |
| `match_rate_pct` | number(5,2) | stg_dim_audience.match_rate_pct | Passed through from the version's history row. | MATCH_RATE_PCT | same |
| `created_date` | date | stg_dim_audience.created_date | Passed through from the version's history row. | CREATED_DATE | same |
| `last_updated_date` | date | stg_dim_audience.last_updated_date | Passed through from the version's history row. | LAST_UPDATED_DATE | same |
| `source_system` | varchar(100) | stg_dim_audience.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `source_system_id` | varchar | stg_dim_audience.source_system_id | Passed through from the version's history row. | SOURCE_SYSTEM_ID | type was varchar(255) |
| `record_created_timestamp` | timestamp_ntz | stg_dim_audience.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_audience.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `batch_id` | varchar | stg_dim_audience.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_creative

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `creative_key` | varchar | derived | md5 of the version's row key and its valid_from. | CREATIVE_KEY | was a number; now a text hash |
| `creative_durable_key` | varchar | derived | md5 of the business key (creative_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(64) |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` current version; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_creative.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_creative.is_deleted | Passed through from the version's history row. |  | new |
| `creative_id` | varchar | stg_dim_creative.creative_id | Passed through from the version's history row. | CREATIVE_ID | type was varchar(100) |
| `campaign_id` | varchar | stg_dim_creative.campaign_id | Passed through from the version's history row. |  | new |
| `creative_name` | varchar(255) | stg_dim_creative.creative_name | Passed through from the version's history row. | CREATIVE_NAME | same |
| `creative_type` | varchar(50) | stg_dim_creative.creative_type | Passed through from the version's history row. | CREATIVE_TYPE | same |
| `media_format` | varchar(50) | stg_dim_creative.media_format | Passed through from the version's history row. | MEDIA_FORMAT | same |
| `cta_text` | varchar(100) | stg_dim_creative.cta_text | Passed through from the version's history row. | CTA_TEXT | same |
| `language` | varchar(20) | stg_dim_creative.language | Passed through from the version's history row. | LANGUAGE | same |
| `brand_tone` | varchar(50) | stg_dim_creative.brand_tone | Passed through from the version's history row. | BRAND_TONE | same |
| `color_palette` | varchar(100) | stg_dim_creative.color_palette | Passed through from the version's history row. | COLOR_PALETTE | same |
| `primary_color_hex` | varchar(7) | stg_dim_creative.primary_color_hex | Passed through from the version's history row. | PRIMARY_COLOR_HEX | same |
| `secondary_color_hex` | varchar(7) | stg_dim_creative.secondary_color_hex | Passed through from the version's history row. | SECONDARY_COLOR_HEX | same |
| `asset_url` | string | stg_dim_creative.asset_url | Passed through from the version's history row. | ASSET_URL | same |
| `platform` | varchar(50) | stg_dim_creative.platform | Passed through from the version's history row. | PLATFORM | same |
| `creative_objective` | varchar(50) | stg_dim_creative.creative_objective | Passed through from the version's history row. | CREATIVE_OBJECTIVE | same |
| `a_b_test_group` | varchar(50) | stg_dim_creative.a_b_test_group | Passed through from the version's history row. | A_B_TEST_GROUP | same |
| `copy_hash` | varchar(64) | stg_dim_creative.copy_hash | Passed through from the version's history row. | COPY_HASH | same |
| `start_date` | date | stg_dim_creative.start_date | Passed through from the version's history row. | START_DATE | same |
| `end_date` | date | stg_dim_creative.end_date | Passed through from the version's history row. | END_DATE | same |
| `is_active` | boolean | stg_dim_creative.is_active | Passed through from the version's history row. | IS_ACTIVE | same |
| `compliance_status` | varchar(50) | stg_dim_creative.compliance_status | Passed through from the version's history row. | COMPLIANCE_STATUS | same |
| `created_by` | varchar(100) | stg_dim_creative.created_by | Passed through from the version's history row. | CREATED_BY | same |
| `updated_by` | varchar(100) | stg_dim_creative.updated_by | Passed through from the version's history row. | UPDATED_BY | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_creative.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_creative.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_creative.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_creative.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_marketing_channel

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `channel_key` | varchar | derived | md5 of the business key (channel_name); -1 when any part is null. | CHANNEL_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_marketing_channel.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_marketing_channel.is_deleted | Passed through from the latest row. |  | new |
| `channel_name` | varchar(100) | stg_dim_marketing_channel.channel_name | Passed through from the latest row. | CHANNEL_NAME | same |
| `channel_category` | varchar(50) | stg_dim_marketing_channel.channel_category | Passed through from the latest row. | CHANNEL_CATEGORY | same |
| `platform` | varchar(50) | stg_dim_marketing_channel.platform | Passed through from the latest row. | PLATFORM | same |
| `medium` | varchar(50) | stg_dim_marketing_channel.medium | Passed through from the latest row. | MEDIUM | same |
| `is_paid` | boolean | stg_dim_marketing_channel.is_paid | Passed through from the latest row. | IS_PAID | same |
| `created_timestamp` | timestamp_ntz | stg_dim_marketing_channel.created_timestamp | Passed through from the latest row. | CREATED_TIMESTAMP | same |
| `loaded_timestamp` | timestamp_ntz | stg_dim_marketing_channel.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `batch_id` | varchar | stg_dim_marketing_channel.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## dim_offer

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `offer_key` | varchar | derived | md5 of the version's row key and its valid_from. | OFFER_KEY | was a number; now a text hash |
| `offer_durable_key` | varchar | derived | md5 of the business key (offer_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `load_timestamp` | timestamp_ntz | stg_dim_offer.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_offer.is_deleted | Passed through from the version's history row. |  | new |
| `offer_id` | varchar | stg_dim_offer.offer_id | Passed through from the version's history row. | OFFER_ID | type was varchar(100) |
| `offer_name` | varchar(255) | stg_dim_offer.offer_name | Passed through from the version's history row. | OFFER_NAME | same |
| `offer_type` | varchar(50) | stg_dim_offer.offer_type | Passed through from the version's history row. | OFFER_TYPE | same |
| `offer_category` | varchar(50) | stg_dim_offer.offer_category | Passed through from the version's history row. | OFFER_CATEGORY | same |
| `offer_description` | string | stg_dim_offer.offer_description | Passed through from the version's history row. | OFFER_DESCRIPTION | same |
| `min_purchase_amount` | number(12,2) | stg_dim_offer.min_purchase_amount | Passed through from the version's history row. | MIN_PURCHASE_AMOUNT | same |
| `max_discount_amount` | number(12,2) | stg_dim_offer.max_discount_amount | Passed through from the version's history row. | MAX_DISCOUNT_AMOUNT | same |
| `discount_percent` | number(6,3) | stg_dim_offer.discount_percent | Passed through from the version's history row. | DISCOUNT_PERCENT | same |
| `discount_amount` | number(12,2) | stg_dim_offer.discount_amount | Passed through from the version's history row. | DISCOUNT_AMOUNT | same |
| `points_multiplier` | number(6,2) | stg_dim_offer.points_multiplier | Passed through from the version's history row. | POINTS_MULTIPLIER | same |
| `channel_restriction` | varchar(100) | stg_dim_offer.channel_restriction | Passed through from the version's history row. | CHANNEL_RESTRICTION | same |
| `location_restriction` | varchar(255) | stg_dim_offer.location_restriction | Passed through from the version's history row. | LOCATION_RESTRICTION | same |
| `audience_segment` | varchar(100) | stg_dim_offer.audience_segment | Passed through from the version's history row. | AUDIENCE_SEGMENT | same |
| `coupon_code_pattern` | varchar(100) | stg_dim_offer.coupon_code_pattern | Passed through from the version's history row. | COUPON_CODE_PATTERN | same |
| `stacking_rule` | varchar(100) | stg_dim_offer.stacking_rule | Passed through from the version's history row. | STACKING_RULE | same |
| `start_date` | date | stg_dim_offer.start_date | Passed through from the version's history row. | START_DATE | same |
| `end_date` | date | stg_dim_offer.end_date | Passed through from the version's history row. | END_DATE | same |
| `is_stackable` | boolean | stg_dim_offer.is_stackable | Passed through from the version's history row. | IS_STACKABLE | same |
| `is_limited_use` | boolean | stg_dim_offer.is_limited_use | Passed through from the version's history row. | IS_LIMITED_USE | same |
| `max_uses_per_customer` | number(6,0) | stg_dim_offer.max_uses_per_customer | Passed through from the version's history row. | MAX_USES_PER_CUSTOMER | same |
| `global_redemption_cap` | number(12,0) | stg_dim_offer.global_redemption_cap | Passed through from the version's history row. | GLOBAL_REDEMPTION_CAP | same |
| `legal_disclaimer` | string | stg_dim_offer.legal_disclaimer | Passed through from the version's history row. | LEGAL_DISCLAIMER | same |
| `created_by` | varchar(100) | stg_dim_offer.created_by | Passed through from the version's history row. | CREATED_BY | same |
| `updated_by` | varchar(100) | stg_dim_offer.updated_by | Passed through from the version's history row. | UPDATED_BY | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_offer.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_offer.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_offer.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_offer.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_web_event

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `web_event_key` | varchar | derived | md5 of the business key (event_name, web_property_id); -1 when any part is null. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_web_event.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_web_event.is_deleted | Passed through from the latest row. |  | new |
| `event_name` | varchar(100) | stg_dim_web_event.event_name | Passed through from the latest row. | EVENT_NAME | same |
| `event_category` | varchar(100) | stg_dim_web_event.event_category | Passed through from the latest row. | EVENT_CATEGORY | same |
| `event_label` | varchar(255) | stg_dim_web_event.event_label | Passed through from the latest row. | EVENT_LABEL | same |
| `event_action` | varchar(100) | stg_dim_web_event.event_action | Passed through from the latest row. | EVENT_ACTION | same |
| `is_conversion_event` | boolean | stg_dim_web_event.is_conversion_event | Passed through from the latest row. | IS_CONVERSION_EVENT | same |
| `is_key_event` | boolean | stg_dim_web_event.is_key_event | Passed through from the latest row. | IS_KEY_EVENT | same |
| `is_ecommerce_event` | boolean | stg_dim_web_event.is_ecommerce_event | Passed through from the latest row. | IS_ECOMMERCE_EVENT | same |
| `is_engagement_event` | boolean | stg_dim_web_event.is_engagement_event | Passed through from the latest row. | IS_ENGAGEMENT_EVENT | same |
| `has_value` | boolean | stg_dim_web_event.has_value | Passed through from the latest row. | HAS_VALUE | same |
| `default_value` | number(10,2) | stg_dim_web_event.default_value | Passed through from the latest row. | DEFAULT_VALUE | same |
| `currency_code` | varchar(3) | stg_dim_web_event.currency_code | Passed through from the latest row. | CURRENCY_CODE | same |
| `counting_method` | varchar(50) | stg_dim_web_event.counting_method | Passed through from the latest row. | COUNTING_METHOD | same |
| `conversion_window_days` | number(3,0) | stg_dim_web_event.conversion_window_days | Passed through from the latest row. | CONVERSION_WINDOW_DAYS | same |
| `is_standard_event` | boolean | stg_dim_web_event.is_standard_event | Passed through from the latest row. | IS_STANDARD_EVENT | same |
| `standard_event_type` | varchar(100) | stg_dim_web_event.standard_event_type | Passed through from the latest row. | STANDARD_EVENT_TYPE | same |
| `typical_parameters` | varchar | stg_dim_web_event.typical_parameters | Passed through from the latest row. | TYPICAL_PARAMETERS | same |
| `parameter_schema` | variant | stg_dim_web_event.parameter_schema | Passed through from the latest row. | PARAMETER_SCHEMA | same |
| `web_property_id` | varchar | stg_dim_web_event.web_property_id | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_web_event.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_web_event.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_web_event.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_web_event.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## dim_web_page

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `web_page_key` | varchar | derived | md5 of the business key (page_path, web_property_id); -1 when any part is null. |  | new |
| `parent_page_key` | varchar | derived | Hash of feed parent_page_id, web_property_id gives the parent's durable key. | PARENT_PAGE_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_web_page.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_web_page.is_deleted | Passed through from the latest row. |  | new |
| `page_path` | varchar | stg_dim_web_page.page_path | Passed through from the latest row. | PAGE_PATH | same |
| `page_path_level_1` | varchar(255) | stg_dim_web_page.page_path_level_1 | Passed through from the latest row. | PAGE_PATH_LEVEL_1 | same |
| `page_path_level_2` | varchar(255) | stg_dim_web_page.page_path_level_2 | Passed through from the latest row. | PAGE_PATH_LEVEL_2 | same |
| `page_path_level_3` | varchar(255) | stg_dim_web_page.page_path_level_3 | Passed through from the latest row. | PAGE_PATH_LEVEL_3 | same |
| `page_path_level_4` | varchar(255) | stg_dim_web_page.page_path_level_4 | Passed through from the latest row. | PAGE_PATH_LEVEL_4 | same |
| `page_title` | varchar | stg_dim_web_page.page_title | Passed through from the latest row. | PAGE_TITLE | same |
| `page_hostname` | varchar(255) | stg_dim_web_page.page_hostname | Passed through from the latest row. | PAGE_HOSTNAME | same |
| `page_category` | varchar(100) | stg_dim_web_page.page_category | Passed through from the latest row. | PAGE_CATEGORY | same |
| `page_type` | varchar(100) | stg_dim_web_page.page_type | Passed through from the latest row. | PAGE_TYPE | same |
| `page_section` | varchar(100) | stg_dim_web_page.page_section | Passed through from the latest row. | PAGE_SECTION | same |
| `is_product_page` | boolean | stg_dim_web_page.is_product_page | Passed through from the latest row. | IS_PRODUCT_PAGE | same |
| `is_category_page` | boolean | stg_dim_web_page.is_category_page | Passed through from the latest row. | IS_CATEGORY_PAGE | same |
| `is_landing_page` | boolean | stg_dim_web_page.is_landing_page | Passed through from the latest row. | IS_LANDING_PAGE | same |
| `is_checkout_page` | boolean | stg_dim_web_page.is_checkout_page | Passed through from the latest row. | IS_CHECKOUT_PAGE | same |
| `is_conversion_page` | boolean | stg_dim_web_page.is_conversion_page | Passed through from the latest row. | IS_CONVERSION_PAGE | same |
| `page_canonical_url` | varchar | stg_dim_web_page.page_canonical_url | Passed through from the latest row. | PAGE_CANONICAL_URL | same |
| `page_language` | varchar(10) | stg_dim_web_page.page_language | Passed through from the latest row. | PAGE_LANGUAGE | same |
| `is_amp_page` | boolean | stg_dim_web_page.is_amp_page | Passed through from the latest row. | IS_AMP_PAGE | same |
| `parent_page_id` | varchar | stg_dim_web_page.parent_page_id | Passed through from the latest row. |  | new |
| `site_hierarchy_level` | number(2,0) | stg_dim_web_page.site_hierarchy_level | Passed through from the latest row. | SITE_HIERARCHY_LEVEL | same |
| `avg_page_load_time_seconds` | number(6,2) | stg_dim_web_page.avg_page_load_time_seconds | Passed through from the latest row. | AVG_PAGE_LOAD_TIME_SECONDS | same |
| `avg_page_views_per_session` | number(6,2) | stg_dim_web_page.avg_page_views_per_session | Passed through from the latest row. | AVG_PAGE_VIEWS_PER_SESSION | same |
| `conversion_rate_pct` | number(5,2) | stg_dim_web_page.conversion_rate_pct | Passed through from the latest row. | CONVERSION_RATE_PCT | same |
| `bounce_rate_pct` | number(5,2) | stg_dim_web_page.bounce_rate_pct | Passed through from the latest row. | BOUNCE_RATE_PCT | same |
| `web_property_id` | varchar | stg_dim_web_page.web_property_id | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_web_page.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_web_page.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_web_page.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_web_page.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_ad_performance_daily__marketing

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `ad_performance_key` | varchar | derived | md5 of the grain (ad_id, date_key, platform); empty parts allowed. | AD_PERFORMANCE_KEY | was a number; now a text hash |
| `ad_key` | varchar | derived | Hash of feed ad_id, platform finds the `dim_ad__marketing` version in force at the event time; -1 when it has not arrived. | AD_KEY | was a number; now a text hash |
| `ad_set_key` | varchar | derived | Hash of feed ad_set_id, platform finds the `dim_ad_set` version in force at the event time; -1 when it has not arrived. | AD_SET_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `ad_account_key` | varchar | derived | Hash of feed ad_account_id, platform finds the `dim_ad_account__marketing` version in force at the event time; -1 when it has not arrived. | AD_ACCOUNT_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_ad_performance_daily.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_ad_performance_daily.is_deleted | Passed through from the latest row. |  | new |
| `performance_date` | date | stg_fact_ad_performance_daily.performance_date | Passed through from the latest row. | PERFORMANCE_DATE | same |
| `date_key` | number(8,0) | stg_fact_ad_performance_daily.date_key | Passed through from the latest row. | DATE_KEY | same |
| `ad_id` | varchar | stg_fact_ad_performance_daily.ad_id | Passed through from the latest row. |  | new |
| `ad_set_id` | varchar | stg_fact_ad_performance_daily.ad_set_id | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_ad_performance_daily.campaign_id | Passed through from the latest row. |  | new |
| `ad_account_id` | varchar | stg_fact_ad_performance_daily.ad_account_id | Passed through from the latest row. |  | new |
| `platform` | varchar(50) | stg_fact_ad_performance_daily.platform | Passed through from the latest row. | PLATFORM | same |
| `impressions` | number(18,0) | stg_fact_ad_performance_daily.impressions | Passed through from the latest row. | IMPRESSIONS | same |
| `reach` | number(18,0) | stg_fact_ad_performance_daily.reach | Passed through from the latest row. | REACH | same |
| `frequency` | number(10,2) | stg_fact_ad_performance_daily.frequency | Passed through from the latest row. | FREQUENCY | same |
| `clicks` | number(18,0) | stg_fact_ad_performance_daily.clicks | Passed through from the latest row. | CLICKS | same |
| `link_clicks` | number(18,0) | stg_fact_ad_performance_daily.link_clicks | Passed through from the latest row. | LINK_CLICKS | same |
| `inline_link_clicks` | number(18,0) | stg_fact_ad_performance_daily.inline_link_clicks | Passed through from the latest row. | INLINE_LINK_CLICKS | same |
| `unique_clicks` | number(18,0) | stg_fact_ad_performance_daily.unique_clicks | Passed through from the latest row. | UNIQUE_CLICKS | same |
| `ctr` | number(10,4) | stg_fact_ad_performance_daily.ctr | Passed through from the latest row. | CTR | same |
| `unique_ctr` | number(10,4) | stg_fact_ad_performance_daily.unique_ctr | Passed through from the latest row. | UNIQUE_CTR | same |
| `likes` | number(18,0) | stg_fact_ad_performance_daily.likes | Passed through from the latest row. | LIKES | same |
| `shares` | number(18,0) | stg_fact_ad_performance_daily.shares | Passed through from the latest row. | SHARES | same |
| `comments` | number(18,0) | stg_fact_ad_performance_daily.comments | Passed through from the latest row. | COMMENTS | same |
| `follows` | number(18,0) | stg_fact_ad_performance_daily.follows | Passed through from the latest row. | FOLLOWS | same |
| `engagement_count` | number(18,0) | stg_fact_ad_performance_daily.engagement_count | Passed through from the latest row. | ENGAGEMENT_COUNT | same |
| `engagement_rate` | number(10,4) | stg_fact_ad_performance_daily.engagement_rate | Passed through from the latest row. | ENGAGEMENT_RATE | same |
| `video_views` | number(18,0) | stg_fact_ad_performance_daily.video_views | Passed through from the latest row. | VIDEO_VIEWS | same |
| `video_views_3s` | number(18,0) | stg_fact_ad_performance_daily.video_views_3s | Passed through from the latest row. | VIDEO_VIEWS_3S | same |
| `video_views_10s` | number(18,0) | stg_fact_ad_performance_daily.video_views_10s | Passed through from the latest row. | VIDEO_VIEWS_10S | same |
| `video_views_25pct` | number(18,0) | stg_fact_ad_performance_daily.video_views_25pct | Passed through from the latest row. | VIDEO_VIEWS_25PCT | same |
| `video_views_50pct` | number(18,0) | stg_fact_ad_performance_daily.video_views_50pct | Passed through from the latest row. | VIDEO_VIEWS_50PCT | same |
| `video_views_75pct` | number(18,0) | stg_fact_ad_performance_daily.video_views_75pct | Passed through from the latest row. | VIDEO_VIEWS_75PCT | same |
| `video_views_95pct` | number(18,0) | stg_fact_ad_performance_daily.video_views_95pct | Passed through from the latest row. | VIDEO_VIEWS_95PCT | same |
| `video_views_100pct` | number(18,0) | stg_fact_ad_performance_daily.video_views_100pct | Passed through from the latest row. | VIDEO_VIEWS_100PCT | same |
| `video_avg_watch_time_seconds` | number(10,2) | stg_fact_ad_performance_daily.video_avg_watch_time_seconds | Passed through from the latest row. | VIDEO_AVG_WATCH_TIME_SECONDS | same |
| `conversions` | number(18,0) | stg_fact_ad_performance_daily.conversions | Passed through from the latest row. | CONVERSIONS | same |
| `conversion_rate` | number(10,4) | stg_fact_ad_performance_daily.conversion_rate | Passed through from the latest row. | CONVERSION_RATE | same |
| `purchase_conversions` | number(18,0) | stg_fact_ad_performance_daily.purchase_conversions | Passed through from the latest row. | PURCHASE_CONVERSIONS | same |
| `lead_conversions` | number(18,0) | stg_fact_ad_performance_daily.lead_conversions | Passed through from the latest row. | LEAD_CONVERSIONS | same |
| `signup_conversions` | number(18,0) | stg_fact_ad_performance_daily.signup_conversions | Passed through from the latest row. | SIGNUP_CONVERSIONS | same |
| `add_to_cart_conversions` | number(18,0) | stg_fact_ad_performance_daily.add_to_cart_conversions | Passed through from the latest row. | ADD_TO_CART_CONVERSIONS | same |
| `view_content_conversions` | number(18,0) | stg_fact_ad_performance_daily.view_content_conversions | Passed through from the latest row. | VIEW_CONTENT_CONVERSIONS | same |
| `initiate_checkout_conversions` | number(18,0) | stg_fact_ad_performance_daily.initiate_checkout_conversions | Passed through from the latest row. | INITIATE_CHECKOUT_CONVERSIONS | same |
| `spend_amount` | number(18,2) | stg_fact_ad_performance_daily.spend_amount | Passed through from the latest row. | SPEND_AMOUNT | same |
| `currency_code` | varchar(3) | stg_fact_ad_performance_daily.currency_code | Passed through from the latest row. | CURRENCY_CODE | same |
| `revenue_amount` | number(18,2) | stg_fact_ad_performance_daily.revenue_amount | Passed through from the latest row. | REVENUE_AMOUNT | same |
| `cpm` | number(10,2) | stg_fact_ad_performance_daily.cpm | Passed through from the latest row. | CPM | same |
| `cpc` | number(10,2) | stg_fact_ad_performance_daily.cpc | Passed through from the latest row. | CPC | same |
| `cpa` | number(10,2) | stg_fact_ad_performance_daily.cpa | Passed through from the latest row. | CPA | same |
| `cpl` | number(10,2) | stg_fact_ad_performance_daily.cpl | Passed through from the latest row. | CPL | same |
| `roas` | number(10,4) | stg_fact_ad_performance_daily.roas | Passed through from the latest row. | ROAS | same |
| `roi_pct` | number(10,2) | stg_fact_ad_performance_daily.roi_pct | Passed through from the latest row. | ROI_PCT | same |
| `view_through_conversions` | number(18,0) | stg_fact_ad_performance_daily.view_through_conversions | Passed through from the latest row. | VIEW_THROUGH_CONVERSIONS | same |
| `click_through_conversions` | number(18,0) | stg_fact_ad_performance_daily.click_through_conversions | Passed through from the latest row. | CLICK_THROUGH_CONVERSIONS | same |
| `total_orders` | number(18,0) | stg_fact_ad_performance_daily.total_orders | Passed through from the latest row. | TOTAL_ORDERS | same |
| `total_revenue_from_orders` | number(18,2) | stg_fact_ad_performance_daily.total_revenue_from_orders | Passed through from the latest row. | TOTAL_REVENUE_FROM_ORDERS | same |
| `unique_customers` | number(18,0) | stg_fact_ad_performance_daily.unique_customers | Passed through from the latest row. | UNIQUE_CUSTOMERS | same |
| `source_system` | varchar(50) | stg_fact_ad_performance_daily.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_ad_performance_daily.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_attribution_touchpoint

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `touchpoint_key` | varchar | derived | md5 of the grain (touchpoint_id, source_system); empty parts allowed. | TOUCHPOINT_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `channel_key` | varchar | derived | Hash of feed channel_id matches `dim_marketing_channel.channel_key`; -1 when it has not arrived. | CHANNEL_KEY | was a number; now a text hash |
| `device_key` | varchar | derived | Hash of feed device_id matches `dim_device.device_key`; -1 when it has not arrived. | DEVICE_KEY | was a number; now a text hash |
| `ad_key` | varchar | derived | Hash of feed ad_id, ad_platform finds the `dim_ad__marketing` version in force at the event time; -1 when it has not arrived. | AD_KEY | was a number; now a text hash |
| `web_page_key` | varchar | derived | Hash of feed web_page_id, web_page_property_id matches `dim_web_page.web_page_key`; -1 when it has not arrived. |  | new |
| `ad_account_key` | varchar | derived | Hash of feed ad_account_id, ad_account_platform finds the `dim_ad_account__marketing` version in force at the event time; -1 when it has not arrived. | AD_ACCOUNT_KEY | was a number; now a text hash |
| `email_send_key` | varchar | derived | Hash of feed email_message_id, source_system matches `fact_email_send.email_send_key`; -1 when it has not arrived. | EMAIL_SEND_KEY | was a number; now a text hash |
| `session_key` | varchar | derived | Hash of feed session_id, web_page_property_id matches `fact_web_session.session_key`; -1 when it has not arrived. | SESSION_KEY | was a number; now a text hash |
| `touchpoint_date_key` | integer | derived | YYYYMMDD of feed touchpoint_timestamp. | TOUCHPOINT_DATE_KEY | type was number(8,0) |
| `touchpoint_time_key` | integer | derived | HHMMSS of feed touchpoint_timestamp. | TOUCHPOINT_TIME_KEY | type was number(6,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_attribution_touchpoint.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_attribution_touchpoint.is_deleted | Passed through from the latest row. |  | new |
| `touchpoint_id` | varchar | stg_fact_attribution_touchpoint.touchpoint_id | Passed through from the latest row. | TOUCHPOINT_ID | type was varchar(255) |
| `touchpoint_timestamp` | timestamp_ntz | stg_fact_attribution_touchpoint.touchpoint_timestamp | Passed through from the latest row. | TOUCHPOINT_TIMESTAMP | same |
| `customer_id` | varchar | stg_fact_attribution_touchpoint.customer_id | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_attribution_touchpoint.campaign_id | Passed through from the latest row. |  | new |
| `channel_id` | varchar | stg_fact_attribution_touchpoint.channel_id | Passed through from the latest row. |  | new |
| `device_id` | varchar | stg_fact_attribution_touchpoint.device_id | Passed through from the latest row. |  | new |
| `ad_id` | varchar | stg_fact_attribution_touchpoint.ad_id | Passed through from the latest row. |  | new |
| `web_page_id` | varchar | stg_fact_attribution_touchpoint.web_page_id | Passed through from the latest row. |  | new |
| `touchpoint_type` | varchar(100) | stg_fact_attribution_touchpoint.touchpoint_type | Passed through from the latest row. | TOUCHPOINT_TYPE | same |
| `touchpoint_category` | varchar(100) | stg_fact_attribution_touchpoint.touchpoint_category | Passed through from the latest row. | TOUCHPOINT_CATEGORY | same |
| `interaction_type` | varchar(50) | stg_fact_attribution_touchpoint.interaction_type | Passed through from the latest row. | INTERACTION_TYPE | same |
| `source` | varchar(255) | stg_fact_attribution_touchpoint.source | Passed through from the latest row. | SOURCE | same |
| `medium` | varchar(255) | stg_fact_attribution_touchpoint.medium | Passed through from the latest row. | MEDIUM | same |
| `campaign_name` | varchar(255) | stg_fact_attribution_touchpoint.campaign_name | Passed through from the latest row. | CAMPAIGN_NAME | same |
| `content` | varchar(500) | stg_fact_attribution_touchpoint.content | Passed through from the latest row. | CONTENT | same |
| `term` | varchar(500) | stg_fact_attribution_touchpoint.term | Passed through from the latest row. | TERM | same |
| `ad_platform` | varchar(50) | stg_fact_attribution_touchpoint.ad_platform | Passed through from the latest row. | AD_PLATFORM | same |
| `ad_account_id` | varchar | stg_fact_attribution_touchpoint.ad_account_id | Passed through from the latest row. |  | new |
| `gclid` | varchar(255) | stg_fact_attribution_touchpoint.gclid | Passed through from the latest row. | GCLID | same |
| `fbclid` | varchar(255) | stg_fact_attribution_touchpoint.fbclid | Passed through from the latest row. | FBCLID | same |
| `email_send_id` | varchar | stg_fact_attribution_touchpoint.email_send_id | Passed through from the latest row. |  | new |
| `email_message_id` | varchar | stg_fact_attribution_touchpoint.email_message_id | Passed through from the latest row. | EMAIL_MESSAGE_ID | type was varchar(255) |
| `session_id` | varchar | stg_fact_attribution_touchpoint.session_id | Passed through from the latest row. | SESSION_ID | type was varchar(255) |
| `event_name` | varchar(255) | stg_fact_attribution_touchpoint.event_name | Passed through from the latest row. | EVENT_NAME | same |
| `touchpoint_position_in_journey` | number(5,0) | stg_fact_attribution_touchpoint.touchpoint_position_in_journey | Passed through from the latest row. | TOUCHPOINT_POSITION_IN_JOURNEY | same |
| `is_first_touch` | boolean | stg_fact_attribution_touchpoint.is_first_touch | Passed through from the latest row. | IS_FIRST_TOUCH | same |
| `is_last_touch` | boolean | stg_fact_attribution_touchpoint.is_last_touch | Passed through from the latest row. | IS_LAST_TOUCH | same |
| `is_converting_touch` | boolean | stg_fact_attribution_touchpoint.is_converting_touch | Passed through from the latest row. | IS_CONVERTING_TOUCH | same |
| `days_to_conversion` | number(10,0) | stg_fact_attribution_touchpoint.days_to_conversion | Passed through from the latest row. | DAYS_TO_CONVERSION | same |
| `hours_to_conversion` | number(10,2) | stg_fact_attribution_touchpoint.hours_to_conversion | Passed through from the latest row. | HOURS_TO_CONVERSION | same |
| `conversion_occurred` | boolean | stg_fact_attribution_touchpoint.conversion_occurred | Passed through from the latest row. | CONVERSION_OCCURRED | same |
| `conversion_timestamp` | timestamp_ntz | stg_fact_attribution_touchpoint.conversion_timestamp | Passed through from the latest row. | CONVERSION_TIMESTAMP | same |
| `conversion_type` | varchar(100) | stg_fact_attribution_touchpoint.conversion_type | Passed through from the latest row. | CONVERSION_TYPE | same |
| `conversion_value` | number(18,2) | stg_fact_attribution_touchpoint.conversion_value | Passed through from the latest row. | CONVERSION_VALUE | same |
| `conversion_order_id` | varchar | stg_fact_attribution_touchpoint.conversion_order_id | Passed through from the latest row. | CONVERSION_ORDER_ID | type was varchar(255) |
| `attribution_model` | varchar(100) | stg_fact_attribution_touchpoint.attribution_model | Passed through from the latest row. | ATTRIBUTION_MODEL | same |
| `attribution_credit_pct` | number(5,4) | stg_fact_attribution_touchpoint.attribution_credit_pct | Passed through from the latest row. | ATTRIBUTION_CREDIT_PCT | same |
| `attributed_revenue` | number(18,2) | stg_fact_attribution_touchpoint.attributed_revenue | Passed through from the latest row. | ATTRIBUTED_REVENUE | same |
| `attributed_conversions` | number(10,4) | stg_fact_attribution_touchpoint.attributed_conversions | Passed through from the latest row. | ATTRIBUTED_CONVERSIONS | same |
| `touchpoint_cost` | number(18,2) | stg_fact_attribution_touchpoint.touchpoint_cost | Passed through from the latest row. | TOUCHPOINT_COST | same |
| `currency_code` | varchar(3) | stg_fact_attribution_touchpoint.currency_code | Passed through from the latest row. | CURRENCY_CODE | same |
| `engagement_time_seconds` | number(10,2) | stg_fact_attribution_touchpoint.engagement_time_seconds | Passed through from the latest row. | ENGAGEMENT_TIME_SECONDS | same |
| `pages_viewed` | number(10,0) | stg_fact_attribution_touchpoint.pages_viewed | Passed through from the latest row. | PAGES_VIEWED | same |
| `geo_country` | varchar(100) | stg_fact_attribution_touchpoint.geo_country | Passed through from the latest row. | GEO_COUNTRY | same |
| `geo_region` | varchar(100) | stg_fact_attribution_touchpoint.geo_region | Passed through from the latest row. | GEO_REGION | same |
| `geo_city` | varchar(100) | stg_fact_attribution_touchpoint.geo_city | Passed through from the latest row. | GEO_CITY | same |
| `touchpoints_before_this` | number(5,0) | stg_fact_attribution_touchpoint.touchpoints_before_this | Passed through from the latest row. | TOUCHPOINTS_BEFORE_THIS | same |
| `touchpoints_after_this` | number(5,0) | stg_fact_attribution_touchpoint.touchpoints_after_this | Passed through from the latest row. | TOUCHPOINTS_AFTER_THIS | same |
| `total_touchpoints_in_journey` | number(5,0) | stg_fact_attribution_touchpoint.total_touchpoints_in_journey | Passed through from the latest row. | TOTAL_TOUCHPOINTS_IN_JOURNEY | same |
| `journey_stage` | varchar(100) | stg_fact_attribution_touchpoint.journey_stage | Passed through from the latest row. | JOURNEY_STAGE | same |
| `is_cross_device_journey` | boolean | stg_fact_attribution_touchpoint.is_cross_device_journey | Passed through from the latest row. | IS_CROSS_DEVICE_JOURNEY | same |
| `is_cross_channel_journey` | boolean | stg_fact_attribution_touchpoint.is_cross_channel_journey | Passed through from the latest row. | IS_CROSS_CHANNEL_JOURNEY | same |
| `source_system` | varchar(100) | stg_fact_attribution_touchpoint.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `source_touchpoint_id` | varchar | stg_fact_attribution_touchpoint.source_touchpoint_id | Passed through from the latest row. | SOURCE_TOUCHPOINT_ID | type was varchar(255) |
| `batch_id` | varchar | stg_fact_attribution_touchpoint.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
| `web_page_property_id` | varchar | stg_fact_attribution_touchpoint.web_page_property_id | Passed through from the latest row. |  | new |
| `ad_account_platform` | varchar | stg_fact_attribution_touchpoint.ad_account_platform | Passed through from the latest row. |  | new |

## fact_campaign_performance

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `performance_key` | varchar | derived | md5 of the grain (campaign_id, customer_id, date_key, event_timestamp); empty parts allowed. | PERFORMANCE_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `date_key` | integer | derived | YYYYMMDD of feed event_timestamp. | DATE_KEY | type was number(8,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_campaign_performance.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_campaign_performance.is_deleted | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_campaign_performance.campaign_id | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_campaign_performance.customer_id | Passed through from the latest row. |  | new |
| `event_date` | date | stg_fact_campaign_performance.event_date | Passed through from the latest row. | EVENT_DATE | same |
| `event_timestamp` | timestamp_ntz | stg_fact_campaign_performance.event_timestamp | Passed through from the latest row. | EVENT_TIMESTAMP | same |
| `event_type` | varchar(50) | stg_fact_campaign_performance.event_type | Passed through from the latest row. | EVENT_TYPE | same |
| `sent_count` | number(3,0) | stg_fact_campaign_performance.sent_count | Passed through from the latest row. | SENT_COUNT | same |
| `delivered_count` | number(3,0) | stg_fact_campaign_performance.delivered_count | Passed through from the latest row. | DELIVERED_COUNT | same |
| `opened_count` | number(3,0) | stg_fact_campaign_performance.opened_count | Passed through from the latest row. | OPENED_COUNT | same |
| `clicked_count` | number(3,0) | stg_fact_campaign_performance.clicked_count | Passed through from the latest row. | CLICKED_COUNT | same |
| `converted_count` | number(3,0) | stg_fact_campaign_performance.converted_count | Passed through from the latest row. | CONVERTED_COUNT | same |
| `bounced_count` | number(3,0) | stg_fact_campaign_performance.bounced_count | Passed through from the latest row. | BOUNCED_COUNT | same |
| `unsubscribed_count` | number(3,0) | stg_fact_campaign_performance.unsubscribed_count | Passed through from the latest row. | UNSUBSCRIBED_COUNT | same |
| `conversion_value` | number(12,2) | stg_fact_campaign_performance.conversion_value | Passed through from the latest row. | CONVERSION_VALUE | same |
| `cost_amount` | number(10,2) | stg_fact_campaign_performance.cost_amount | Passed through from the latest row. | COST_AMOUNT | same |
| `attribution_model` | varchar(50) | stg_fact_campaign_performance.attribution_model | Passed through from the latest row. | ATTRIBUTION_MODEL | same |
| `attribution_weight` | number(5,4) | stg_fact_campaign_performance.attribution_weight | Passed through from the latest row. | ATTRIBUTION_WEIGHT | same |
| `device_type` | varchar(50) | stg_fact_campaign_performance.device_type | Passed through from the latest row. | DEVICE_TYPE | same |
| `browser` | varchar(50) | stg_fact_campaign_performance.browser | Passed through from the latest row. | BROWSER | same |
| `operating_system` | varchar(50) | stg_fact_campaign_performance.operating_system | Passed through from the latest row. | OPERATING_SYSTEM | same |
| `ip_address` | varchar(45) | stg_fact_campaign_performance.ip_address | Passed through from the latest row. | IP_ADDRESS | same |
| `city` | varchar(100) | stg_fact_campaign_performance.city | Passed through from the latest row. | CITY | same |
| `country_code` | varchar(3) | stg_fact_campaign_performance.country_code | Passed through from the latest row. | COUNTRY_CODE | same |
| `click_through_rate` | number(5,4) | stg_fact_campaign_performance.click_through_rate | Passed through from the latest row. | CLICK_THROUGH_RATE | same |
| `conversion_rate` | number(5,4) | stg_fact_campaign_performance.conversion_rate | Passed through from the latest row. | CONVERSION_RATE | same |
| `cost_per_click` | number(10,2) | stg_fact_campaign_performance.cost_per_click | Passed through from the latest row. | COST_PER_CLICK | same |
| `cost_per_conversion` | number(10,2) | stg_fact_campaign_performance.cost_per_conversion | Passed through from the latest row. | COST_PER_CONVERSION | same |
| `roas` | number(10,2) | stg_fact_campaign_performance.roas | Passed through from the latest row. | ROAS | same |
| `audience_segment` | varchar(100) | stg_fact_campaign_performance.audience_segment | Passed through from the latest row. | AUDIENCE_SEGMENT | same |
| `campaign_type` | varchar(50) | stg_fact_campaign_performance.campaign_type | Passed through from the latest row. | CAMPAIGN_TYPE | same |
| `source_system` | varchar(50) | stg_fact_campaign_performance.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_campaign_performance.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
| `date_key` | number(8,0) | stg_fact_campaign_performance.date_key | Passed through from the latest row. | DATE_KEY | same |

## fact_customer_acquisition_monthly

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `customer_acquisition_key` |  | model SQL | See the model SQL. |  | new |
| `month_start_date_key` |  | model SQL | See the model SQL. |  | new |
| `marketing_spend` |  | model SQL | See the model SQL. |  | new |
| `new_customers` |  | model SQL | See the model SQL. |  | new |
| `first_order_revenue` |  | model SQL | See the model SQL. |  | new |
| `revenue_first_90_days` |  | model SQL | See the model SQL. |  | new |
| `customer_acquisition_cost` |  | model SQL | See the model SQL. |  | new |
| `average_first_order_value` |  | model SQL | See the model SQL. |  | new |
| `revenue_per_new_customer_90_days` |  | model SQL | See the model SQL. |  | new |
| `revenue_90_days_to_cac` |  | model SQL | See the model SQL. |  | new |

## fact_customer_feedback

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `feedback_key` | varchar | derived | md5 of the grain (customer_id, date_key, feedback_source, feedback_type); empty parts allowed. | FEEDBACK_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `channel_key` | varchar | derived | Hash of feed channel_id matches `dim_channel.channel_key`; -1 when it has not arrived. | CHANNEL_KEY | was a number; now a text hash |
| `interaction_key` | varchar | derived | Hash of feed source_system, interaction_id matches `fact_customer_interaction.interaction_key`; -1 when it has not arrived. | INTERACTION_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `promotion_key` | varchar | derived | Hash of feed promotion_id finds the `dim_promotion` version in force at the event time; -1 when it has not arrived. | PROMOTION_KEY | was a number; now a text hash |
| `offer_key` | varchar | derived | Hash of feed offer_id finds the `dim_offer` version in force at the event time; -1 when it has not arrived. | OFFER_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_customer_feedback.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_customer_feedback.is_deleted | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_customer_feedback.customer_id | Passed through from the latest row. |  | new |
| `date_key` | number(8,0) | stg_fact_customer_feedback.date_key | Passed through from the latest row. | DATE_KEY | same |
| `time_key` | number(6,0) | stg_fact_customer_feedback.time_key | Passed through from the latest row. | TIME_KEY | same |
| `channel_id` | varchar | stg_fact_customer_feedback.channel_id | Passed through from the latest row. |  | new |
| `interaction_id` | varchar | stg_fact_customer_feedback.interaction_id | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_customer_feedback.campaign_id | Passed through from the latest row. |  | new |
| `promotion_id` | varchar | stg_fact_customer_feedback.promotion_id | Passed through from the latest row. |  | new |
| `offer_id` | varchar | stg_fact_customer_feedback.offer_id | Passed through from the latest row. |  | new |
| `feedback_source` | varchar(50) | stg_fact_customer_feedback.feedback_source | Passed through from the latest row. | FEEDBACK_SOURCE | same |
| `feedback_type` | varchar(50) | stg_fact_customer_feedback.feedback_type | Passed through from the latest row. | FEEDBACK_TYPE | same |
| `rating_score` | number(5,2) | stg_fact_customer_feedback.rating_score | Passed through from the latest row. | RATING_SCORE | same |
| `nps_value` | number(3,0) | stg_fact_customer_feedback.nps_value | Passed through from the latest row. | NPS_VALUE | same |
| `sentiment_score` | number(6,3) | stg_fact_customer_feedback.sentiment_score | Passed through from the latest row. | SENTIMENT_SCORE | same |
| `sentiment_label` | varchar(20) | stg_fact_customer_feedback.sentiment_label | Passed through from the latest row. | SENTIMENT_LABEL | same |
| `topic_tags` | string | stg_fact_customer_feedback.topic_tags | Passed through from the latest row. | TOPIC_TAGS | same |
| `text_feedback` | string | stg_fact_customer_feedback.text_feedback | Passed through from the latest row. | TEXT_FEEDBACK | same |
| `language` | varchar(20) | stg_fact_customer_feedback.language | Passed through from the latest row. | LANGUAGE | same |
| `resolution_status` | varchar(50) | stg_fact_customer_feedback.resolution_status | Passed through from the latest row. | RESOLUTION_STATUS | same |
| `follow_up_required` | boolean | stg_fact_customer_feedback.follow_up_required | Passed through from the latest row. | FOLLOW_UP_REQUIRED | same |
| `follow_up_owner` | varchar(100) | stg_fact_customer_feedback.follow_up_owner | Passed through from the latest row. | FOLLOW_UP_OWNER | same |
| `follow_up_due_date` | date | stg_fact_customer_feedback.follow_up_due_date | Passed through from the latest row. | FOLLOW_UP_DUE_DATE | same |
| `record_created_timestamp` | timestamp_ntz | stg_fact_customer_feedback.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_customer_feedback.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_fact_customer_feedback.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_customer_feedback.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_customer_touchpoint

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `touchpoint_key` | varchar | derived | md5 of the grain (customer_id, session_id, touchpoint_sequence, date_key); empty parts allowed. | TOUCHPOINT_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` current version; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `channel_key` | varchar | derived | Hash of feed channel_id matches `dim_channel.channel_key`; -1 when it has not arrived. | CHANNEL_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` current version; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `creative_key` | varchar | derived | Hash of feed creative_id finds the `dim_creative` current version; -1 when it has not arrived. | CREATIVE_KEY | was a number; now a text hash |
| `promotion_key` | varchar | derived | Hash of feed promotion_id finds the `dim_promotion` current version; -1 when it has not arrived. | PROMOTION_KEY | was a number; now a text hash |
| `offer_key` | varchar | derived | Hash of feed offer_id finds the `dim_offer` current version; -1 when it has not arrived. | OFFER_KEY | was a number; now a text hash |
| `device_key` | varchar | derived | Hash of feed device_id matches `dim_device.device_key`; -1 when it has not arrived. | DEVICE_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_customer_touchpoint.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_customer_touchpoint.is_deleted | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_customer_touchpoint.customer_id | Passed through from the latest row. |  | new |
| `date_key` | number(8,0) | stg_fact_customer_touchpoint.date_key | Passed through from the latest row. | DATE_KEY | same |
| `time_key` | number(6,0) | stg_fact_customer_touchpoint.time_key | Passed through from the latest row. | TIME_KEY | same |
| `channel_id` | varchar | stg_fact_customer_touchpoint.channel_id | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_customer_touchpoint.campaign_id | Passed through from the latest row. |  | new |
| `creative_id` | varchar | stg_fact_customer_touchpoint.creative_id | Passed through from the latest row. |  | new |
| `promotion_id` | varchar | stg_fact_customer_touchpoint.promotion_id | Passed through from the latest row. |  | new |
| `offer_id` | varchar | stg_fact_customer_touchpoint.offer_id | Passed through from the latest row. |  | new |
| `device_id` | varchar | stg_fact_customer_touchpoint.device_id | Passed through from the latest row. |  | new |
| `session_id` | varchar | stg_fact_customer_touchpoint.session_id | Passed through from the latest row. | SESSION_ID | type was varchar(100) |
| `touchpoint_type` | varchar(50) | stg_fact_customer_touchpoint.touchpoint_type | Passed through from the latest row. | TOUCHPOINT_TYPE | same |
| `touchpoint_stage` | varchar(50) | stg_fact_customer_touchpoint.touchpoint_stage | Passed through from the latest row. | TOUCHPOINT_STAGE | same |
| `touchpoint_sequence` | number(6,0) | stg_fact_customer_touchpoint.touchpoint_sequence | Passed through from the latest row. | TOUCHPOINT_SEQUENCE | same |
| `lookback_window_days` | number(6,0) | stg_fact_customer_touchpoint.lookback_window_days | Passed through from the latest row. | LOOKBACK_WINDOW_DAYS | same |
| `attribution_model` | varchar(50) | stg_fact_customer_touchpoint.attribution_model | Passed through from the latest row. | ATTRIBUTION_MODEL | same |
| `attribution_weight` | number(10,6) | stg_fact_customer_touchpoint.attribution_weight | Passed through from the latest row. | ATTRIBUTION_WEIGHT | same |
| `is_primary_touch` | boolean | stg_fact_customer_touchpoint.is_primary_touch | Passed through from the latest row. | IS_PRIMARY_TOUCH | same |
| `is_conversion_touch` | boolean | stg_fact_customer_touchpoint.is_conversion_touch | Passed through from the latest row. | IS_CONVERSION_TOUCH | same |
| `conversion_value` | number(12,2) | stg_fact_customer_touchpoint.conversion_value | Passed through from the latest row. | CONVERSION_VALUE | same |
| `conversion_id` | varchar | stg_fact_customer_touchpoint.conversion_id | Passed through from the latest row. | CONVERSION_ID | type was varchar(100) |
| `next_best_action` | varchar(100) | stg_fact_customer_touchpoint.next_best_action | Passed through from the latest row. | NEXT_BEST_ACTION | same |
| `source_system` | varchar(100) | stg_fact_customer_touchpoint.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_customer_touchpoint.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
| `record_created_timestamp` | timestamp_ntz | stg_fact_customer_touchpoint.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_customer_touchpoint.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |

## fact_digital_interaction

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `digital_interaction_key` | varchar | derived | md5 of the grain (event_id, session_id); empty parts allowed. | DIGITAL_INTERACTION_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `channel_key` | varchar | derived | Hash of feed channel_id matches `dim_channel.channel_key`; -1 when it has not arrived. | CHANNEL_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `creative_key` | varchar | derived | Hash of feed creative_id finds the `dim_creative` version in force at the event time; -1 when it has not arrived. | CREATIVE_KEY | was a number; now a text hash |
| `offer_key` | varchar | derived | Hash of feed offer_id finds the `dim_offer` version in force at the event time; -1 when it has not arrived. | OFFER_KEY | was a number; now a text hash |
| `device_key` | varchar | derived | Hash of feed device_id matches `dim_device.device_key`; -1 when it has not arrived. | DEVICE_KEY | was a number; now a text hash |
| `date_key` | integer | derived | YYYYMMDD of feed event_timestamp. | DATE_KEY | type was number(8,0) |
| `time_key` | integer | derived | HHMMSS of feed event_timestamp. | TIME_KEY | type was number(6,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_digital_interaction.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_digital_interaction.is_deleted | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_digital_interaction.customer_id | Passed through from the latest row. |  | new |
| `session_id` | varchar | stg_fact_digital_interaction.session_id | Passed through from the latest row. | SESSION_ID | type was varchar(100) |
| `event_id` | varchar | stg_fact_digital_interaction.event_id | Passed through from the latest row. | EVENT_ID | type was varchar(100) |
| `channel_id` | varchar | stg_fact_digital_interaction.channel_id | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_digital_interaction.campaign_id | Passed through from the latest row. |  | new |
| `creative_id` | varchar | stg_fact_digital_interaction.creative_id | Passed through from the latest row. |  | new |
| `offer_id` | varchar | stg_fact_digital_interaction.offer_id | Passed through from the latest row. |  | new |
| `traffic_source` | varchar(100) | stg_fact_digital_interaction.traffic_source | Passed through from the latest row. | TRAFFIC_SOURCE | same |
| `medium` | varchar(100) | stg_fact_digital_interaction.medium | Passed through from the latest row. | MEDIUM | same |
| `utm_source` | varchar(100) | stg_fact_digital_interaction.utm_source | Passed through from the latest row. | UTM_SOURCE | same |
| `utm_medium` | varchar(100) | stg_fact_digital_interaction.utm_medium | Passed through from the latest row. | UTM_MEDIUM | same |
| `utm_campaign` | varchar(100) | stg_fact_digital_interaction.utm_campaign | Passed through from the latest row. | UTM_CAMPAIGN | same |
| `page_url` | string | stg_fact_digital_interaction.page_url | Passed through from the latest row. | PAGE_URL | same |
| `page_category` | varchar(100) | stg_fact_digital_interaction.page_category | Passed through from the latest row. | PAGE_CATEGORY | same |
| `event_type` | varchar(50) | stg_fact_digital_interaction.event_type | Passed through from the latest row. | EVENT_TYPE | same |
| `event_subtype` | varchar(100) | stg_fact_digital_interaction.event_subtype | Passed through from the latest row. | EVENT_SUBTYPE | same |
| `device_id` | varchar | stg_fact_digital_interaction.device_id | Passed through from the latest row. |  | new |
| `device_type` | varchar(50) | stg_fact_digital_interaction.device_type | Passed through from the latest row. | DEVICE_TYPE | same |
| `browser` | varchar(50) | stg_fact_digital_interaction.browser | Passed through from the latest row. | BROWSER | same |
| `operating_system` | varchar(50) | stg_fact_digital_interaction.operating_system | Passed through from the latest row. | OPERATING_SYSTEM | same |
| `geo_city` | varchar(100) | stg_fact_digital_interaction.geo_city | Passed through from the latest row. | GEO_CITY | same |
| `geo_region` | varchar(100) | stg_fact_digital_interaction.geo_region | Passed through from the latest row. | GEO_REGION | same |
| `geo_country_code` | varchar(3) | stg_fact_digital_interaction.geo_country_code | Passed through from the latest row. | GEO_COUNTRY_CODE | same |
| `referrer_url` | string | stg_fact_digital_interaction.referrer_url | Passed through from the latest row. | REFERRER_URL | same |
| `experiment_id` | varchar | stg_fact_digital_interaction.experiment_id | Passed through from the latest row. | EXPERIMENT_ID | type was varchar(100) |
| `is_conversion` | boolean | stg_fact_digital_interaction.is_conversion | Passed through from the latest row. | IS_CONVERSION | same |
| `conversion_amount` | number(12,2) | stg_fact_digital_interaction.conversion_amount | Passed through from the latest row. | CONVERSION_AMOUNT | same |
| `click_count` | number(10,0) | stg_fact_digital_interaction.click_count | Passed through from the latest row. | CLICK_COUNT | same |
| `dwell_time_seconds` | number(10,2) | stg_fact_digital_interaction.dwell_time_seconds | Passed through from the latest row. | DWELL_TIME_SECONDS | same |
| `scroll_depth_pct` | number(5,2) | stg_fact_digital_interaction.scroll_depth_pct | Passed through from the latest row. | SCROLL_DEPTH_PCT | same |
| `bounce_flag` | boolean | stg_fact_digital_interaction.bounce_flag | Passed through from the latest row. | BOUNCE_FLAG | same |
| `event_timestamp` | timestamp_ntz | stg_fact_digital_interaction.event_timestamp | Passed through from the latest row. | EVENT_TIMESTAMP | same |
| `record_created_timestamp` | timestamp_ntz | stg_fact_digital_interaction.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_digital_interaction.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_fact_digital_interaction.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_digital_interaction.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_email_send

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `email_send_key` | varchar | derived | md5 of the grain (message_id, source_system); empty parts allowed. | EMAIL_SEND_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `channel_key` | varchar | derived | Hash of feed channel_id matches `dim_marketing_channel.channel_key`; -1 when it has not arrived. | CHANNEL_KEY | was a number; now a text hash |
| `send_date_key` | integer | derived | YYYYMMDD of feed send_timestamp. | SEND_DATE_KEY | type was number(8,0) |
| `send_time_key` | integer | derived | HHMMSS of feed send_timestamp. | SEND_TIME_KEY | type was number(6,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_email_send.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_email_send.is_deleted | Passed through from the latest row. |  | new |
| `message_id` | varchar | stg_fact_email_send.message_id | Passed through from the latest row. | MESSAGE_ID | type was varchar(255) |
| `send_timestamp` | timestamp_ntz | stg_fact_email_send.send_timestamp | Passed through from the latest row. | SEND_TIMESTAMP | same |
| `customer_id` | varchar | stg_fact_email_send.customer_id | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_email_send.campaign_id | Passed through from the latest row. |  | new |
| `channel_id` | varchar | stg_fact_email_send.channel_id | Passed through from the latest row. |  | new |
| `subject_line` | varchar | stg_fact_email_send.subject_line | Passed through from the latest row. | SUBJECT_LINE | same |
| `from_email` | varchar(255) | stg_fact_email_send.from_email | Passed through from the latest row. | FROM_EMAIL | same |
| `from_name` | varchar(255) | stg_fact_email_send.from_name | Passed through from the latest row. | FROM_NAME | same |
| `to_email` | varchar(255) | stg_fact_email_send.to_email | Passed through from the latest row. | TO_EMAIL | same |
| `email_platform` | varchar(100) | stg_fact_email_send.email_platform | Passed through from the latest row. | EMAIL_PLATFORM | same |
| `email_template_id` | varchar | stg_fact_email_send.email_template_id | Passed through from the latest row. | EMAIL_TEMPLATE_ID | type was varchar(255) |
| `email_template_name` | varchar(500) | stg_fact_email_send.email_template_name | Passed through from the latest row. | EMAIL_TEMPLATE_NAME | same |
| `is_automated_send` | boolean | stg_fact_email_send.is_automated_send | Passed through from the latest row. | IS_AUTOMATED_SEND | same |
| `is_transactional` | boolean | stg_fact_email_send.is_transactional | Passed through from the latest row. | IS_TRANSACTIONAL | same |
| `automation_workflow_id` | varchar | stg_fact_email_send.automation_workflow_id | Passed through from the latest row. | AUTOMATION_WORKFLOW_ID | type was varchar(255) |
| `ab_test_variant` | varchar(50) | stg_fact_email_send.ab_test_variant | Passed through from the latest row. | AB_TEST_VARIANT | same |
| `delivery_status` | varchar(50) | stg_fact_email_send.delivery_status | Passed through from the latest row. | DELIVERY_STATUS | same |
| `bounce_type` | varchar(50) | stg_fact_email_send.bounce_type | Passed through from the latest row. | BOUNCE_TYPE | same |
| `bounce_reason` | varchar | stg_fact_email_send.bounce_reason | Passed through from the latest row. | BOUNCE_REASON | same |
| `bounce_category` | varchar(100) | stg_fact_email_send.bounce_category | Passed through from the latest row. | BOUNCE_CATEGORY | same |
| `delivered_timestamp` | timestamp_ntz | stg_fact_email_send.delivered_timestamp | Passed through from the latest row. | DELIVERED_TIMESTAMP | same |
| `bounced_timestamp` | timestamp_ntz | stg_fact_email_send.bounced_timestamp | Passed through from the latest row. | BOUNCED_TIMESTAMP | same |
| `opened` | boolean | stg_fact_email_send.opened | Passed through from the latest row. | OPENED | same |
| `open_count` | number(10,0) | stg_fact_email_send.open_count | Passed through from the latest row. | OPEN_COUNT | same |
| `unique_opens` | number(10,0) | stg_fact_email_send.unique_opens | Passed through from the latest row. | UNIQUE_OPENS | same |
| `first_open_timestamp` | timestamp_ntz | stg_fact_email_send.first_open_timestamp | Passed through from the latest row. | FIRST_OPEN_TIMESTAMP | same |
| `last_open_timestamp` | timestamp_ntz | stg_fact_email_send.last_open_timestamp | Passed through from the latest row. | LAST_OPEN_TIMESTAMP | same |
| `clicked` | boolean | stg_fact_email_send.clicked | Passed through from the latest row. | CLICKED | same |
| `click_count` | number(10,0) | stg_fact_email_send.click_count | Passed through from the latest row. | CLICK_COUNT | same |
| `unique_clicks` | number(10,0) | stg_fact_email_send.unique_clicks | Passed through from the latest row. | UNIQUE_CLICKS | same |
| `first_click_timestamp` | timestamp_ntz | stg_fact_email_send.first_click_timestamp | Passed through from the latest row. | FIRST_CLICK_TIMESTAMP | same |
| `last_click_timestamp` | timestamp_ntz | stg_fact_email_send.last_click_timestamp | Passed through from the latest row. | LAST_CLICK_TIMESTAMP | same |
| `clicked_urls` | variant | stg_fact_email_send.clicked_urls | Passed through from the latest row. | CLICKED_URLS | same |
| `unsubscribed` | boolean | stg_fact_email_send.unsubscribed | Passed through from the latest row. | UNSUBSCRIBED | same |
| `unsubscribe_timestamp` | timestamp_ntz | stg_fact_email_send.unsubscribe_timestamp | Passed through from the latest row. | UNSUBSCRIBE_TIMESTAMP | same |
| `complained` | boolean | stg_fact_email_send.complained | Passed through from the latest row. | COMPLAINED | same |
| `complaint_timestamp` | timestamp_ntz | stg_fact_email_send.complaint_timestamp | Passed through from the latest row. | COMPLAINT_TIMESTAMP | same |
| `time_to_open_minutes` | number(10,2) | stg_fact_email_send.time_to_open_minutes | Passed through from the latest row. | TIME_TO_OPEN_MINUTES | same |
| `time_to_click_minutes` | number(10,2) | stg_fact_email_send.time_to_click_minutes | Passed through from the latest row. | TIME_TO_CLICK_MINUTES | same |
| `device_type` | varchar(50) | stg_fact_email_send.device_type | Passed through from the latest row. | DEVICE_TYPE | same |
| `email_client` | varchar(100) | stg_fact_email_send.email_client | Passed through from the latest row. | EMAIL_CLIENT | same |
| `operating_system` | varchar(100) | stg_fact_email_send.operating_system | Passed through from the latest row. | OPERATING_SYSTEM | same |
| `geo_country` | varchar(100) | stg_fact_email_send.geo_country | Passed through from the latest row. | GEO_COUNTRY | same |
| `geo_region` | varchar(100) | stg_fact_email_send.geo_region | Passed through from the latest row. | GEO_REGION | same |
| `geo_city` | varchar(100) | stg_fact_email_send.geo_city | Passed through from the latest row. | GEO_CITY | same |
| `converted` | boolean | stg_fact_email_send.converted | Passed through from the latest row. | CONVERTED | same |
| `conversion_timestamp` | timestamp_ntz | stg_fact_email_send.conversion_timestamp | Passed through from the latest row. | CONVERSION_TIMESTAMP | same |
| `conversion_revenue` | number(18,2) | stg_fact_email_send.conversion_revenue | Passed through from the latest row. | CONVERSION_REVENUE | same |
| `order_id` | varchar | stg_fact_email_send.order_id | Passed through from the latest row. | ORDER_ID | type was varchar(255) |
| `email_list_id` | varchar | stg_fact_email_send.email_list_id | Passed through from the latest row. | EMAIL_LIST_ID | type was varchar(255) |
| `email_list_name` | varchar(500) | stg_fact_email_send.email_list_name | Passed through from the latest row. | EMAIL_LIST_NAME | same |
| `segment_id` | varchar | stg_fact_email_send.segment_id | Passed through from the latest row. | SEGMENT_ID | type was varchar(255) |
| `segment_name` | varchar(500) | stg_fact_email_send.segment_name | Passed through from the latest row. | SEGMENT_NAME | same |
| `source_system` | varchar(100) | stg_fact_email_send.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `source_system_id` | varchar | stg_fact_email_send.source_system_id | Passed through from the latest row. | SOURCE_SYSTEM_ID | type was varchar(255) |
| `batch_id` | varchar | stg_fact_email_send.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_event_registration

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `event_registration_key` | varchar | derived | md5 of the grain (registration_id); empty parts allowed. |  | new |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. |  | new |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. |  | new |
| `event_date_key` | integer | derived | YYYYMMDD of feed event_date. |  | new |
| `registered_date_key` | integer | derived | YYYYMMDD of feed registered_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_event_registration.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_event_registration.is_deleted | Passed through from the latest row. |  | new |
| `registration_id` | varchar | stg_fact_event_registration.registration_id | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_event_registration.campaign_id | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_event_registration.customer_id | Passed through from the latest row. |  | new |
| `event_name` | varchar(255) | stg_fact_event_registration.event_name | Passed through from the latest row. |  | new |
| `event_format` | varchar(50) | stg_fact_event_registration.event_format | Passed through from the latest row. |  | new |
| `event_date` | date | stg_fact_event_registration.event_date | Passed through from the latest row. |  | new |
| `registered_date` | date | stg_fact_event_registration.registered_date | Passed through from the latest row. |  | new |
| `has_attended` | boolean | stg_fact_event_registration.has_attended | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_event_registration.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_event_registration.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_event_registration.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_event_registration.batch_id | Passed through from the latest row. |  | staging only |

## fact_marketing_spend_daily

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `spend_key` | varchar | derived | md5 of the grain (date_key, channel_id, campaign_id); empty parts allowed. | SPEND_KEY | was a number; now a text hash |
| `channel_key` | varchar | derived | Hash of feed channel_id matches `dim_marketing_channel.channel_key`; -1 when it has not arrived. | CHANNEL_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` current version; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_marketing_spend_daily.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_marketing_spend_daily.is_deleted | Passed through from the latest row. |  | new |
| `date_key` | number(8,0) | stg_fact_marketing_spend_daily.date_key | Passed through from the latest row. | DATE_KEY | same |
| `channel_id` | varchar | stg_fact_marketing_spend_daily.channel_id | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_marketing_spend_daily.campaign_id | Passed through from the latest row. |  | new |
| `spend_amount` | number(12,2) | stg_fact_marketing_spend_daily.spend_amount | Passed through from the latest row. | SPEND_AMOUNT | same |
| `impressions` | number(12,0) | stg_fact_marketing_spend_daily.impressions | Passed through from the latest row. | IMPRESSIONS | same |
| `clicks` | number(10,0) | stg_fact_marketing_spend_daily.clicks | Passed through from the latest row. | CLICKS | same |
| `conversions` | number(10,0) | stg_fact_marketing_spend_daily.conversions | Passed through from the latest row. | CONVERSIONS | same |
| `source_system` | varchar(50) | stg_fact_marketing_spend_daily.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_marketing_spend_daily.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_organic_performance

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `organic_performance_key` | varchar | derived | md5 of the grain (organic_record_id); empty parts allowed. |  | new |
| `performance_date_key` | integer | derived | YYYYMMDD of feed performance_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_organic_performance.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_organic_performance.is_deleted | Passed through from the latest row. |  | new |
| `organic_record_id` | varchar | stg_fact_organic_performance.organic_record_id | Passed through from the latest row. |  | new |
| `performance_date` | date | stg_fact_organic_performance.performance_date | Passed through from the latest row. |  | new |
| `organic_channel_type` | varchar(50) | stg_fact_organic_performance.organic_channel_type | Passed through from the latest row. |  | new |
| `platform` | varchar(50) | stg_fact_organic_performance.platform | Passed through from the latest row. |  | new |
| `page_or_post` | varchar(500) | stg_fact_organic_performance.page_or_post | Passed through from the latest row. |  | new |
| `impressions` | number(18,0) | stg_fact_organic_performance.impressions | Passed through from the latest row. |  | new |
| `clicks` | number(18,0) | stg_fact_organic_performance.clicks | Passed through from the latest row. |  | new |
| `engagements` | number(18,0) | stg_fact_organic_performance.engagements | Passed through from the latest row. |  | new |
| `average_position` | number(9,2) | stg_fact_organic_performance.average_position | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_organic_performance.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_organic_performance.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_organic_performance.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_organic_performance.batch_id | Passed through from the latest row. |  | staging only |

## fact_web_event

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `event_key` | varchar | derived | md5 of the grain (session_id, event_name, event_timestamp); empty parts allowed. | EVENT_KEY | was a number; now a text hash |
| `web_event_key` | varchar | derived | Hash of feed event_name, web_property_id matches `dim_web_event.web_event_key`; -1 when it has not arrived. |  | new |
| `session_key` | varchar | derived | Hash of feed session_id, web_property_id matches `fact_web_session.session_key`; -1 when it has not arrived. | SESSION_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `web_page_key` | varchar | derived | Hash of feed web_page_id, web_property_id matches `dim_web_page.web_page_key`; -1 when it has not arrived. |  | new |
| `device_key` | varchar | derived | Hash of feed device_id matches `dim_device.device_key`; -1 when it has not arrived. | DEVICE_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. | PRODUCT_KEY | was a number; now a text hash |
| `event_date_key` | integer | derived | YYYYMMDD of feed event_timestamp. | EVENT_DATE_KEY | type was number(8,0) |
| `event_time_key` | integer | derived | HHMMSS of feed event_timestamp. | EVENT_TIME_KEY | type was number(6,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_web_event.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_web_event.is_deleted | Passed through from the latest row. |  | new |
| `event_timestamp` | timestamp_ntz | stg_fact_web_event.event_timestamp | Passed through from the latest row. | EVENT_TIMESTAMP | same |
| `event_name` | varchar(255) | stg_fact_web_event.event_name | Passed through from the latest row. | EVENT_NAME | same |
| `web_event_id` | varchar | stg_fact_web_event.web_event_id | Passed through from the latest row. |  | new |
| `user_pseudo_id` | varchar | stg_fact_web_event.user_pseudo_id | Passed through from the latest row. | USER_PSEUDO_ID | type was varchar(255) |
| `session_id` | varchar | stg_fact_web_event.session_id | Passed through from the latest row. | SESSION_ID | type was varchar(255) |
| `customer_id` | varchar | stg_fact_web_event.customer_id | Passed through from the latest row. |  | new |
| `user_id` | varchar | stg_fact_web_event.user_id | Passed through from the latest row. | USER_ID | type was varchar(255) |
| `page_location` | varchar | stg_fact_web_event.page_location | Passed through from the latest row. | PAGE_LOCATION | same |
| `page_referrer` | varchar | stg_fact_web_event.page_referrer | Passed through from the latest row. | PAGE_REFERRER | same |
| `web_page_id` | varchar | stg_fact_web_event.web_page_id | Passed through from the latest row. |  | new |
| `page_title` | varchar | stg_fact_web_event.page_title | Passed through from the latest row. | PAGE_TITLE | same |
| `device_id` | varchar | stg_fact_web_event.device_id | Passed through from the latest row. |  | new |
| `platform` | varchar(50) | stg_fact_web_event.platform | Passed through from the latest row. | PLATFORM | same |
| `app_info_id` | varchar | stg_fact_web_event.app_info_id | Passed through from the latest row. | APP_INFO_ID | type was varchar(255) |
| `app_info_version` | varchar(100) | stg_fact_web_event.app_info_version | Passed through from the latest row. | APP_INFO_VERSION | same |
| `event_params` | variant | stg_fact_web_event.event_params | Passed through from the latest row. | EVENT_PARAMS | same |
| `engagement_time_msec` | number(18,0) | stg_fact_web_event.engagement_time_msec | Passed through from the latest row. | ENGAGEMENT_TIME_MSEC | same |
| `session_engaged` | number(1,0) | stg_fact_web_event.session_engaged | Passed through from the latest row. | SESSION_ENGAGED | same |
| `page_view_count` | number(10,0) | stg_fact_web_event.page_view_count | Passed through from the latest row. | PAGE_VIEW_COUNT | same |
| `ecommerce_transaction_id` | varchar | stg_fact_web_event.ecommerce_transaction_id | Passed through from the latest row. | ECOMMERCE_TRANSACTION_ID | type was varchar(255) |
| `ecommerce_value` | number(18,2) | stg_fact_web_event.ecommerce_value | Passed through from the latest row. | ECOMMERCE_VALUE | same |
| `ecommerce_tax` | number(18,2) | stg_fact_web_event.ecommerce_tax | Passed through from the latest row. | ECOMMERCE_TAX | same |
| `ecommerce_shipping` | number(18,2) | stg_fact_web_event.ecommerce_shipping | Passed through from the latest row. | ECOMMERCE_SHIPPING | same |
| `ecommerce_currency` | varchar(3) | stg_fact_web_event.ecommerce_currency | Passed through from the latest row. | ECOMMERCE_CURRENCY | same |
| `ecommerce_coupon` | varchar(255) | stg_fact_web_event.ecommerce_coupon | Passed through from the latest row. | ECOMMERCE_COUPON | same |
| `ecommerce_items` | variant | stg_fact_web_event.ecommerce_items | Passed through from the latest row. | ECOMMERCE_ITEMS | same |
| `item_id` | varchar | stg_fact_web_event.item_id | Passed through from the latest row. | ITEM_ID | type was varchar(255) |
| `item_name` | varchar(500) | stg_fact_web_event.item_name | Passed through from the latest row. | ITEM_NAME | same |
| `item_brand` | varchar(255) | stg_fact_web_event.item_brand | Passed through from the latest row. | ITEM_BRAND | same |
| `item_category` | varchar(255) | stg_fact_web_event.item_category | Passed through from the latest row. | ITEM_CATEGORY | same |
| `item_variant` | varchar(255) | stg_fact_web_event.item_variant | Passed through from the latest row. | ITEM_VARIANT | same |
| `item_price` | number(18,2) | stg_fact_web_event.item_price | Passed through from the latest row. | ITEM_PRICE | same |
| `item_quantity` | number(18,2) | stg_fact_web_event.item_quantity | Passed through from the latest row. | ITEM_QUANTITY | same |
| `video_provider` | varchar(100) | stg_fact_web_event.video_provider | Passed through from the latest row. | VIDEO_PROVIDER | same |
| `video_title` | varchar(500) | stg_fact_web_event.video_title | Passed through from the latest row. | VIDEO_TITLE | same |
| `video_url` | varchar | stg_fact_web_event.video_url | Passed through from the latest row. | VIDEO_URL | same |
| `video_current_time` | number(10,2) | stg_fact_web_event.video_current_time | Passed through from the latest row. | VIDEO_CURRENT_TIME | same |
| `video_duration` | number(10,2) | stg_fact_web_event.video_duration | Passed through from the latest row. | VIDEO_DURATION | same |
| `video_percent` | number(5,2) | stg_fact_web_event.video_percent | Passed through from the latest row. | VIDEO_PERCENT | same |
| `scroll_percent_depth` | number(5,2) | stg_fact_web_event.scroll_percent_depth | Passed through from the latest row. | SCROLL_PERCENT_DEPTH | same |
| `file_extension` | varchar(50) | stg_fact_web_event.file_extension | Passed through from the latest row. | FILE_EXTENSION | same |
| `file_name` | varchar(500) | stg_fact_web_event.file_name | Passed through from the latest row. | FILE_NAME | same |
| `link_url` | varchar | stg_fact_web_event.link_url | Passed through from the latest row. | LINK_URL | same |
| `campaign_source` | varchar(255) | stg_fact_web_event.campaign_source | Passed through from the latest row. | CAMPAIGN_SOURCE | same |
| `campaign_medium` | varchar(255) | stg_fact_web_event.campaign_medium | Passed through from the latest row. | CAMPAIGN_MEDIUM | same |
| `campaign_name` | varchar(255) | stg_fact_web_event.campaign_name | Passed through from the latest row. | CAMPAIGN_NAME | same |
| `campaign_term` | varchar(255) | stg_fact_web_event.campaign_term | Passed through from the latest row. | CAMPAIGN_TERM | same |
| `campaign_content` | varchar(255) | stg_fact_web_event.campaign_content | Passed through from the latest row. | CAMPAIGN_CONTENT | same |
| `campaign_id` | varchar | stg_fact_web_event.campaign_id | Passed through from the latest row. | CAMPAIGN_ID | type was varchar(255) |
| `gclid` | varchar(255) | stg_fact_web_event.gclid | Passed through from the latest row. | GCLID | same |
| `event_value_in_usd` | number(18,2) | stg_fact_web_event.event_value_in_usd | Passed through from the latest row. | EVENT_VALUE_IN_USD | same |
| `is_conversion_event` | boolean | stg_fact_web_event.is_conversion_event | Passed through from the latest row. | IS_CONVERSION_EVENT | same |
| `is_key_event` | boolean | stg_fact_web_event.is_key_event | Passed through from the latest row. | IS_KEY_EVENT | same |
| `is_page_view` | boolean | stg_fact_web_event.is_page_view | Passed through from the latest row. | IS_PAGE_VIEW | same |
| `is_ecommerce_event` | boolean | stg_fact_web_event.is_ecommerce_event | Passed through from the latest row. | IS_ECOMMERCE_EVENT | same |
| `is_engagement_event` | boolean | stg_fact_web_event.is_engagement_event | Passed through from the latest row. | IS_ENGAGEMENT_EVENT | same |
| `geo_country` | varchar(100) | stg_fact_web_event.geo_country | Passed through from the latest row. | GEO_COUNTRY | same |
| `geo_region` | varchar(100) | stg_fact_web_event.geo_region | Passed through from the latest row. | GEO_REGION | same |
| `geo_city` | varchar(100) | stg_fact_web_event.geo_city | Passed through from the latest row. | GEO_CITY | same |
| `privacy_info` | variant | stg_fact_web_event.privacy_info | Passed through from the latest row. | PRIVACY_INFO | same |
| `ads_storage_status` | varchar(50) | stg_fact_web_event.ads_storage_status | Passed through from the latest row. | ADS_STORAGE_STATUS | same |
| `analytics_storage_status` | varchar(50) | stg_fact_web_event.analytics_storage_status | Passed through from the latest row. | ANALYTICS_STORAGE_STATUS | same |
| `order_id` | varchar | stg_fact_web_event.order_id | Passed through from the latest row. | ORDER_ID | type was varchar(255) |
| `product_id` | varchar | stg_fact_web_event.product_id | Passed through from the latest row. |  | new |
| `web_property_id` | varchar | stg_fact_web_event.web_property_id | Passed through from the latest row. |  | new |
| `stream_id` | varchar | stg_fact_web_event.stream_id | Passed through from the latest row. | STREAM_ID | type was varchar(50) |
| `source_system` | varchar(50) | stg_fact_web_event.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_web_event.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_web_session

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `session_key` | varchar | derived | md5 of the grain (session_id, web_property_id); empty parts allowed. | SESSION_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `device_key` | varchar | derived | Hash of feed device_id matches `dim_device.device_key`; -1 when it has not arrived. | DEVICE_KEY | was a number; now a text hash |
| `landing_page_key` | varchar | derived | Hash of feed landing_page_id, web_property_id matches `dim_web_page.web_page_key`; -1 when it has not arrived. | LANDING_PAGE_KEY | was a number; now a text hash |
| `exit_page_key` | varchar | derived | Hash of feed exit_page_id, web_property_id matches `dim_web_page.web_page_key`; -1 when it has not arrived. | EXIT_PAGE_KEY | was a number; now a text hash |
| `channel_key` | varchar | derived | Hash of feed channel_id matches `dim_marketing_channel.channel_key`; -1 when it has not arrived. | CHANNEL_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `session_start_date_key` | integer | derived | YYYYMMDD of feed session_start_timestamp. | SESSION_START_DATE_KEY | type was number(8,0) |
| `session_start_time_key` | integer | derived | HHMMSS of feed session_start_timestamp. | SESSION_START_TIME_KEY | type was number(6,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_web_session.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_web_session.is_deleted | Passed through from the latest row. |  | new |
| `session_id` | varchar | stg_fact_web_session.session_id | Passed through from the latest row. | SESSION_ID | type was varchar(255) |
| `user_pseudo_id` | varchar | stg_fact_web_session.user_pseudo_id | Passed through from the latest row. | USER_PSEUDO_ID | type was varchar(255) |
| `ga_session_id` | varchar | stg_fact_web_session.ga_session_id | Passed through from the latest row. | GA_SESSION_ID | type was number(18,0) |
| `session_start_timestamp` | timestamp_ntz | stg_fact_web_session.session_start_timestamp | Passed through from the latest row. | SESSION_START_TIMESTAMP | same |
| `session_end_timestamp` | timestamp_ntz | stg_fact_web_session.session_end_timestamp | Passed through from the latest row. | SESSION_END_TIMESTAMP | same |
| `customer_id` | varchar | stg_fact_web_session.customer_id | Passed through from the latest row. |  | new |
| `device_id` | varchar | stg_fact_web_session.device_id | Passed through from the latest row. |  | new |
| `landing_page_id` | varchar | stg_fact_web_session.landing_page_id | Passed through from the latest row. |  | new |
| `exit_page_id` | varchar | stg_fact_web_session.exit_page_id | Passed through from the latest row. |  | new |
| `channel_id` | varchar | stg_fact_web_session.channel_id | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_web_session.campaign_id | Passed through from the latest row. |  | new |
| `traffic_source` | varchar(255) | stg_fact_web_session.traffic_source | Passed through from the latest row. | TRAFFIC_SOURCE | same |
| `traffic_medium` | varchar(255) | stg_fact_web_session.traffic_medium | Passed through from the latest row. | TRAFFIC_MEDIUM | same |
| `traffic_campaign` | varchar(255) | stg_fact_web_session.traffic_campaign | Passed through from the latest row. | TRAFFIC_CAMPAIGN | same |
| `traffic_content` | varchar(500) | stg_fact_web_session.traffic_content | Passed through from the latest row. | TRAFFIC_CONTENT | same |
| `traffic_term` | varchar(500) | stg_fact_web_session.traffic_term | Passed through from the latest row. | TRAFFIC_TERM | same |
| `gclid` | varchar(255) | stg_fact_web_session.gclid | Passed through from the latest row. | GCLID | same |
| `fbclid` | varchar(255) | stg_fact_web_session.fbclid | Passed through from the latest row. | FBCLID | same |
| `geo_country` | varchar(100) | stg_fact_web_session.geo_country | Passed through from the latest row. | GEO_COUNTRY | same |
| `geo_region` | varchar(100) | stg_fact_web_session.geo_region | Passed through from the latest row. | GEO_REGION | same |
| `geo_city` | varchar(100) | stg_fact_web_session.geo_city | Passed through from the latest row. | GEO_CITY | same |
| `geo_continent` | varchar(50) | stg_fact_web_session.geo_continent | Passed through from the latest row. | GEO_CONTINENT | same |
| `device_category` | varchar(50) | stg_fact_web_session.device_category | Passed through from the latest row. | DEVICE_CATEGORY | same |
| `device_mobile_brand_name` | varchar(100) | stg_fact_web_session.device_mobile_brand_name | Passed through from the latest row. | DEVICE_MOBILE_BRAND_NAME | same |
| `device_mobile_model_name` | varchar(100) | stg_fact_web_session.device_mobile_model_name | Passed through from the latest row. | DEVICE_MOBILE_MODEL_NAME | same |
| `device_operating_system` | varchar(100) | stg_fact_web_session.device_operating_system | Passed through from the latest row. | DEVICE_OPERATING_SYSTEM | same |
| `device_browser` | varchar(100) | stg_fact_web_session.device_browser | Passed through from the latest row. | DEVICE_BROWSER | same |
| `page_views` | number(10,0) | stg_fact_web_session.page_views | Passed through from the latest row. | PAGE_VIEWS | same |
| `unique_pages_viewed` | number(10,0) | stg_fact_web_session.unique_pages_viewed | Passed through from the latest row. | UNIQUE_PAGES_VIEWED | same |
| `screen_views` | number(10,0) | stg_fact_web_session.screen_views | Passed through from the latest row. | SCREEN_VIEWS | same |
| `event_count` | number(10,0) | stg_fact_web_session.event_count | Passed through from the latest row. | EVENT_COUNT | same |
| `engagement_time_msec` | number(18,0) | stg_fact_web_session.engagement_time_msec | Passed through from the latest row. | ENGAGEMENT_TIME_MSEC | same |
| `session_duration_seconds` | number(10,2) | stg_fact_web_session.session_duration_seconds | Passed through from the latest row. | SESSION_DURATION_SECONDS | same |
| `is_engaged_session` | boolean | stg_fact_web_session.is_engaged_session | Passed through from the latest row. | IS_ENGAGED_SESSION | same |
| `is_bounce` | boolean | stg_fact_web_session.is_bounce | Passed through from the latest row. | IS_BOUNCE | same |
| `bounce_rate` | number(5,4) | stg_fact_web_session.bounce_rate | Passed through from the latest row. | BOUNCE_RATE | same |
| `conversion_events` | number(10,0) | stg_fact_web_session.conversion_events | Passed through from the latest row. | CONVERSION_EVENTS | same |
| `key_events` | number(10,0) | stg_fact_web_session.key_events | Passed through from the latest row. | KEY_EVENTS | same |
| `ecommerce_purchase_count` | number(10,0) | stg_fact_web_session.ecommerce_purchase_count | Passed through from the latest row. | ECOMMERCE_PURCHASE_COUNT | same |
| `ecommerce_purchase_revenue` | number(18,2) | stg_fact_web_session.ecommerce_purchase_revenue | Passed through from the latest row. | ECOMMERCE_PURCHASE_REVENUE | same |
| `ecommerce_items_purchased` | number(10,0) | stg_fact_web_session.ecommerce_items_purchased | Passed through from the latest row. | ECOMMERCE_ITEMS_PURCHASED | same |
| `view_item_events` | number(10,0) | stg_fact_web_session.view_item_events | Passed through from the latest row. | VIEW_ITEM_EVENTS | same |
| `add_to_cart_events` | number(10,0) | stg_fact_web_session.add_to_cart_events | Passed through from the latest row. | ADD_TO_CART_EVENTS | same |
| `begin_checkout_events` | number(10,0) | stg_fact_web_session.begin_checkout_events | Passed through from the latest row. | BEGIN_CHECKOUT_EVENTS | same |
| `is_new_user` | boolean | stg_fact_web_session.is_new_user | Passed through from the latest row. | IS_NEW_USER | same |
| `is_returning_user` | boolean | stg_fact_web_session.is_returning_user | Passed through from the latest row. | IS_RETURNING_USER | same |
| `user_lifetime_sessions` | number(10,0) | stg_fact_web_session.user_lifetime_sessions | Passed through from the latest row. | USER_LIFETIME_SESSIONS | same |
| `is_first_touch_session` | boolean | stg_fact_web_session.is_first_touch_session | Passed through from the latest row. | IS_FIRST_TOUCH_SESSION | same |
| `is_last_touch_session` | boolean | stg_fact_web_session.is_last_touch_session | Passed through from the latest row. | IS_LAST_TOUCH_SESSION | same |
| `days_since_last_session` | number(10,0) | stg_fact_web_session.days_since_last_session | Passed through from the latest row. | DAYS_SINCE_LAST_SESSION | same |
| `orders_placed` | number(10,0) | stg_fact_web_session.orders_placed | Passed through from the latest row. | ORDERS_PLACED | same |
| `support_tickets_created` | number(10,0) | stg_fact_web_session.support_tickets_created | Passed through from the latest row. | SUPPORT_TICKETS_CREATED | same |
| `web_property_id` | varchar | stg_fact_web_session.web_property_id | Passed through from the latest row. |  | new |
| `stream_id` | varchar | stg_fact_web_session.stream_id | Passed through from the latest row. | STREAM_ID | type was varchar(50) |
| `source_system` | varchar(50) | stg_fact_web_session.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_web_session.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
