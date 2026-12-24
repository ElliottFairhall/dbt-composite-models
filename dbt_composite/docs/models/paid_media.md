# Paid media models

Last updated: 2026-12-23 · commit 28d0a157d

11 models. Back to the [index](index.md).

### dim_ad__paid_media

Ad (creative) dimension (SCD2). Tracks changes to ad name, status, and creative attributes. ADSET_NAME denormalised for reporting convenience. dbt composite model: Type 2 dimension; key ad_key is a hash of the business key (ad_id, platform); feed INTEGRATED_DB.PAID_MEDIA.stg_dim_ad.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.PAID_MEDIA.stg_dim_ad` |
| Key | `ad_key`, a hash of the business key |
| Business key | `ad_id`, `platform` |
| History table | `ods_ad_paid_media` |
| Durable key | `ad_durable_key`, the same for every version |
| Reports reading it | `dt_creative_performance` |
| Joined from | `fact_ad_performance_daily__paid_media` |
| Joins to | `dim_ad_campaign`, `dim_ad_platform` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `campaign_key` | `dim_ad_campaign` | campaign_id, platform | version in force at event time; domain `paid_media` |
| `platform_key` | `dim_ad_platform` | platform | domain `paid_media` |

Quality rules (warnings, from `meta.dq`): must be filled: `ad_key`, `ad_id`, `platform`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `ad_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `platform_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `ad_id` | varchar | business key |
| `adset_id` | varchar |  |
| `campaign_id` | varchar |  |
| `account_id` | varchar |  |
| `platform` | varchar(30) | business key |
| `ad_name` | varchar(500) |  |
| `status` | varchar(20) |  |
| `creative_type` | varchar(30) |  |
| `headline` | varchar(500) |  |
| `body_text` | varchar(1000) |  |
| `cta` | varchar(50) |  |
| `destination_url` | varchar(1000) |  |
| `creative_id` | varchar |  |
| `adset_name` | varchar(500) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_ad_account__paid_media

Ad account dimension (SCD2). One current row per account per platform. dbt composite model: Type 2 dimension; key account_key is a hash of the business key (account_id, platform); feed INTEGRATED_DB.PAID_MEDIA.stg_dim_ad_account.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.PAID_MEDIA.stg_dim_ad_account` |
| Key | `account_key`, a hash of the business key |
| Business key | `account_id`, `platform` |
| History table | `ods_ad_account_paid_media` |
| Durable key | `account_durable_key`, the same for every version |
| Reports reading it | `dt_campaign_performance`, `dt_creative_performance`, `dt_media_mix_monthly`, `dt_paid_media_campaign_daily`, `dt_paid_media_performance_daily`, `vw_paid_media_platform_summary` |
| Joined from | `dim_ad_campaign`, `fact_ad_performance_daily__paid_media` |
| Joins to | `dim_ad_platform` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `platform_key` | `dim_ad_platform` | platform | domain `paid_media` |

Quality rules (warnings, from `meta.dq`): must be filled: `account_key`, `account_id`, `platform`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `account_key` | derived | added by the model |
| `platform_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `account_id` | varchar | business key |
| `platform` | varchar(30) | business key |
| `account_name` | varchar(255) |  |
| `currency` | varchar(3) |  |
| `timezone` | varchar(50) |  |
| `status` | varchar(20) |  |
| `business_id` | varchar |  |
| `spend_cap` | number(18,2) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_ad_campaign

Ad campaign dimension (SCD2). Tracks changes to campaign name, status, objective, and budget. dbt composite model: Type 2 dimension; key campaign_key is a hash of the business key (campaign_id, platform); feed INTEGRATED_DB.PAID_MEDIA.stg_dim_ad_campaign.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.PAID_MEDIA.stg_dim_ad_campaign` |
| Key | `campaign_key`, a hash of the business key |
| Business key | `campaign_id`, `platform` |
| History table | `ods_ad_campaign` |
| Durable key | `campaign_durable_key`, the same for every version |
| Reports reading it | `dt_campaign_performance`, `dt_creative_performance`, `dt_media_mix_monthly`, `dt_paid_media_campaign_daily` |
| Joined from | `dim_ad__paid_media`, `fact_ad_performance_daily__paid_media` |
| Joins to | `dim_ad_account__paid_media`, `dim_ad_platform` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `account_key` | `dim_ad_account__paid_media` | account_id, platform | version in force at event time; domain `paid_media` |
| `platform_key` | `dim_ad_platform` | platform | domain `paid_media` |

Quality rules (warnings, from `meta.dq`): must be filled: `campaign_key`, `campaign_id`, `platform`; `start_date` not after `end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `campaign_key` | derived | added by the model |
| `account_key` | derived | added by the model |
| `platform_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `campaign_id` | varchar | business key |
| `account_id` | varchar |  |
| `platform` | varchar(30) | business key |
| `campaign_name` | varchar(500) |  |
| `objective` | varchar(50) |  |
| `status` | varchar(20) |  |
| `budget_type` | varchar(20) |  |
| `budget_daily` | number(18,2) |  |
| `budget_lifetime` | number(18,2) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `bid_strategy` | varchar(50) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_ad_platform

Static platform lookup dimension. One row per paid media platform. Seeded by SP_LOAD_DIM_AD_PLATFORM. No SCD2 — platform metadata changes are overwritten in place. dbt composite model: table built by its own SQL.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |
| Joined from | `dim_ad__paid_media`, `dim_ad_account__paid_media`, `dim_ad_campaign`, `fact_ad_performance_daily__paid_media` |

Quality rules (warnings, from `meta.dq`): must be filled: `platform_key`, `platform`; `platform_category` one of social, search.

### fact_ad_performance_daily__paid_media

Daily ad performance fact. Mutable — re-stated rows from platforms are upserted on (REPORT_DATE, AD_ID, PLATFORM). Computed efficiency metrics (CTR, CPC, CPM, ROAS) calculated at load time. dbt composite model: Fact; key ad_perf_key is a hash of the grain (report_date, ad_id, platform); feed INTEGRATED_DB.PAID_MEDIA.stg_fact_ad_performance_daily.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PAID_MEDIA.stg_fact_ad_performance_daily` |
| Key | `ad_perf_key`, a hash of the grain |
| Grain | `report_date`, `ad_id`, `platform` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_campaign_performance`, `dt_creative_performance`, `dt_media_mix_monthly`, `dt_paid_media_campaign_daily`, `dt_paid_media_performance_daily`, `vw_paid_media_platform_summary` |
| Joins to | `dim_ad__paid_media`, `dim_ad_account__paid_media`, `dim_ad_campaign`, `dim_ad_platform` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `ad_key` | `dim_ad__paid_media` | ad_id, platform | version in force at event time; domain `paid_media` |
| `campaign_key` | `dim_ad_campaign` | campaign_id, platform | version in force at event time; domain `paid_media` |
| `account_key` | `dim_ad_account__paid_media` | account_id, platform | version in force at event time; domain `paid_media` |
| `platform_key` | `dim_ad_platform` | platform | domain `paid_media` |

Derived columns: `date_key`, `cpa`, `cpc`, `cpm`, `ctr`, `roas`, `video_completion_rate`.

Quality rules (warnings, from `meta.dq`): must be filled: `ad_perf_key`, `report_date`, `ad_id`, `platform`; zero or more: `impressions`, `clicks`, `spend`, `conversions`, `video_views`, `video_completions`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `ad_perf_key` | derived | added by the model |
| `ad_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `account_key` | derived | added by the model |
| `platform_key` | derived | added by the model |
| `date_key` | derived | added by the model |
| `cpa` | derived | added by the model |
| `cpc` | derived | added by the model |
| `cpm` | derived | added by the model |
| `ctr` | derived | added by the model |
| `roas` | derived | added by the model |
| `video_completion_rate` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `report_date` | date | business key |
| `ad_id` | varchar | business key |
| `platform` | varchar(30) | business key |
| `adset_id` | varchar |  |
| `campaign_id` | varchar |  |
| `account_id` | varchar |  |
| `impressions` | number(18,0) |  |
| `clicks` | number(18,0) |  |
| `spend` | number(18,2) |  |
| `conversions` | number(18,0) |  |
| `conversion_value` | number(18,2) |  |
| `reach` | number(18,0) |  |
| `frequency` | number(10,4) |  |
| `video_views` | number(18,0) |  |
| `video_completions` | number(18,0) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### ods_ad_account_paid_media

History of the ad account paid media: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_ad_account_paid_media.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_ad_account_paid_media` |

### ods_ad_campaign

History of the ad campaign: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_ad_campaign.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_ad_campaign` |

### ods_ad_paid_media

History of the ad paid media: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_ad_paid_media.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_ad_paid_media` |

### stg_ad_account_paid_media

Staging view of ad account paid media: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.PAID_MEDIA.stg_dim_ad_account` |
| Business key | `account_id`, `platform` |
| Left out of history | `load_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `account_id` | varchar | business key |
| `platform` | varchar(30) | business key |
| `account_name` | varchar(255) |  |
| `currency` | varchar(3) |  |
| `timezone` | varchar(50) |  |
| `status` | varchar(20) |  |
| `business_id` | varchar |  |
| `spend_cap` | number(18,2) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### stg_ad_campaign

Staging view of ad campaign: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.PAID_MEDIA.stg_dim_ad_campaign` |
| Business key | `campaign_id`, `platform` |
| Left out of history | `load_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `campaign_id` | varchar | business key |
| `account_id` | varchar |  |
| `platform` | varchar(30) | business key |
| `campaign_name` | varchar(500) |  |
| `objective` | varchar(50) |  |
| `status` | varchar(20) |  |
| `budget_type` | varchar(20) |  |
| `budget_daily` | number(18,2) |  |
| `budget_lifetime` | number(18,2) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `bid_strategy` | varchar(50) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### stg_ad_paid_media

Staging view of ad paid media: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.PAID_MEDIA.stg_dim_ad` |
| Business key | `ad_id`, `platform` |
| Left out of history | `load_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `ad_id` | varchar | business key |
| `adset_id` | varchar |  |
| `campaign_id` | varchar |  |
| `account_id` | varchar |  |
| `platform` | varchar(30) | business key |
| `ad_name` | varchar(500) |  |
| `status` | varchar(20) |  |
| `creative_type` | varchar(30) |  |
| `headline` | varchar(500) |  |
| `body_text` | varchar(1000) |  |
| `cta` | varchar(50) |  |
| `destination_url` | varchar(1000) |  |
| `creative_id` | varchar |  |
| `adset_name` | varchar(500) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>
