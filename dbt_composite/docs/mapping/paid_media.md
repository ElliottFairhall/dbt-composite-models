# Paid media source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_ad__paid_media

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
| `campaign_key` | varchar | derived | Hash of feed campaign_id, platform finds the `dim_ad_campaign` current version; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `platform_key` | varchar | derived | Hash of feed platform matches `dim_ad_platform.platform_key`; -1 when it has not arrived. | PLATFORM_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_ad.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_ad.is_deleted | Passed through from the version's history row. |  | new |
| `ad_id` | varchar | stg_dim_ad.ad_id | Passed through from the version's history row. | AD_ID | type was varchar(100) |
| `adset_id` | varchar | stg_dim_ad.adset_id | Passed through from the version's history row. | ADSET_ID | type was varchar(100) |
| `campaign_id` | varchar | stg_dim_ad.campaign_id | Passed through from the version's history row. | CAMPAIGN_ID | type was varchar(100) |
| `account_id` | varchar | stg_dim_ad.account_id | Passed through from the version's history row. |  | new |
| `platform` | varchar(30) | stg_dim_ad.platform | Passed through from the version's history row. | PLATFORM | same |
| `ad_name` | varchar(500) | stg_dim_ad.ad_name | Passed through from the version's history row. | AD_NAME | same |
| `status` | varchar(20) | stg_dim_ad.status | Passed through from the version's history row. | STATUS | same |
| `creative_type` | varchar(30) | stg_dim_ad.creative_type | Passed through from the version's history row. | CREATIVE_TYPE | same |
| `headline` | varchar(500) | stg_dim_ad.headline | Passed through from the version's history row. | HEADLINE | same |
| `body_text` | varchar(1000) | stg_dim_ad.body_text | Passed through from the version's history row. | BODY_TEXT | same |
| `cta` | varchar(50) | stg_dim_ad.cta | Passed through from the version's history row. | CTA | same |
| `destination_url` | varchar(1000) | stg_dim_ad.destination_url | Passed through from the version's history row. | DESTINATION_URL | same |
| `creative_id` | varchar | stg_dim_ad.creative_id | Passed through from the version's history row. | CREATIVE_ID | type was varchar(100) |
| `adset_name` | varchar(500) | stg_dim_ad.adset_name | Passed through from the version's history row. | ADSET_NAME | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_ad.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_ad.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_ad.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_ad_account__paid_media

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `account_key` | varchar | derived | md5 of the version's row key and its valid_from. | ACCOUNT_KEY | was a number; now a text hash |
| `account_durable_key` | varchar | derived | md5 of the business key (account_id, platform). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `platform_key` | varchar | derived | Hash of feed platform matches `dim_ad_platform.platform_key`; -1 when it has not arrived. | PLATFORM_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_ad_account.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_ad_account.is_deleted | Passed through from the version's history row. |  | new |
| `account_id` | varchar | stg_dim_ad_account.account_id | Passed through from the version's history row. | ACCOUNT_ID | type was varchar(100) |
| `platform` | varchar(30) | stg_dim_ad_account.platform | Passed through from the version's history row. | PLATFORM | same |
| `account_name` | varchar(255) | stg_dim_ad_account.account_name | Passed through from the version's history row. | ACCOUNT_NAME | same |
| `currency` | varchar(3) | stg_dim_ad_account.currency | Passed through from the version's history row. | CURRENCY | same |
| `timezone` | varchar(50) | stg_dim_ad_account.timezone | Passed through from the version's history row. | TIMEZONE | same |
| `status` | varchar(20) | stg_dim_ad_account.status | Passed through from the version's history row. | STATUS | same |
| `business_id` | varchar | stg_dim_ad_account.business_id | Passed through from the version's history row. | BUSINESS_ID | type was varchar(100) |
| `spend_cap` | number(18,2) | stg_dim_ad_account.spend_cap | Passed through from the version's history row. | SPEND_CAP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_ad_account.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_ad_account.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_ad_account.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_ad_campaign

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `campaign_key` | varchar | derived | md5 of the version's row key and its valid_from. | CAMPAIGN_KEY | was a number; now a text hash |
| `campaign_durable_key` | varchar | derived | md5 of the business key (campaign_id, platform). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `account_key` | varchar | derived | Hash of feed account_id, platform finds the `dim_ad_account__paid_media` current version; -1 when it has not arrived. | ACCOUNT_KEY | was a number; now a text hash |
| `platform_key` | varchar | derived | Hash of feed platform matches `dim_ad_platform.platform_key`; -1 when it has not arrived. | PLATFORM_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_ad_campaign.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_ad_campaign.is_deleted | Passed through from the version's history row. |  | new |
| `campaign_id` | varchar | stg_dim_ad_campaign.campaign_id | Passed through from the version's history row. | CAMPAIGN_ID | type was varchar(100) |
| `account_id` | varchar | stg_dim_ad_campaign.account_id | Passed through from the version's history row. | ACCOUNT_ID | type was varchar(100) |
| `platform` | varchar(30) | stg_dim_ad_campaign.platform | Passed through from the version's history row. | PLATFORM | same |
| `campaign_name` | varchar(500) | stg_dim_ad_campaign.campaign_name | Passed through from the version's history row. | CAMPAIGN_NAME | same |
| `objective` | varchar(50) | stg_dim_ad_campaign.objective | Passed through from the version's history row. | OBJECTIVE | same |
| `status` | varchar(20) | stg_dim_ad_campaign.status | Passed through from the version's history row. | STATUS | same |
| `budget_type` | varchar(20) | stg_dim_ad_campaign.budget_type | Passed through from the version's history row. | BUDGET_TYPE | same |
| `budget_daily` | number(18,2) | stg_dim_ad_campaign.budget_daily | Passed through from the version's history row. | BUDGET_DAILY | same |
| `budget_lifetime` | number(18,2) | stg_dim_ad_campaign.budget_lifetime | Passed through from the version's history row. | BUDGET_LIFETIME | same |
| `start_date` | date | stg_dim_ad_campaign.start_date | Passed through from the version's history row. | START_DATE | same |
| `end_date` | date | stg_dim_ad_campaign.end_date | Passed through from the version's history row. | END_DATE | same |
| `bid_strategy` | varchar(50) | stg_dim_ad_campaign.bid_strategy | Passed through from the version's history row. | BID_STRATEGY | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_ad_campaign.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_ad_campaign.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_ad_campaign.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_ad_platform

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |

## fact_ad_performance_daily__paid_media

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `ad_perf_key` | varchar | derived | md5 of the grain (report_date, ad_id, platform); empty parts allowed. | AD_PERF_KEY | was a number; now a text hash |
| `ad_key` | varchar | derived | Hash of feed ad_id, platform finds the `dim_ad__paid_media` version in force at the event time; -1 when it has not arrived. | AD_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id, platform finds the `dim_ad_campaign` version in force at the event time; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `account_key` | varchar | derived | Hash of feed account_id, platform finds the `dim_ad_account__paid_media` version in force at the event time; -1 when it has not arrived. | ACCOUNT_KEY | was a number; now a text hash |
| `platform_key` | varchar | derived | Hash of feed platform matches `dim_ad_platform.platform_key`; -1 when it has not arrived. | PLATFORM_KEY | was a number; now a text hash |
| `date_key` | integer | derived | YYYYMMDD of feed report_date. | DATE_KEY | type was number(38,0) |
| `cpa` | expression | derived | See the model SQL. | CPA | type was number(14,4) |
| `cpc` | expression | derived | See the model SQL. | CPC | type was number(12,4) |
| `cpm` | expression | derived | See the model SQL. | CPM | type was number(12,4) |
| `ctr` | expression | derived | See the model SQL. | CTR | type was number(10,6) |
| `roas` | expression | derived | See the model SQL. | ROAS | type was number(12,4) |
| `video_completion_rate` | expression | derived | See the model SQL. | VIDEO_COMPLETION_RATE | type was number(10,6) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_ad_performance_daily.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_ad_performance_daily.is_deleted | Passed through from the latest row. |  | new |
| `report_date` | date | stg_fact_ad_performance_daily.report_date | Passed through from the latest row. | REPORT_DATE | same |
| `ad_id` | varchar | stg_fact_ad_performance_daily.ad_id | Passed through from the latest row. | AD_ID | type was varchar(100) |
| `platform` | varchar(30) | stg_fact_ad_performance_daily.platform | Passed through from the latest row. | PLATFORM | same |
| `adset_id` | varchar | stg_fact_ad_performance_daily.adset_id | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_ad_performance_daily.campaign_id | Passed through from the latest row. |  | new |
| `account_id` | varchar | stg_fact_ad_performance_daily.account_id | Passed through from the latest row. |  | new |
| `impressions` | number(18,0) | stg_fact_ad_performance_daily.impressions | Passed through from the latest row. | IMPRESSIONS | same |
| `clicks` | number(18,0) | stg_fact_ad_performance_daily.clicks | Passed through from the latest row. | CLICKS | same |
| `spend` | number(18,2) | stg_fact_ad_performance_daily.spend | Passed through from the latest row. | SPEND | same |
| `conversions` | number(18,0) | stg_fact_ad_performance_daily.conversions | Passed through from the latest row. | CONVERSIONS | same |
| `conversion_value` | number(18,2) | stg_fact_ad_performance_daily.conversion_value | Passed through from the latest row. | CONVERSION_VALUE | same |
| `reach` | number(18,0) | stg_fact_ad_performance_daily.reach | Passed through from the latest row. | REACH | same |
| `frequency` | number(10,4) | stg_fact_ad_performance_daily.frequency | Passed through from the latest row. | FREQUENCY | same |
| `video_views` | number(18,0) | stg_fact_ad_performance_daily.video_views | Passed through from the latest row. | VIDEO_VIEWS | same |
| `video_completions` | number(18,0) | stg_fact_ad_performance_daily.video_completions | Passed through from the latest row. | VIDEO_COMPLETIONS | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_ad_performance_daily.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_fact_ad_performance_daily.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_ad_performance_daily.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
