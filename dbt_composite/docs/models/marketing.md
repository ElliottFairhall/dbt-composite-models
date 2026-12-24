# Marketing models

Last updated: 2026-12-23 · commit 28d0a157d

34 models. Back to the [index](index.md).

### dim_ad__marketing

Individual ad dimension (SCD2) tracking creative content, targeting, and performance. Lowest grain in ad hierarchy: Campaign → Ad Set → Ad. Links to FACT_AD_PERFORMANCE_DAILY for daily metrics. dbt composite model: Type 2 dimension; key ad_key is a hash of the business key (ad_id, platform); feed INTEGRATED_DB.MARKETING.stg_dim_ad.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_ad` |
| Key | `ad_key`, a hash of the business key |
| Business key | `ad_id`, `platform` |
| History table | `ods_ad_marketing` |
| Durable key | `ad_durable_key`, the same for every version |
| Joined from | `fact_ad_performance_daily__marketing`, `fact_attribution_touchpoint` |
| Joins to | `dim_ad_set`, `dim_campaign`, `dim_creative` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `ad_set_key` | `dim_ad_set` | ad_set_id, platform | version in force at event time; domain `marketing` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `creative_key` | `dim_creative` | creative_id | version in force at event time; domain `marketing` |

Quality rules (warnings, from `meta.dq`): must be filled: `ad_key`, `ad_id`, `platform`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `ad_key` | derived | added by the model |
| `ad_set_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `creative_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `ad_id` | varchar | business key |
| `ad_name` | varchar(500) |  |
| `platform` | varchar(50) | business key |
| `ad_set_id` | varchar |  |
| `campaign_id` | varchar |  |
| `creative_id` | varchar |  |
| `ad_status` | varchar(50) |  |
| `ad_format` | varchar(100) |  |
| `ad_type` | varchar(100) |  |
| `headline` | varchar(1000) |  |
| `description` | varchar |  |
| `call_to_action` | varchar(100) |  |
| `display_url` | varchar(500) |  |
| `final_url` | varchar |  |
| `tracking_template` | varchar |  |
| `utm_source` | varchar(100) |  |
| `utm_medium` | varchar(100) |  |
| `utm_campaign` | varchar(255) |  |
| `utm_content` | varchar(255) |  |
| `utm_term` | varchar(255) |  |
| `review_status` | varchar(50) |  |
| `rejection_reason` | varchar |  |
| `policy_violations` | varchar |  |
| `source_system` | varchar(100) |  |
| `source_system_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### dim_ad_account__marketing

Advertising account dimension (SCD2) for multi-platform digital marketing (Facebook, Google, LinkedIn). Tracks account status and configuration changes. Links to FACT_AD_PERFORMANCE_DAILY for ad spend and revenue metrics. dbt composite model: Type 2 dimension; key ad_account_key is a hash of the business key (ad_account_id, platform); feed INTEGRATED_DB.MARKETING.stg_dim_ad_account.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_ad_account` |
| Key | `ad_account_key`, a hash of the business key |
| Business key | `ad_account_id`, `platform` |
| History table | `ods_ad_account_marketing` |
| Durable key | `ad_account_durable_key`, the same for every version |
| Joined from | `dim_ad_set`, `dim_audience`, `fact_ad_performance_daily__marketing`, `fact_attribution_touchpoint` |

Quality rules (warnings, from `meta.dq`): must be filled: `ad_account_key`, `ad_account_id`, `platform`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `ad_account_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `ad_account_id` | varchar | business key |
| `ad_account_name` | varchar(255) |  |
| `platform` | varchar(50) | business key |
| `account_status` | varchar(50) |  |
| `currency_code` | varchar(3) |  |
| `time_zone` | varchar(100) |  |
| `account_type` | varchar(50) |  |
| `business_name` | varchar(255) |  |
| `business_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_ad_set

Ad set/ad group dimension (SCD2) tracking targeting criteria, budgets, and bid strategies. Links campaigns to individual ads with hierarchical relationship: Campaign → Ad Set → Ad. dbt composite model: Type 2 dimension; key ad_set_key is a hash of the business key (ad_set_id, platform); feed INTEGRATED_DB.MARKETING.stg_dim_ad_set.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_ad_set` |
| Key | `ad_set_key`, a hash of the business key |
| Business key | `ad_set_id`, `platform` |
| History table | `ods_ad_set` |
| Durable key | `ad_set_durable_key`, the same for every version |
| Joined from | `dim_ad__marketing`, `fact_ad_performance_daily__marketing` |
| Joins to | `dim_ad_account__marketing`, `dim_campaign` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `ad_account_key` | `dim_ad_account__marketing` | ad_account_id, platform | version in force at event time; domain `marketing` |

Quality rules (warnings, from `meta.dq`): must be filled: `ad_set_key`, `ad_set_id`, `platform`; `start_date` not after `end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `ad_set_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `ad_account_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `ad_set_id` | varchar | business key |
| `ad_set_name` | varchar(255) |  |
| `platform` | varchar(50) | business key |
| `campaign_id` | varchar |  |
| `ad_account_id` | varchar |  |
| `ad_set_status` | varchar(50) |  |
| `ad_set_type` | varchar(50) |  |
| `objective` | varchar(100) |  |
| `bid_strategy` | varchar(100) |  |
| `bid_amount` | number(10,2) |  |
| `daily_budget` | number(10,2) |  |
| `lifetime_budget` | number(10,2) |  |
| `budget_type` | varchar(50) |  |
| `targeting_spec` | variant |  |
| `geo_locations` | varchar |  |
| `age_min` | number(3,0) |  |
| `age_max` | number(3,0) |  |
| `gender` | varchar(20) |  |
| `device_platforms` | varchar(100) |  |
| `placements` | varchar |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `source_system` | varchar(100) |  |
| `source_system_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### dim_audience

Audience/targeting list dimension (SCD2) for custom audiences, lookalikes, and retargeting segments across advertising platforms. Tracks audience size and status changes over time. Used in ad set targeting configuration. dbt composite model: Type 2 dimension; key audience_key is a hash of the business key (audience_id, platform); feed INTEGRATED_DB.MARKETING.stg_dim_audience.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_audience` |
| Key | `audience_key`, a hash of the business key |
| Business key | `audience_id`, `platform` |
| History table | `ods_audience` |
| Durable key | `audience_durable_key`, the same for every version |
| Joins to | `dim_ad_account__marketing` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `ad_account_key` | `dim_ad_account__marketing` | ad_account_id, platform | version in force at event time; domain `marketing` |
| `source_audience_key` | `dim_audience` (durable key) | source_audience_id, platform | parent or manager |

Quality rules (warnings, from `meta.dq`): must be filled: `audience_key`, `audience_id`, `platform`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `audience_key` | derived | added by the model |
| `ad_account_key` | derived | added by the model |
| `source_audience_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `audience_id` | varchar | business key |
| `audience_name` | varchar(500) |  |
| `platform` | varchar(50) | business key |
| `ad_account_id` | varchar |  |
| `audience_type` | varchar(100) |  |
| `audience_sub_type` | varchar(100) |  |
| `audience_status` | varchar(50) |  |
| `approximate_size` | number(18,0) |  |
| `size_lower_bound` | number(18,0) |  |
| `size_upper_bound` | number(18,0) |  |
| `definition` | variant |  |
| `description` | varchar |  |
| `rule_summary` | varchar |  |
| `source_audience_id` | varchar |  |
| `lookalike_percentage` | number(5,2) |  |
| `seed_list_size` | number(18,0) |  |
| `data_source` | varchar(100) |  |
| `retention_days` | number(5,0) |  |
| `is_matched_to_customers` | boolean |  |
| `match_rate_pct` | number(5,2) |  |
| `created_date` | date |  |
| `last_updated_date` | date |  |
| `source_system` | varchar(100) |  |
| `source_system_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### dim_creative

SCD2 creative asset dimension: one row per version of each creative. Links campaigns to media metadata for performance analysis. IS_CURRENT/EFFECTIVE_FROM_DATE/EFFECTIVE_TO_DATE/MD5_HASH implement Type 2 history. dbt composite model: Type 2 dimension; key creative_key is a hash of the business key (creative_id); feed INTEGRATED_DB.MARKETING.stg_dim_creative.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_creative` |
| Key | `creative_key`, a hash of the business key |
| Business key | `creative_id` |
| History table | `ods_creative` |
| Durable key | `creative_durable_key`, the same for every version |
| Joined from | `dim_ad__marketing`, `fact_customer_touchpoint`, `fact_digital_interaction` |
| Joins to | `dim_campaign` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `creative_key`, `creative_id`; `start_date` not after `end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `creative_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `creative_id` | varchar | business key |
| `campaign_id` | varchar |  |
| `creative_name` | varchar(255) |  |
| `creative_type` | varchar(50) |  |
| `media_format` | varchar(50) |  |
| `cta_text` | varchar(100) |  |
| `language` | varchar(20) |  |
| `brand_tone` | varchar(50) |  |
| `color_palette` | varchar(100) |  |
| `primary_color_hex` | varchar(7) |  |
| `secondary_color_hex` | varchar(7) |  |
| `asset_url` | string |  |
| `platform` | varchar(50) |  |
| `creative_objective` | varchar(50) |  |
| `a_b_test_group` | varchar(50) |  |
| `copy_hash` | varchar(64) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `is_active` | boolean |  |
| `compliance_status` | varchar(50) |  |
| `created_by` | varchar(100) |  |
| `updated_by` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_marketing_channel

Dimension table for marketing channels and platforms. dbt composite model: Type 1 dimension; key channel_key is a hash of the business key (channel_name); feed INTEGRATED_DB.MARKETING.stg_dim_marketing_channel.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_marketing_channel` |
| Key | `channel_key`, a hash of the business key |
| Business key | `channel_name` |
| Joined from | `fact_attribution_touchpoint`, `fact_email_send`, `fact_marketing_spend_daily`, `fact_web_session` |

Quality rules (warnings, from `meta.dq`): must be filled: `channel_key`, `channel_name`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `channel_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `channel_name` | varchar(100) | business key |
| `channel_category` | varchar(50) |  |
| `platform` | varchar(50) |  |
| `medium` | varchar(50) |  |
| `is_paid` | boolean |  |
| `created_timestamp` | timestamp_ntz |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### dim_offer

Offer/promotion catalog dimension for analysing incentives, eligibility, and stacking rules. dbt composite model: Type 2 dimension; key offer_key is a hash of the business key (offer_id); feed INTEGRATED_DB.MARKETING.stg_dim_offer.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_offer` |
| Key | `offer_key`, a hash of the business key |
| Business key | `offer_id` |
| History table | `ods_offer` |
| Durable key | `offer_durable_key`, the same for every version |
| Joined from | `fact_customer_feedback`, `fact_customer_touchpoint`, `fact_digital_interaction` |

Quality rules (warnings, from `meta.dq`): must be filled: `offer_key`, `offer_id`; `start_date` not after `end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `offer_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `offer_id` | varchar | business key |
| `offer_name` | varchar(255) |  |
| `offer_type` | varchar(50) |  |
| `offer_category` | varchar(50) |  |
| `offer_description` | string |  |
| `min_purchase_amount` | number(12,2) |  |
| `max_discount_amount` | number(12,2) |  |
| `discount_percent` | number(6,3) |  |
| `discount_amount` | number(12,2) |  |
| `points_multiplier` | number(6,2) |  |
| `channel_restriction` | varchar(100) |  |
| `location_restriction` | varchar(255) |  |
| `audience_segment` | varchar(100) |  |
| `coupon_code_pattern` | varchar(100) |  |
| `stacking_rule` | varchar(100) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `is_stackable` | boolean |  |
| `is_limited_use` | boolean |  |
| `max_uses_per_customer` | number(6,0) |  |
| `global_redemption_cap` | number(12,0) |  |
| `legal_disclaimer` | string |  |
| `created_by` | varchar(100) |  |
| `updated_by` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_web_event

Web analytics event definition dimension. Links to FACT_WEB_EVENT for event-level analytics and conversion tracking. Supports both standard and custom events. dbt composite model: Type 1 dimension; key web_event_key is a hash of the business key (event_name, web_property_id); feed INTEGRATED_DB.MARKETING.stg_dim_web_event.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_web_event` |
| Key | `web_event_key`, a hash of the business key |
| Business key | `event_name`, `web_property_id` |
| Joined from | `fact_web_event` |

Quality rules (warnings, from `meta.dq`): must be filled: `web_event_key`, `event_name`, `web_property_id`; zero or more: `conversion_window_days`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `web_event_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `event_name` | varchar(100) | business key |
| `event_category` | varchar(100) |  |
| `event_label` | varchar(255) |  |
| `event_action` | varchar(100) |  |
| `is_conversion_event` | boolean |  |
| `is_key_event` | boolean |  |
| `is_ecommerce_event` | boolean |  |
| `is_engagement_event` | boolean |  |
| `has_value` | boolean |  |
| `default_value` | number(10,2) |  |
| `currency_code` | varchar(3) |  |
| `counting_method` | varchar(50) |  |
| `conversion_window_days` | number(3,0) |  |
| `is_standard_event` | boolean |  |
| `standard_event_type` | varchar(100) |  |
| `typical_parameters` | varchar |  |
| `parameter_schema` | variant |  |
| `web_property_id` | varchar | business key |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_web_page

Website page dimension for web analytics. Provides page hierarchy, categorisation, and historical performance metrics. Links to FACT_WEB_SESSION and FACT_WEB_EVENT for page-level analytics. dbt composite model: Type 1 dimension; key web_page_key is a hash of the business key (page_path, web_property_id); feed INTEGRATED_DB.MARKETING.stg_dim_web_page.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_web_page` |
| Key | `web_page_key`, a hash of the business key |
| Business key | `page_path`, `web_property_id` |
| Joined from | `fact_attribution_touchpoint`, `fact_web_event`, `fact_web_session` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `parent_page_key` | `dim_web_page` (durable key) | parent_page_id, web_property_id | parent or manager |

Quality rules (warnings, from `meta.dq`): must be filled: `web_page_key`, `page_path`, `web_property_id`; zero or more: `avg_page_load_time_seconds`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `web_page_key` | derived | added by the model |
| `parent_page_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `page_path` | varchar | business key |
| `page_path_level_1` | varchar(255) |  |
| `page_path_level_2` | varchar(255) |  |
| `page_path_level_3` | varchar(255) |  |
| `page_path_level_4` | varchar(255) |  |
| `page_title` | varchar |  |
| `page_hostname` | varchar(255) |  |
| `page_category` | varchar(100) |  |
| `page_type` | varchar(100) |  |
| `page_section` | varchar(100) |  |
| `is_product_page` | boolean |  |
| `is_category_page` | boolean |  |
| `is_landing_page` | boolean |  |
| `is_checkout_page` | boolean |  |
| `is_conversion_page` | boolean |  |
| `page_canonical_url` | varchar |  |
| `page_language` | varchar(10) |  |
| `is_amp_page` | boolean |  |
| `parent_page_id` | varchar |  |
| `site_hierarchy_level` | number(2,0) |  |
| `avg_page_load_time_seconds` | number(6,2) |  |
| `avg_page_views_per_session` | number(6,2) |  |
| `conversion_rate_pct` | number(5,2) |  |
| `bounce_rate_pct` | number(5,2) |  |
| `web_property_id` | varchar | business key |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_ad_performance_daily__marketing

Daily ad performance fact at ad grain for multi-platform digital advertising (Facebook, Google, LinkedIn). Tracks impressions, clicks, conversions, spend, and ROAS. Grain: one row per ad per day per platform. dbt composite model: Fact; key ad_performance_key is a hash of the grain (ad_id, date_key, platform); feed INTEGRATED_DB.MARKETING.stg_fact_ad_performance_daily.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_fact_ad_performance_daily` |
| Key | `ad_performance_key`, a hash of the grain |
| Grain | `ad_id`, `date_key`, `platform` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_marketing_roi_daily`, `vw_attribution_by_month` |
| Joins to | `dim_ad__marketing`, `dim_ad_account__marketing`, `dim_ad_set`, `dim_campaign` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `ad_key` | `dim_ad__marketing` | ad_id, platform | version in force at event time; domain `marketing` |
| `ad_set_key` | `dim_ad_set` | ad_set_id, platform | version in force at event time; domain `marketing` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `ad_account_key` | `dim_ad_account__marketing` | ad_account_id, platform | version in force at event time; domain `marketing` |

Quality rules (warnings, from `meta.dq`): must be filled: `ad_performance_key`, `ad_id`, `date_key`, `platform`; zero or more: `impressions`, `clicks`, `unique_clicks`, `engagement_count`, `video_views`, `video_avg_watch_time_seconds`, `conversions`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `ad_performance_key` | derived | added by the model |
| `ad_key` | derived | added by the model |
| `ad_set_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `ad_account_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `performance_date` | date |  |
| `date_key` | number(8,0) | business key |
| `ad_id` | varchar | business key |
| `ad_set_id` | varchar |  |
| `campaign_id` | varchar |  |
| `ad_account_id` | varchar |  |
| `platform` | varchar(50) | business key |
| `impressions` | number(18,0) |  |
| `reach` | number(18,0) |  |
| `frequency` | number(10,2) |  |
| `clicks` | number(18,0) |  |
| `link_clicks` | number(18,0) |  |
| `inline_link_clicks` | number(18,0) |  |
| `unique_clicks` | number(18,0) |  |
| `ctr` | number(10,4) |  |
| `unique_ctr` | number(10,4) |  |
| `likes` | number(18,0) |  |
| `shares` | number(18,0) |  |
| `comments` | number(18,0) |  |
| `follows` | number(18,0) |  |
| `engagement_count` | number(18,0) |  |
| `engagement_rate` | number(10,4) |  |
| `video_views` | number(18,0) |  |
| `video_views_3s` | number(18,0) |  |
| `video_views_10s` | number(18,0) |  |
| `video_views_25pct` | number(18,0) |  |
| `video_views_50pct` | number(18,0) |  |
| `video_views_75pct` | number(18,0) |  |
| `video_views_95pct` | number(18,0) |  |
| `video_views_100pct` | number(18,0) |  |
| `video_avg_watch_time_seconds` | number(10,2) |  |
| `conversions` | number(18,0) |  |
| `conversion_rate` | number(10,4) |  |
| `purchase_conversions` | number(18,0) |  |
| `lead_conversions` | number(18,0) |  |
| `signup_conversions` | number(18,0) |  |
| `add_to_cart_conversions` | number(18,0) |  |
| `view_content_conversions` | number(18,0) |  |
| `initiate_checkout_conversions` | number(18,0) |  |
| `spend_amount` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `revenue_amount` | number(18,2) |  |
| `cpm` | number(10,2) |  |
| `cpc` | number(10,2) |  |
| `cpa` | number(10,2) |  |
| `cpl` | number(10,2) |  |
| `roas` | number(10,4) |  |
| `roi_pct` | number(10,2) |  |
| `view_through_conversions` | number(18,0) |  |
| `click_through_conversions` | number(18,0) |  |
| `total_orders` | number(18,0) |  |
| `total_revenue_from_orders` | number(18,2) |  |
| `unique_customers` | number(18,0) |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_attribution_touchpoint

Multi-touch attribution fact capturing all customer marketing touchpoints across channels (paid ads, email, website, social). Enables first-touch, last-touch, linear, and data-driven attribution modeling. Links touchpoints to eventual conversions for journey analysis. Grain: one row per customer touchpoint. dbt composite model: Fact; key touchpoint_key is a hash of the grain (touchpoint_id, source_system); feed INTEGRATED_DB.MARKETING.stg_fact_attribution_touchpoint.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_fact_attribution_touchpoint` |
| Key | `touchpoint_key`, a hash of the grain |
| Grain | `touchpoint_id`, `source_system` |
| Freshness column | `load_timestamp` |
| Reports reading it | `vw_order_attribution` |
| Joins to | `dim_ad__marketing`, `dim_ad_account__marketing`, `dim_campaign`, `dim_customer`, `dim_device`, `dim_marketing_channel`, `dim_web_page`, `fact_email_send`, `fact_web_session` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `channel_key` | `dim_marketing_channel` | channel_id | domain `marketing` |
| `device_key` | `dim_device` | device_id | domain `reference_data` |
| `ad_key` | `dim_ad__marketing` | ad_id, ad_platform | version in force at event time; domain `marketing` |
| `web_page_key` | `dim_web_page` | web_page_id, web_page_property_id | domain `marketing` |
| `ad_account_key` | `dim_ad_account__marketing` | ad_account_id, ad_account_platform | version in force at event time; domain `marketing` |
| `email_send_key` | `fact_email_send` | email_message_id, source_system | a fact, key built from its grain; domain `marketing` |
| `session_key` | `fact_web_session` | session_id, web_page_property_id | a fact, key built from its grain; domain `marketing` |

Derived columns: `touchpoint_date_key`, `touchpoint_time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `touchpoint_key`, `touchpoint_id`, `source_system`; zero or more: `engagement_time_seconds`; not in the future: `touchpoint_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `touchpoint_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `channel_key` | derived | added by the model |
| `device_key` | derived | added by the model |
| `ad_key` | derived | added by the model |
| `web_page_key` | derived | added by the model |
| `ad_account_key` | derived | added by the model |
| `email_send_key` | derived | added by the model |
| `session_key` | derived | added by the model |
| `touchpoint_date_key` | derived | added by the model |
| `touchpoint_time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `touchpoint_id` | varchar | business key |
| `touchpoint_timestamp` | timestamp_ntz |  |
| `customer_id` | varchar |  |
| `campaign_id` | varchar |  |
| `channel_id` | varchar |  |
| `device_id` | varchar |  |
| `ad_id` | varchar |  |
| `web_page_id` | varchar |  |
| `touchpoint_type` | varchar(100) |  |
| `touchpoint_category` | varchar(100) |  |
| `interaction_type` | varchar(50) |  |
| `source` | varchar(255) |  |
| `medium` | varchar(255) |  |
| `campaign_name` | varchar(255) |  |
| `content` | varchar(500) |  |
| `term` | varchar(500) |  |
| `ad_platform` | varchar(50) |  |
| `ad_account_id` | varchar |  |
| `gclid` | varchar(255) |  |
| `fbclid` | varchar(255) |  |
| `email_send_id` | varchar |  |
| `email_message_id` | varchar |  |
| `session_id` | varchar |  |
| `event_name` | varchar(255) |  |
| `touchpoint_position_in_journey` | number(5,0) |  |
| `is_first_touch` | boolean |  |
| `is_last_touch` | boolean |  |
| `is_converting_touch` | boolean |  |
| `days_to_conversion` | number(10,0) |  |
| `hours_to_conversion` | number(10,2) |  |
| `conversion_occurred` | boolean |  |
| `conversion_timestamp` | timestamp_ntz |  |
| `conversion_type` | varchar(100) |  |
| `conversion_value` | number(18,2) |  |
| `conversion_order_id` | varchar |  |
| `attribution_model` | varchar(100) |  |
| `attribution_credit_pct` | number(5,4) |  |
| `attributed_revenue` | number(18,2) |  |
| `attributed_conversions` | number(10,4) |  |
| `touchpoint_cost` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `engagement_time_seconds` | number(10,2) |  |
| `pages_viewed` | number(10,0) |  |
| `geo_country` | varchar(100) |  |
| `geo_region` | varchar(100) |  |
| `geo_city` | varchar(100) |  |
| `touchpoints_before_this` | number(5,0) |  |
| `touchpoints_after_this` | number(5,0) |  |
| `total_touchpoints_in_journey` | number(5,0) |  |
| `journey_stage` | varchar(100) |  |
| `is_cross_device_journey` | boolean |  |
| `is_cross_channel_journey` | boolean |  |
| `source_system` | varchar(100) | business key |
| `source_touchpoint_id` | varchar |  |
| `batch_id` | varchar |  |
| `web_page_property_id` | varchar |  |
| `ad_account_platform` | varchar |  |

</details>

### fact_campaign_performance

Event-level marketing performance fact for engagement, attribution, and conversions. dbt composite model: Fact; key performance_key is a hash of the grain (campaign_id, customer_id, date_key, event_timestamp); feed INTEGRATED_DB.MARKETING.stg_fact_campaign_performance.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_fact_campaign_performance` |
| Key | `performance_key`, a hash of the grain |
| Grain | `campaign_id`, `customer_id`, `date_key`, `event_timestamp` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_campaign_engagement_daily`, `dt_channel_spend_revenue`, `dt_customer_marketing_360`, `vw_marketing_channel_scorecard`, `vw_stg_customer_campaigns` |
| Joins to | `dim_campaign`, `dim_customer` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |

Derived columns: `date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `performance_key`, `campaign_id`, `customer_id`, `date_key`, `event_timestamp`; zero or more: `sent_count`, `delivered_count`, `opened_count`, `clicked_count`, `converted_count`, `bounced_count`, `unsubscribed_count`; not in the future: `event_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `performance_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `campaign_id` | varchar | business key |
| `customer_id` | varchar | business key |
| `event_date` | date |  |
| `event_timestamp` | timestamp_ntz | business key |
| `event_type` | varchar(50) |  |
| `sent_count` | number(3,0) |  |
| `delivered_count` | number(3,0) |  |
| `opened_count` | number(3,0) |  |
| `clicked_count` | number(3,0) |  |
| `converted_count` | number(3,0) |  |
| `bounced_count` | number(3,0) |  |
| `unsubscribed_count` | number(3,0) |  |
| `conversion_value` | number(12,2) |  |
| `cost_amount` | number(10,2) |  |
| `attribution_model` | varchar(50) |  |
| `attribution_weight` | number(5,4) |  |
| `device_type` | varchar(50) |  |
| `browser` | varchar(50) |  |
| `operating_system` | varchar(50) |  |
| `ip_address` | varchar(45) |  |
| `city` | varchar(100) |  |
| `country_code` | varchar(3) |  |
| `click_through_rate` | number(5,4) |  |
| `conversion_rate` | number(5,4) |  |
| `cost_per_click` | number(10,2) |  |
| `cost_per_conversion` | number(10,2) |  |
| `roas` | number(10,2) |  |
| `audience_segment` | varchar(100) |  |
| `campaign_type` | varchar(50) |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |
| `date_key` | number(8,0) | business key |

</details>

### fact_customer_acquisition_monthly

Customer acquisition by month: marketing spend, customers whose first order fell in the month, first-order value, revenue in the 90 days from the first order, blended cost per new customer (CAC) and 90-day revenue over spend. Needs the orders domain. dbt composite model: table built by its own SQL; key customer_acquisition_key is a hash of the grain (month_start_date); reads fact_order, fact_marketing_spend_daily, dim_date.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `customer_acquisition_key`, `month_start_date`; zero or more: `new_customers`.

### fact_customer_feedback

Voice-of-customer fact storing survey, review, and social feedback linked to marketing touchpoints. dbt composite model: Fact; key feedback_key is a hash of the grain (customer_id, date_key, feedback_source, feedback_type); feed INTEGRATED_DB.MARKETING.stg_fact_customer_feedback.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_fact_customer_feedback` |
| Key | `feedback_key`, a hash of the grain |
| Grain | `customer_id`, `date_key`, `feedback_source`, `feedback_type` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_campaign`, `dim_channel`, `dim_customer`, `dim_offer`, `dim_promotion`, `fact_customer_interaction` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `channel_key` | `dim_channel` | channel_id | domain `reference_data` |
| `interaction_key` | `fact_customer_interaction` | source_system, interaction_id | a fact, key built from its grain; domain `customer_service` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `promotion_key` | `dim_promotion` | promotion_id | version in force at event time; domain `reference_data` |
| `offer_key` | `dim_offer` | offer_id | version in force at event time; domain `marketing` |

Quality rules (warnings, from `meta.dq`): must be filled: `feedback_key`, `customer_id`, `date_key`, `feedback_source`, `feedback_type`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `feedback_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `channel_key` | derived | added by the model |
| `interaction_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `promotion_key` | derived | added by the model |
| `offer_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `customer_id` | varchar | business key |
| `date_key` | number(8,0) | business key |
| `time_key` | number(6,0) |  |
| `channel_id` | varchar |  |
| `interaction_id` | varchar |  |
| `campaign_id` | varchar |  |
| `promotion_id` | varchar |  |
| `offer_id` | varchar |  |
| `feedback_source` | varchar(50) | business key |
| `feedback_type` | varchar(50) | business key |
| `rating_score` | number(5,2) |  |
| `nps_value` | number(3,0) |  |
| `sentiment_score` | number(6,3) |  |
| `sentiment_label` | varchar(20) |  |
| `topic_tags` | string |  |
| `text_feedback` | string |  |
| `language` | varchar(20) |  |
| `resolution_status` | varchar(50) |  |
| `follow_up_required` | boolean |  |
| `follow_up_owner` | varchar(100) |  |
| `follow_up_due_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_customer_touchpoint

Multi-touch attribution fact capturing sequenced customer exposures and weights across channels. dbt composite model: Fact; key touchpoint_key is a hash of the grain (customer_id, session_id, touchpoint_sequence, date_key); feed INTEGRATED_DB.CUSTOMERS.stg_fact_customer_touchpoint.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.CUSTOMERS.stg_fact_customer_touchpoint` |
| Key | `touchpoint_key`, a hash of the grain |
| Grain | `customer_id`, `session_id`, `touchpoint_sequence`, `date_key` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_channel_spend_revenue`, `vw_marketing_channel_scorecard` |
| Joins to | `dim_campaign`, `dim_channel`, `dim_creative`, `dim_customer`, `dim_device`, `dim_offer`, `dim_promotion` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `channel_key` | `dim_channel` | channel_id | domain `reference_data` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `creative_key` | `dim_creative` | creative_id | version in force at event time; domain `marketing` |
| `promotion_key` | `dim_promotion` | promotion_id | version in force at event time; domain `reference_data` |
| `offer_key` | `dim_offer` | offer_id | version in force at event time; domain `marketing` |
| `device_key` | `dim_device` | device_id | domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `touchpoint_key`, `customer_id`, `session_id`, `touchpoint_sequence`, `date_key`; zero or more: `lookback_window_days`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `touchpoint_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `channel_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `creative_key` | derived | added by the model |
| `promotion_key` | derived | added by the model |
| `offer_key` | derived | added by the model |
| `device_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `customer_id` | varchar | business key |
| `date_key` | number(8,0) | business key |
| `time_key` | number(6,0) |  |
| `channel_id` | varchar |  |
| `campaign_id` | varchar |  |
| `creative_id` | varchar |  |
| `promotion_id` | varchar |  |
| `offer_id` | varchar |  |
| `device_id` | varchar |  |
| `session_id` | varchar | business key |
| `touchpoint_type` | varchar(50) |  |
| `touchpoint_stage` | varchar(50) |  |
| `touchpoint_sequence` | number(6,0) | business key |
| `lookback_window_days` | number(6,0) |  |
| `attribution_model` | varchar(50) |  |
| `attribution_weight` | number(10,6) |  |
| `is_primary_touch` | boolean |  |
| `is_conversion_touch` | boolean |  |
| `conversion_value` | number(12,2) |  |
| `conversion_id` | varchar |  |
| `next_best_action` | varchar(100) |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |

</details>

### fact_digital_interaction

Clickstream-level fact capturing digital engagement events across web and app properties. dbt composite model: Fact; key digital_interaction_key is a hash of the grain (event_id, session_id); feed INTEGRATED_DB.MARKETING.stg_fact_digital_interaction.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_fact_digital_interaction` |
| Key | `digital_interaction_key`, a hash of the grain |
| Grain | `event_id`, `session_id` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_campaign`, `dim_channel`, `dim_creative`, `dim_customer`, `dim_device`, `dim_offer` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `channel_key` | `dim_channel` | channel_id | domain `reference_data` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `creative_key` | `dim_creative` | creative_id | version in force at event time; domain `marketing` |
| `offer_key` | `dim_offer` | offer_id | version in force at event time; domain `marketing` |
| `device_key` | `dim_device` | device_id | domain `reference_data` |

Derived columns: `date_key`, `time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `digital_interaction_key`, `event_id`, `session_id`; zero or more: `click_count`, `dwell_time_seconds`; not in the future: `event_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `digital_interaction_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `channel_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `creative_key` | derived | added by the model |
| `offer_key` | derived | added by the model |
| `device_key` | derived | added by the model |
| `date_key` | derived | added by the model |
| `time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `customer_id` | varchar |  |
| `session_id` | varchar | business key |
| `event_id` | varchar | business key |
| `channel_id` | varchar |  |
| `campaign_id` | varchar |  |
| `creative_id` | varchar |  |
| `offer_id` | varchar |  |
| `traffic_source` | varchar(100) |  |
| `medium` | varchar(100) |  |
| `utm_source` | varchar(100) |  |
| `utm_medium` | varchar(100) |  |
| `utm_campaign` | varchar(100) |  |
| `page_url` | string |  |
| `page_category` | varchar(100) |  |
| `event_type` | varchar(50) |  |
| `event_subtype` | varchar(100) |  |
| `device_id` | varchar |  |
| `device_type` | varchar(50) |  |
| `browser` | varchar(50) |  |
| `operating_system` | varchar(50) |  |
| `geo_city` | varchar(100) |  |
| `geo_region` | varchar(100) |  |
| `geo_country_code` | varchar(3) |  |
| `referrer_url` | string |  |
| `experiment_id` | varchar |  |
| `is_conversion` | boolean |  |
| `conversion_amount` | number(12,2) |  |
| `click_count` | number(10,0) |  |
| `dwell_time_seconds` | number(10,2) |  |
| `scroll_depth_pct` | number(5,2) |  |
| `bounce_flag` | boolean |  |
| `event_timestamp` | timestamp_ntz |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_email_send

Email marketing fact at message-recipient grain. Tracks email delivery, opens, clicks, conversions, and negative actions (bounces, unsubscribes, spam complaints). Integrates with FACT_ORDER for revenue attribution. Grain: one row per email sent to each recipient. dbt composite model: Fact; key email_send_key is a hash of the grain (message_id, source_system); feed INTEGRATED_DB.MARKETING.stg_fact_email_send.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_fact_email_send` |
| Key | `email_send_key`, a hash of the grain |
| Grain | `message_id`, `source_system` |
| Freshness column | `load_timestamp` |
| Joined from | `fact_attribution_touchpoint` |
| Joins to | `dim_campaign`, `dim_customer`, `dim_marketing_channel` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `channel_key` | `dim_marketing_channel` | channel_id | domain `marketing` |

Derived columns: `send_date_key`, `send_time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `email_send_key`, `message_id`, `source_system`; zero or more: `open_count`, `unique_opens`, `click_count`, `unique_clicks`, `time_to_open_minutes`, `time_to_click_minutes`; not in the future: `send_timestamp`; `send_timestamp` not after `delivered_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `email_send_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `channel_key` | derived | added by the model |
| `send_date_key` | derived | added by the model |
| `send_time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `message_id` | varchar | business key |
| `send_timestamp` | timestamp_ntz |  |
| `customer_id` | varchar |  |
| `campaign_id` | varchar |  |
| `channel_id` | varchar |  |
| `subject_line` | varchar |  |
| `from_email` | varchar(255) |  |
| `from_name` | varchar(255) |  |
| `to_email` | varchar(255) |  |
| `email_platform` | varchar(100) |  |
| `email_template_id` | varchar |  |
| `email_template_name` | varchar(500) |  |
| `is_automated_send` | boolean |  |
| `is_transactional` | boolean |  |
| `automation_workflow_id` | varchar |  |
| `ab_test_variant` | varchar(50) |  |
| `delivery_status` | varchar(50) |  |
| `bounce_type` | varchar(50) |  |
| `bounce_reason` | varchar |  |
| `bounce_category` | varchar(100) |  |
| `delivered_timestamp` | timestamp_ntz |  |
| `bounced_timestamp` | timestamp_ntz |  |
| `opened` | boolean |  |
| `open_count` | number(10,0) |  |
| `unique_opens` | number(10,0) |  |
| `first_open_timestamp` | timestamp_ntz |  |
| `last_open_timestamp` | timestamp_ntz |  |
| `clicked` | boolean |  |
| `click_count` | number(10,0) |  |
| `unique_clicks` | number(10,0) |  |
| `first_click_timestamp` | timestamp_ntz |  |
| `last_click_timestamp` | timestamp_ntz |  |
| `clicked_urls` | variant |  |
| `unsubscribed` | boolean |  |
| `unsubscribe_timestamp` | timestamp_ntz |  |
| `complained` | boolean |  |
| `complaint_timestamp` | timestamp_ntz |  |
| `time_to_open_minutes` | number(10,2) |  |
| `time_to_click_minutes` | number(10,2) |  |
| `device_type` | varchar(50) |  |
| `email_client` | varchar(100) |  |
| `operating_system` | varchar(100) |  |
| `geo_country` | varchar(100) |  |
| `geo_region` | varchar(100) |  |
| `geo_city` | varchar(100) |  |
| `converted` | boolean |  |
| `conversion_timestamp` | timestamp_ntz |  |
| `conversion_revenue` | number(18,2) |  |
| `order_id` | varchar |  |
| `email_list_id` | varchar |  |
| `email_list_name` | varchar(500) |  |
| `segment_id` | varchar |  |
| `segment_name` | varchar(500) |  |
| `source_system` | varchar(100) | business key |
| `source_system_id` | varchar |  |
| `batch_id` | varchar |  |

</details>

### fact_event_registration

One row per registration for an event or webinar.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_fact_event_registration` |
| Key | `event_registration_key`, a hash of the grain |
| Grain | `registration_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_event_attendance` |
| Joins to | `dim_campaign`, `dim_customer` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |

Derived columns: `event_date_key`, `registered_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `event_registration_key`, `registration_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `event_registration_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `event_date_key` | derived | added by the model |
| `registered_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `registration_id` | varchar | business key |
| `campaign_id` | varchar |  |
| `customer_id` | varchar |  |
| `event_name` | varchar(255) |  |
| `event_format` | varchar(50) |  |
| `event_date` | date |  |
| `registered_date` | date |  |
| `has_attended` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_marketing_spend_daily

Fact table for aggregated daily marketing spend and high-level performance metrics. dbt composite model: Fact; key spend_key is a hash of the grain (date_key, channel_id, campaign_id); feed INTEGRATED_DB.MARKETING.stg_fact_marketing_spend_daily.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_fact_marketing_spend_daily` |
| Key | `spend_key`, a hash of the grain |
| Grain | `date_key`, `channel_id`, `campaign_id` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_campaign`, `dim_marketing_channel` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `channel_key` | `dim_marketing_channel` | channel_id | domain `marketing` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `spend_key`, `date_key`, `channel_id`, `campaign_id`; zero or more: `impressions`, `clicks`, `conversions`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `spend_key` | derived | added by the model |
| `channel_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `date_key` | number(8,0) | business key |
| `channel_id` | varchar | business key |
| `campaign_id` | varchar | business key |
| `spend_amount` | number(12,2) |  |
| `impressions` | number(12,0) |  |
| `clicks` | number(10,0) |  |
| `conversions` | number(10,0) |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_organic_performance

One row per day, platform and page or post of unpaid search or social results.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_fact_organic_performance` |
| Key | `organic_performance_key`, a hash of the grain |
| Grain | `organic_record_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_organic_performance_monthly` |

Derived columns: `performance_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `organic_performance_key`, `organic_record_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `organic_performance_key` | derived | added by the model |
| `performance_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `organic_record_id` | varchar | business key |
| `performance_date` | date |  |
| `organic_channel_type` | varchar(50) |  |
| `platform` | varchar(50) |  |
| `page_or_post` | varchar(500) |  |
| `impressions` | number(18,0) |  |
| `clicks` | number(18,0) |  |
| `engagements` | number(18,0) |  |
| `average_position` | number(9,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_web_event

Raw event-level fact from a web analytics export. Highest granularity for web/app analytics with flexible event parameters. WARNING: Very high cardinality - billions of rows. Use FACT_WEB_SESSION for most analytics. Grain: one row per event occurrence. dbt composite model: Fact; key event_key is a hash of the grain (session_id, event_name, event_timestamp); feed INTEGRATED_DB.MARKETING.stg_fact_web_event.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_fact_web_event` |
| Key | `event_key`, a hash of the grain |
| Grain | `session_id`, `event_name`, `event_timestamp` |
| Freshness column | `load_timestamp` |
| Reports reading it | `vw_session_customer` |
| Joins to | `dim_campaign`, `dim_customer`, `dim_device`, `dim_product`, `dim_web_event`, `dim_web_page`, `fact_web_session` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `web_event_key` | `dim_web_event` | event_name, web_property_id | domain `marketing` |
| `session_key` | `fact_web_session` | session_id, web_property_id | a fact, key built from its grain; domain `marketing` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `web_page_key` | `dim_web_page` | web_page_id, web_property_id | domain `marketing` |
| `device_key` | `dim_device` | device_id | domain `reference_data` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |

Derived columns: `event_date_key`, `event_time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `event_key`, `session_id`, `event_name`, `event_timestamp`; zero or more: `page_view_count`, `item_quantity`; not in the future: `event_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `event_key` | derived | added by the model |
| `web_event_key` | derived | added by the model |
| `session_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `web_page_key` | derived | added by the model |
| `device_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `event_date_key` | derived | added by the model |
| `event_time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `event_timestamp` | timestamp_ntz | business key |
| `event_name` | varchar(255) | business key |
| `web_event_id` | varchar |  |
| `user_pseudo_id` | varchar |  |
| `session_id` | varchar | business key |
| `customer_id` | varchar |  |
| `user_id` | varchar |  |
| `page_location` | varchar |  |
| `page_referrer` | varchar |  |
| `web_page_id` | varchar |  |
| `page_title` | varchar |  |
| `device_id` | varchar |  |
| `platform` | varchar(50) |  |
| `app_info_id` | varchar |  |
| `app_info_version` | varchar(100) |  |
| `event_params` | variant |  |
| `engagement_time_msec` | number(18,0) |  |
| `session_engaged` | number(1,0) |  |
| `page_view_count` | number(10,0) |  |
| `ecommerce_transaction_id` | varchar |  |
| `ecommerce_value` | number(18,2) |  |
| `ecommerce_tax` | number(18,2) |  |
| `ecommerce_shipping` | number(18,2) |  |
| `ecommerce_currency` | varchar(3) |  |
| `ecommerce_coupon` | varchar(255) |  |
| `ecommerce_items` | variant |  |
| `item_id` | varchar |  |
| `item_name` | varchar(500) |  |
| `item_brand` | varchar(255) |  |
| `item_category` | varchar(255) |  |
| `item_variant` | varchar(255) |  |
| `item_price` | number(18,2) |  |
| `item_quantity` | number(18,2) |  |
| `video_provider` | varchar(100) |  |
| `video_title` | varchar(500) |  |
| `video_url` | varchar |  |
| `video_current_time` | number(10,2) |  |
| `video_duration` | number(10,2) |  |
| `video_percent` | number(5,2) |  |
| `scroll_percent_depth` | number(5,2) |  |
| `file_extension` | varchar(50) |  |
| `file_name` | varchar(500) |  |
| `link_url` | varchar |  |
| `campaign_source` | varchar(255) |  |
| `campaign_medium` | varchar(255) |  |
| `campaign_name` | varchar(255) |  |
| `campaign_term` | varchar(255) |  |
| `campaign_content` | varchar(255) |  |
| `campaign_id` | varchar |  |
| `gclid` | varchar(255) |  |
| `event_value_in_usd` | number(18,2) |  |
| `is_conversion_event` | boolean |  |
| `is_key_event` | boolean |  |
| `is_page_view` | boolean |  |
| `is_ecommerce_event` | boolean |  |
| `is_engagement_event` | boolean |  |
| `geo_country` | varchar(100) |  |
| `geo_region` | varchar(100) |  |
| `geo_city` | varchar(100) |  |
| `privacy_info` | variant |  |
| `ads_storage_status` | varchar(50) |  |
| `analytics_storage_status` | varchar(50) |  |
| `order_id` | varchar |  |
| `product_id` | varchar |  |
| `web_property_id` | varchar |  |
| `stream_id` | varchar |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_web_session

Web analytics session-level fact derived from the event export. Sessionizes raw events and provides session-level engagement, conversion, and attribution metrics. Grain: one row per session. dbt composite model: Fact; key session_key is a hash of the grain (session_id, web_property_id); feed INTEGRATED_DB.MARKETING.stg_fact_web_session.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.MARKETING.stg_fact_web_session` |
| Key | `session_key`, a hash of the grain |
| Grain | `session_id`, `web_property_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_ecommerce_sales_daily`, `vw_session_customer` |
| Joined from | `fact_attribution_touchpoint`, `fact_web_event` |
| Joins to | `dim_campaign`, `dim_customer`, `dim_device`, `dim_marketing_channel`, `dim_web_page` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `device_key` | `dim_device` | device_id | domain `reference_data` |
| `landing_page_key` | `dim_web_page` | landing_page_id, web_property_id | domain `marketing` |
| `exit_page_key` | `dim_web_page` | exit_page_id, web_property_id | domain `marketing` |
| `channel_key` | `dim_marketing_channel` | channel_id | domain `marketing` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |

Derived columns: `session_start_date_key`, `session_start_time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `session_key`, `session_id`, `web_property_id`; zero or more: `event_count`, `session_duration_seconds`, `ecommerce_purchase_count`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `session_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `device_key` | derived | added by the model |
| `landing_page_key` | derived | added by the model |
| `exit_page_key` | derived | added by the model |
| `channel_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `session_start_date_key` | derived | added by the model |
| `session_start_time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `session_id` | varchar | business key |
| `user_pseudo_id` | varchar |  |
| `ga_session_id` | varchar |  |
| `session_start_timestamp` | timestamp_ntz |  |
| `session_end_timestamp` | timestamp_ntz |  |
| `customer_id` | varchar |  |
| `device_id` | varchar |  |
| `landing_page_id` | varchar |  |
| `exit_page_id` | varchar |  |
| `channel_id` | varchar |  |
| `campaign_id` | varchar |  |
| `traffic_source` | varchar(255) |  |
| `traffic_medium` | varchar(255) |  |
| `traffic_campaign` | varchar(255) |  |
| `traffic_content` | varchar(500) |  |
| `traffic_term` | varchar(500) |  |
| `gclid` | varchar(255) |  |
| `fbclid` | varchar(255) |  |
| `geo_country` | varchar(100) |  |
| `geo_region` | varchar(100) |  |
| `geo_city` | varchar(100) |  |
| `geo_continent` | varchar(50) |  |
| `device_category` | varchar(50) |  |
| `device_mobile_brand_name` | varchar(100) |  |
| `device_mobile_model_name` | varchar(100) |  |
| `device_operating_system` | varchar(100) |  |
| `device_browser` | varchar(100) |  |
| `page_views` | number(10,0) |  |
| `unique_pages_viewed` | number(10,0) |  |
| `screen_views` | number(10,0) |  |
| `event_count` | number(10,0) |  |
| `engagement_time_msec` | number(18,0) |  |
| `session_duration_seconds` | number(10,2) |  |
| `is_engaged_session` | boolean |  |
| `is_bounce` | boolean |  |
| `bounce_rate` | number(5,4) |  |
| `conversion_events` | number(10,0) |  |
| `key_events` | number(10,0) |  |
| `ecommerce_purchase_count` | number(10,0) |  |
| `ecommerce_purchase_revenue` | number(18,2) |  |
| `ecommerce_items_purchased` | number(10,0) |  |
| `view_item_events` | number(10,0) |  |
| `add_to_cart_events` | number(10,0) |  |
| `begin_checkout_events` | number(10,0) |  |
| `is_new_user` | boolean |  |
| `is_returning_user` | boolean |  |
| `user_lifetime_sessions` | number(10,0) |  |
| `is_first_touch_session` | boolean |  |
| `is_last_touch_session` | boolean |  |
| `days_since_last_session` | number(10,0) |  |
| `orders_placed` | number(10,0) |  |
| `support_tickets_created` | number(10,0) |  |
| `web_property_id` | varchar | business key |
| `stream_id` | varchar |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### ods_ad_account_marketing

History of the ad account marketing: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_ad_account_marketing.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_ad_account_marketing` |

### ods_ad_marketing

History of the ad marketing: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_ad_marketing.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_ad_marketing` |

### ods_ad_set

History of the ad set: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_ad_set.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_ad_set` |

### ods_audience

History of the audience: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_audience.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_audience` |

### ods_creative

History of the creative: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_creative.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_creative` |

### ods_offer

History of the offer: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_offer.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_offer` |

### stg_ad_account_marketing

Staging view of ad account marketing: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_ad_account` |
| Business key | `ad_account_id`, `platform` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `ad_account_id` | varchar | business key |
| `ad_account_name` | varchar(255) |  |
| `platform` | varchar(50) | business key |
| `account_status` | varchar(50) |  |
| `currency_code` | varchar(3) |  |
| `time_zone` | varchar(100) |  |
| `account_type` | varchar(50) |  |
| `business_name` | varchar(255) |  |
| `business_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### stg_ad_marketing

Staging view of ad marketing: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_ad` |
| Business key | `ad_id`, `platform` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `ad_id` | varchar | business key |
| `ad_name` | varchar(500) |  |
| `platform` | varchar(50) | business key |
| `ad_set_id` | varchar |  |
| `campaign_id` | varchar |  |
| `creative_id` | varchar |  |
| `ad_status` | varchar(50) |  |
| `ad_format` | varchar(100) |  |
| `ad_type` | varchar(100) |  |
| `headline` | varchar(1000) |  |
| `description` | varchar |  |
| `call_to_action` | varchar(100) |  |
| `display_url` | varchar(500) |  |
| `final_url` | varchar |  |
| `tracking_template` | varchar |  |
| `utm_source` | varchar(100) |  |
| `utm_medium` | varchar(100) |  |
| `utm_campaign` | varchar(255) |  |
| `utm_content` | varchar(255) |  |
| `utm_term` | varchar(255) |  |
| `review_status` | varchar(50) |  |
| `rejection_reason` | varchar |  |
| `policy_violations` | varchar |  |
| `source_system` | varchar(100) |  |
| `source_system_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### stg_ad_set

Staging view of ad set: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_ad_set` |
| Business key | `ad_set_id`, `platform` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `ad_set_id` | varchar | business key |
| `ad_set_name` | varchar(255) |  |
| `platform` | varchar(50) | business key |
| `campaign_id` | varchar |  |
| `ad_account_id` | varchar |  |
| `ad_set_status` | varchar(50) |  |
| `ad_set_type` | varchar(50) |  |
| `objective` | varchar(100) |  |
| `bid_strategy` | varchar(100) |  |
| `bid_amount` | number(10,2) |  |
| `daily_budget` | number(10,2) |  |
| `lifetime_budget` | number(10,2) |  |
| `budget_type` | varchar(50) |  |
| `targeting_spec` | variant |  |
| `geo_locations` | varchar |  |
| `age_min` | number(3,0) |  |
| `age_max` | number(3,0) |  |
| `gender` | varchar(20) |  |
| `device_platforms` | varchar(100) |  |
| `placements` | varchar |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `source_system` | varchar(100) |  |
| `source_system_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### stg_audience

Staging view of audience: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_audience` |
| Business key | `audience_id`, `platform` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `audience_id` | varchar | business key |
| `audience_name` | varchar(500) |  |
| `platform` | varchar(50) | business key |
| `ad_account_id` | varchar |  |
| `audience_type` | varchar(100) |  |
| `audience_sub_type` | varchar(100) |  |
| `audience_status` | varchar(50) |  |
| `approximate_size` | number(18,0) |  |
| `size_lower_bound` | number(18,0) |  |
| `size_upper_bound` | number(18,0) |  |
| `definition` | variant |  |
| `description` | varchar |  |
| `rule_summary` | varchar |  |
| `source_audience_id` | varchar |  |
| `lookalike_percentage` | number(5,2) |  |
| `seed_list_size` | number(18,0) |  |
| `data_source` | varchar(100) |  |
| `retention_days` | number(5,0) |  |
| `is_matched_to_customers` | boolean |  |
| `match_rate_pct` | number(5,2) |  |
| `created_date` | date |  |
| `last_updated_date` | date |  |
| `source_system` | varchar(100) |  |
| `source_system_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### stg_creative

Staging view of creative: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_creative` |
| Business key | `creative_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `creative_id` | varchar | business key |
| `campaign_id` | varchar |  |
| `creative_name` | varchar(255) |  |
| `creative_type` | varchar(50) |  |
| `media_format` | varchar(50) |  |
| `cta_text` | varchar(100) |  |
| `language` | varchar(20) |  |
| `brand_tone` | varchar(50) |  |
| `color_palette` | varchar(100) |  |
| `primary_color_hex` | varchar(7) |  |
| `secondary_color_hex` | varchar(7) |  |
| `asset_url` | string |  |
| `platform` | varchar(50) |  |
| `creative_objective` | varchar(50) |  |
| `a_b_test_group` | varchar(50) |  |
| `copy_hash` | varchar(64) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `is_active` | boolean |  |
| `compliance_status` | varchar(50) |  |
| `created_by` | varchar(100) |  |
| `updated_by` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### stg_offer

Staging view of offer: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.MARKETING.stg_dim_offer` |
| Business key | `offer_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `offer_id` | varchar | business key |
| `offer_name` | varchar(255) |  |
| `offer_type` | varchar(50) |  |
| `offer_category` | varchar(50) |  |
| `offer_description` | string |  |
| `min_purchase_amount` | number(12,2) |  |
| `max_discount_amount` | number(12,2) |  |
| `discount_percent` | number(6,3) |  |
| `discount_amount` | number(12,2) |  |
| `points_multiplier` | number(6,2) |  |
| `channel_restriction` | varchar(100) |  |
| `location_restriction` | varchar(255) |  |
| `audience_segment` | varchar(100) |  |
| `coupon_code_pattern` | varchar(100) |  |
| `stacking_rule` | varchar(100) |  |
| `start_date` | date |  |
| `end_date` | date |  |
| `is_stackable` | boolean |  |
| `is_limited_use` | boolean |  |
| `max_uses_per_customer` | number(6,0) |  |
| `global_redemption_cap` | number(12,0) |  |
| `legal_disclaimer` | string |  |
| `created_by` | varchar(100) |  |
| `updated_by` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>
