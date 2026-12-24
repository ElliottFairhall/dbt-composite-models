# Paid media data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_ad__paid_media

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `ad_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `ad_durable_key` | varchar | durable key | The same for every version of one ad. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | Current version flag |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff of tracked attributes: AD_NAME, STATUS, CREATIVE_TYPE, HEADLINE, CTA |  |
| `campaign_key` | varchar | link | FK to PAID_MEDIA.DIM_AD_CAMPAIGN Text hash in the composite models; -1 when unknown. |  |
| `platform_key` | varchar | link | FK to PAID_MEDIA.DIM_AD_PLATFORM Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `ad_id` | varchar | business key | Natural key from source platform | must be filled |
| `adset_id` | varchar | attribute | Ad set natural key (denormalised) |  |
| `campaign_id` | varchar | link source | Campaign natural key (denormalised) |  |
| `account_id` | varchar | attribute | Business identifier of the ad account the ad belongs to; used to find the account's key. |  |
| `platform` | varchar(30) | business key | Platform identifier | must be filled |
| `ad_name` | varchar(500) | attribute | Ad display name |  |
| `status` | varchar(20) | attribute | Ad status: active \| paused \| deleted \| archived \| disapproved |  |
| `creative_type` | varchar(30) | attribute | Creative format: image \| video \| carousel \| collection \| responsive \| text \| app |  |
| `headline` | varchar(500) | attribute | Primary headline text |  |
| `body_text` | varchar(1000) | attribute | Body/description copy |  |
| `cta` | varchar(50) | attribute | Call-to-action label |  |
| `destination_url` | varchar(1000) | attribute | Final destination URL |  |
| `creative_id` | varchar | attribute | Creative/asset ID for deduplication across variants |  |
| `adset_name` | varchar(500) | attribute | Ad set/group name (denormalised) |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Origin platform identifier |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_ad_account__paid_media

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `account_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `account_durable_key` | varchar | durable key | The same for every version of one account. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | Current version flag |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff of tracked attributes: ACCOUNT_NAME, STATUS, SPEND_CAP |  |
| `platform_key` | varchar | link | FK to PAID_MEDIA.DIM_AD_PLATFORM Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `account_id` | varchar | business key | Natural key from source platform | must be filled |
| `platform` | varchar(30) | business key | Platform identifier | must be filled |
| `account_name` | varchar(255) | attribute | Ad account display name |  |
| `currency` | varchar(3) | attribute | ISO 4217 billing currency code |  |
| `timezone` | varchar(50) | attribute | Account timezone |  |
| `status` | varchar(20) | attribute | Account status: active \| disabled \| unsettled |  |
| `business_id` | varchar | attribute | Parent business or MCC account ID |  |
| `spend_cap` | number(18,2) | attribute | Total spend cap (NULL = unlimited) |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Origin platform identifier |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_ad_campaign

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `campaign_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `campaign_durable_key` | varchar | durable key | The same for every version of one campaign. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | Current version flag |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff of tracked attributes: CAMPAIGN_NAME, STATUS, OBJECTIVE, BUDGET_DAILY, BID_STRATEGY |  |
| `account_key` | varchar | link | FK to PAID_MEDIA.DIM_AD_ACCOUNT Text hash in the composite models; -1 when unknown. |  |
| `platform_key` | varchar | link | FK to PAID_MEDIA.DIM_AD_PLATFORM Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `campaign_id` | varchar | business key | Natural key from source platform | must be filled |
| `account_id` | varchar | link source | Ad account natural key (denormalised) |  |
| `platform` | varchar(30) | business key | Platform identifier | must be filled |
| `campaign_name` | varchar(500) | attribute | Campaign display name |  |
| `objective` | varchar(50) | attribute | Campaign objective |  |
| `status` | varchar(20) | attribute | Campaign status: active \| paused \| deleted \| archived |  |
| `budget_type` | varchar(20) | attribute | Budget type: daily \| lifetime |  |
| `budget_daily` | number(18,2) | attribute | Daily budget amount |  |
| `budget_lifetime` | number(18,2) | attribute | Lifetime budget amount |  |
| `start_date` | date | attribute | Campaign start date | not after end_date |
| `end_date` | date | attribute | Campaign end date | not before start_date |
| `bid_strategy` | varchar(50) | attribute | Bid strategy |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Origin platform identifier |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_ad_platform

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |

## fact_ad_performance_daily__paid_media

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `ad_perf_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `ad_key` | varchar | link | FK to PAID_MEDIA.DIM_AD Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to PAID_MEDIA.DIM_AD_CAMPAIGN Text hash in the composite models; -1 when unknown. |  |
| `account_key` | varchar | link | FK to PAID_MEDIA.DIM_AD_ACCOUNT Text hash in the composite models; -1 when unknown. |  |
| `platform_key` | varchar | link | FK to PAID_MEDIA.DIM_AD_PLATFORM Text hash in the composite models; -1 when unknown. |  |
| `date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `cpa` | expression | calculated | Cost per acquisition: DIV0(SPEND, CONVERSIONS) |  |
| `cpc` | expression | calculated | Cost per click: DIV0(SPEND, CLICKS) |  |
| `cpm` | expression | calculated | Cost per mille: DIV0(SPEND * 1000, IMPRESSIONS) |  |
| `ctr` | expression | calculated | Click-through rate: DIV0(CLICKS, IMPRESSIONS) |  |
| `roas` | expression | calculated | Return on ad spend: DIV0(CONVERSION_VALUE, SPEND) |  |
| `video_completion_rate` | expression | calculated | Video completion rate: DIV0(VIDEO_COMPLETIONS, VIDEO_VIEWS) |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `report_date` | date | business key | Performance report date (natural key component) | must be filled |
| `ad_id` | varchar | business key | Ad natural key (denormalised for deduplication) | must be filled |
| `platform` | varchar(30) | business key | Platform identifier (first-class reporting dimension) | must be filled |
| `adset_id` | varchar | attribute | Business identifier of the ad set the performance belongs to. |  |
| `campaign_id` | varchar | link source | Business identifier of the ad campaign; used to find `campaign_key`. |  |
| `account_id` | varchar | link source | Business identifier of the ad account; used to find `account_key`. |  |
| `impressions` | number(18,0) | attribute | Total impressions | zero or more |
| `clicks` | number(18,0) | attribute | Total link clicks | zero or more |
| `spend` | number(18,2) | attribute | Total spend in account currency | zero or more |
| `conversions` | number(18,0) | attribute | Total tracked conversions | zero or more |
| `conversion_value` | number(18,2) | attribute | Total conversion value (revenue attributed) |  |
| `reach` | number(18,0) | attribute | Unique users reached |  |
| `frequency` | number(10,4) | attribute | Average impressions per unique user |  |
| `video_views` | number(18,0) | attribute | Total video views | zero or more |
| `video_completions` | number(18,0) | attribute | Total video play-to-completions | zero or more |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Origin platform identifier |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
