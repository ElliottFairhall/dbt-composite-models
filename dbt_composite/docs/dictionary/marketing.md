# Marketing data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_ad__marketing

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `ad_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `ad_durable_key` | varchar | durable key | The same for every version of one ad. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True when current row |  |
| `effective_from_date` | date | version | Row start date |  |
| `effective_to_date` | date | version | Row end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `ad_set_key` | varchar | link | FK to MARKETING.DIM_AD_SET Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to MARKETING.DIM_CAMPAIGN (denormalised for easier querying) Text hash in the composite models; -1 when unknown. |  |
| `creative_key` | varchar | link | FK to MARKETING.DIM_CREATIVE Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `ad_id` | varchar | business key | Business identifier for ad | must be filled |
| `ad_name` | varchar(500) | attribute | Display name of ad |  |
| `platform` | varchar(50) | business key | Advertising platform (Facebook, Google, LinkedIn) | must be filled |
| `ad_set_id` | varchar | link source | Business identifier of the ad set; used to find `ad_set_key`. |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `creative_id` | varchar | link source | Business identifier of the creative; used to find `creative_key`. |  |
| `ad_status` | varchar(50) | attribute | Status (Active, Paused, Deleted, Archived, In Review, Disapproved) |  |
| `ad_format` | varchar(100) | attribute | Format (Single Image, Carousel, Video, Collection, Shopping, Text, Responsive) |  |
| `ad_type` | varchar(100) | attribute | Type (Feed, Story, Reel, Search, Display, Shopping) |  |
| `headline` | varchar(1000) | attribute | Primary headline text |  |
| `description` | varchar | attribute | Ad description/body text |  |
| `call_to_action` | varchar(100) | attribute | CTA button (Learn More, Shop Now, Sign Up, Download, etc.) |  |
| `display_url` | varchar(500) | attribute | Displayed URL |  |
| `final_url` | varchar | attribute | Final landing page URL |  |
| `tracking_template` | varchar | attribute | URL tracking template with UTM parameters |  |
| `utm_source` | varchar(100) | attribute | Parsed UTM source parameter |  |
| `utm_medium` | varchar(100) | attribute | Parsed UTM medium parameter |  |
| `utm_campaign` | varchar(255) | attribute | Parsed UTM campaign parameter |  |
| `utm_content` | varchar(255) | attribute | Parsed UTM content parameter |  |
| `utm_term` | varchar(255) | attribute | Parsed UTM term parameter |  |
| `review_status` | varchar(50) | attribute | Ad review status (Approved, Pending, Rejected) |  |
| `rejection_reason` | varchar | attribute | Reason for ad rejection |  |
| `policy_violations` | varchar | attribute | List of policy violations |  |
| `source_system` | varchar(100) | load metadata | Source System |  |
| `source_system_id` | varchar | attribute | Original ad ID from source system |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_ad_account__marketing

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `ad_account_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `ad_account_durable_key` | varchar | durable key | The same for every version of one ad account. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | Flag indicating if this is the current record (SCD2) |  |
| `effective_from_date` | date | version | Start date of the record's validity (SCD2) |  |
| `effective_to_date` | date | version | End date of the record's validity (SCD2) |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `ad_account_id` | varchar | business key | Business identifier for ad account | must be filled |
| `ad_account_name` | varchar(255) | attribute | Display name of ad account |  |
| `platform` | varchar(50) | business key | Advertising platform (Facebook, Google, LinkedIn, TikTok, Twitter) | must be filled |
| `account_status` | varchar(50) | attribute | Account status (Active, Inactive, Suspended) |  |
| `currency_code` | varchar(3) | attribute | ISO 4217 currency code for billing |  |
| `time_zone` | varchar(100) | attribute | IANA time zone for account |  |
| `account_type` | varchar(50) | attribute | Account type (Standard, Manager, Agency) |  |
| `business_name` | varchar(255) | attribute | Associated business/company name |  |
| `business_id` | varchar | attribute | Identifier of the business (manager) account that owns the ad account in the ad platform. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_ad_set

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `ad_set_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `ad_set_durable_key` | varchar | durable key | The same for every version of one ad set. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True when current row |  |
| `effective_from_date` | date | version | Row start date |  |
| `effective_to_date` | date | version | Row end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `campaign_key` | varchar | link | FK to REFERENCE_DATA.DIM_CAMPAIGN Text hash in the composite models; -1 when unknown. |  |
| `ad_account_key` | varchar | link | FK to MARKETING.DIM_AD_ACCOUNT Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `ad_set_id` | varchar | business key | Business identifier for ad set/ad group | must be filled |
| `ad_set_name` | varchar(255) | attribute | Display name of ad set |  |
| `platform` | varchar(50) | business key | Advertising platform (Facebook, Google, LinkedIn) | must be filled |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `ad_account_id` | varchar | link source | Business identifier of the ad account; used to find `ad_account_key`. |  |
| `ad_set_status` | varchar(50) | attribute | Status (Active, Paused, Deleted, Archived) |  |
| `ad_set_type` | varchar(50) | attribute | Type (Standard, Shopping, Dynamic, etc.) |  |
| `objective` | varchar(100) | attribute | Campaign objective (Traffic, Conversions, Brand Awareness, Lead Generation) |  |
| `bid_strategy` | varchar(100) | attribute | Bidding strategy (Lowest Cost, Cost Cap, Bid Cap, Target ROAS) |  |
| `bid_amount` | number(10,2) | attribute | Manual bid amount if applicable |  |
| `daily_budget` | number(10,2) | attribute | Daily budget amount |  |
| `lifetime_budget` | number(10,2) | attribute | Lifetime budget amount |  |
| `budget_type` | varchar(50) | attribute | Budget type (Daily, Lifetime) |  |
| `targeting_spec` | variant | attribute | JSON object with targeting criteria (geo, age, gender, interests, behaviours) |  |
| `geo_locations` | varchar | attribute | Comma-separated list of targeted locations |  |
| `age_min` | number(3,0) | attribute | Minimum age for targeting |  |
| `age_max` | number(3,0) | attribute | Maximum age for targeting |  |
| `gender` | varchar(20) | attribute | Gender targeting (All, Male, Female) |  |
| `device_platforms` | varchar(100) | attribute | Targeted devices (Mobile, Desktop, Both) |  |
| `placements` | varchar | attribute | Ad placements (Feed, Stories, Search, Display Network) |  |
| `start_date` | date | attribute | Ad set start date | not after end_date |
| `end_date` | date | attribute | Ad set end date (NULL = ongoing) | not before start_date |
| `source_system` | varchar(100) | load metadata | Source System |  |
| `source_system_id` | varchar | attribute | Original ad set ID from source system |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_audience

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `audience_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `audience_durable_key` | varchar | durable key | The same for every version of one audience. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True if current version |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes (size, status, definition) |  |
| `ad_account_key` | varchar | link | FK to MARKETING.DIM_AD_ACCOUNT Text hash in the composite models; -1 when unknown. |  |
| `source_audience_key` | varchar | link | FK to parent audience for lookalike audiences Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `audience_id` | varchar | business key | Business identifier for audience/list | must be filled |
| `audience_name` | varchar(500) | attribute | Display name of audience |  |
| `platform` | varchar(50) | business key | Platform (Facebook, Google, LinkedIn) | must be filled |
| `ad_account_id` | varchar | link source | Business identifier of the ad account; used to find `ad_account_key`. |  |
| `audience_type` | varchar(100) | attribute | Type (Custom, Lookalike, Retargeting, Similar, Customer List, Website Visitors, App Users) |  |
| `audience_sub_type` | varchar(100) | attribute | Sub-type specific to platform |  |
| `audience_status` | varchar(50) | attribute | Status (Active, Archived, Deleted) |  |
| `approximate_size` | number(18,0) | attribute | Approximate audience size (member count) |  |
| `size_lower_bound` | number(18,0) | attribute | Lower bound of size range |  |
| `size_upper_bound` | number(18,0) | attribute | Upper bound of size range |  |
| `definition` | variant | attribute | JSON object with audience definition/rules |  |
| `description` | varchar | attribute | Audience description |  |
| `rule_summary` | varchar | attribute | Human-readable summary of targeting rules |  |
| `source_audience_id` | varchar | attribute | Identifier of the audience in the platform it came from. |  |
| `lookalike_percentage` | number(5,2) | attribute | Lookalike similarity percentage (1-10%) |  |
| `seed_list_size` | number(18,0) | attribute | Size of seed list for lookalike |  |
| `data_source` | varchar(100) | attribute | Data source (Website, Customer File, App Activity, Engagement) |  |
| `retention_days` | number(5,0) | attribute | Member retention period in days |  |
| `is_matched_to_customers` | boolean | attribute | True if audience members are matched to REFERENCE_DATA.DIM_CUSTOMER |  |
| `match_rate_pct` | number(5,2) | attribute | Percentage of audience successfully matched to customer records |  |
| `created_date` | date | attribute | Audience creation date |  |
| `last_updated_date` | date | attribute | Last update to audience membership |  |
| `source_system` | varchar(100) | load metadata | Source System |  |
| `source_system_id` | varchar | attribute | Original audience ID from source system |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_creative

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `creative_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `creative_durable_key` | varchar | durable key | The same for every version of one creative. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | SCD2: TRUE for the current active version of this creative |  |
| `effective_from_date` | date | version | SCD2: date this version became active |  |
| `effective_to_date` | date | version | SCD2: date this version expired (NULL = current active record) |  |
| `md5_hash` | varchar | version | MD5 hash of all SCD2-tracked attribute columns; used to detect row-level changes |  |
| `campaign_key` | varchar | link | Optional FK to MARKETING.DIM_CAMPAIGN Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `creative_id` | varchar | business key | Business identifier from ad platform or DAM | must be filled |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `creative_name` | varchar(255) | attribute | Display name |  |
| `creative_type` | varchar(50) | attribute | Type (Static, Video, Carousel, Story, Audio) |  |
| `media_format` | varchar(50) | attribute | Format (1080x1080, 4:5, 16:9, Audio, HTML) |  |
| `cta_text` | varchar(100) | attribute | Primary call-to-action copy |  |
| `language` | varchar(20) | attribute | Language/locale (ISO 639-1/BCP47) |  |
| `brand_tone` | varchar(50) | attribute | Tone or theme (Bold, Playful, Premium) |  |
| `color_palette` | varchar(100) | attribute | Primary/secondary colour palette identifier |  |
| `primary_color_hex` | varchar(7) | attribute | Hex code for main colour |  |
| `secondary_color_hex` | varchar(7) | attribute | Hex code for secondary colour |  |
| `asset_url` | string | attribute | Location/URI for creative asset |  |
| `platform` | varchar(50) | attribute | Platform (Meta, TikTok, Google, Email, App) |  |
| `creative_objective` | varchar(50) | attribute | Primary objective (Awareness, Consideration, Conversion) |  |
| `a_b_test_group` | varchar(50) | attribute | Test cell or experiment ID |  |
| `copy_hash` | varchar(64) | attribute | Hashdiff of creative text/copy for change detection |  |
| `start_date` | date | attribute | Launch date or earliest use date | not after end_date |
| `end_date` | date | attribute | Retirement date | not before start_date |
| `is_active` | boolean | attribute | Current active flag |  |
| `compliance_status` | varchar(50) | attribute | Status (Approved, Pending, Rejected) |  |
| `created_by` | varchar(100) | attribute | Creating user or workflow |  |
| `updated_by` | varchar(100) | attribute | Updating user/process |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Source system (DAM, Ad Server, ESP) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_marketing_channel

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `channel_key` | varchar | key | Surrogate primary key for marketing channel Text hash in the composite models; -1 when unknown. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `channel_name` | varchar(100) | business key | Name of the channel (e.g., Google Ads, Facebook, Email) | must be filled |
| `channel_category` | varchar(50) | attribute | Category (e.g., Paid Search, Social, Organic, Direct) |  |
| `platform` | varchar(50) | attribute | Platform name (e.g., Google, Meta, TikTok) |  |
| `medium` | varchar(50) | attribute | Medium (e.g., cpc, cpm, email) |  |
| `is_paid` | boolean | attribute | True if paid channel |  |
| `created_timestamp` | timestamp_ntz | attribute | Creation timestamp |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_offer

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `offer_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `offer_durable_key` | varchar | durable key | The same for every version of one offer. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True when current row |  |
| `effective_from_date` | date | version | Row start date |  |
| `effective_to_date` | date | version | Row end date |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `offer_id` | varchar | business key | Business identifier from offer management platform | must be filled |
| `offer_name` | varchar(255) | attribute | Offer display name |  |
| `offer_type` | varchar(50) | attribute | Type (Percent Off, Amount Off, BOGO, Bundle, Loyalty Boost) |  |
| `offer_category` | varchar(50) | attribute | Category (Acquisition, Retention, Reengagement, Seasonal) |  |
| `offer_description` | string | attribute | Long-form description and terms |  |
| `min_purchase_amount` | number(12,2) | attribute | Minimum spend required to redeem |  |
| `max_discount_amount` | number(12,2) | attribute | Maximum discount value |  |
| `discount_percent` | number(6,3) | attribute | Percentage discount if applicable |  |
| `discount_amount` | number(12,2) | attribute | Fixed discount amount if applicable |  |
| `points_multiplier` | number(6,2) | attribute | Multiplier applied to loyalty points earned |  |
| `channel_restriction` | varchar(100) | attribute | Eligible channels (In-Store, Web, App, Social) |  |
| `location_restriction` | varchar(255) | attribute | Allowed locations/markets |  |
| `audience_segment` | varchar(100) | attribute | Target segment (VIP, Dormant, Students) |  |
| `coupon_code_pattern` | varchar(100) | attribute | Pattern or exact coupon code |  |
| `stacking_rule` | varchar(100) | attribute | Stacking policy with other offers |  |
| `start_date` | date | attribute | Offer start date | not after end_date |
| `end_date` | date | attribute | Offer end date | not before start_date |
| `is_stackable` | boolean | attribute | True when offer can be combined with others |  |
| `is_limited_use` | boolean | attribute | True when offer has redemption cap |  |
| `max_uses_per_customer` | number(6,0) | attribute | Per customer redemption limit |  |
| `global_redemption_cap` | number(12,0) | attribute | Global redemption limit |  |
| `legal_disclaimer` | string | attribute | Legal disclaimer or fine print |  |
| `created_by` | varchar(100) | attribute | Creating user or workflow |  |
| `updated_by` | varchar(100) | attribute | Updating user/process |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Source platform (ESP, Offer Mgmt, POS) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_web_event

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `web_event_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `event_name` | varchar(100) | business key | Web analytics event name | must be filled |
| `event_category` | varchar(100) | attribute | Event category (Engagement, Conversion, User, E-commerce) |  |
| `event_label` | varchar(255) | attribute | Event label for grouping |  |
| `event_action` | varchar(100) | attribute | Event action type |  |
| `is_conversion_event` | boolean | attribute | True if configured as conversion event in the analytics tool |  |
| `is_key_event` | boolean | attribute | True if marked as key event (formerly goal) |  |
| `is_ecommerce_event` | boolean | attribute | True if e-commerce transaction event |  |
| `is_engagement_event` | boolean | attribute | True if engagement event (scroll, video, form) |  |
| `has_value` | boolean | attribute | True if event includes monetary value |  |
| `default_value` | number(10,2) | attribute | Default value assigned to event |  |
| `currency_code` | varchar(3) | attribute | Default currency for event value |  |
| `counting_method` | varchar(50) | attribute | How conversions are counted (Once per session, Every time) |  |
| `conversion_window_days` | number(3,0) | attribute | Attribution conversion window in days | zero or more |
| `is_standard_event` | boolean | attribute | True if standard analytics event (vs custom) |  |
| `standard_event_type` | varchar(100) | attribute | Standard event type (page_view, session_start, purchase, etc.) |  |
| `typical_parameters` | varchar | attribute | Comma-separated list of typical parameters for this event |  |
| `parameter_schema` | variant | attribute | JSON schema describing expected parameters |  |
| `web_property_id` | varchar | business key | Web property ID | must be filled |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Source System (system_google_analytics_4) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_web_page

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `web_page_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `parent_page_key` | varchar | link | FK to parent page in site hierarchy Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `page_path` | varchar | business key | Full page path/URL (without domain) | must be filled |
| `page_path_level_1` | varchar(255) | attribute | First level of page path hierarchy |  |
| `page_path_level_2` | varchar(255) | attribute | Second level of page path hierarchy |  |
| `page_path_level_3` | varchar(255) | attribute | Third level of page path hierarchy |  |
| `page_path_level_4` | varchar(255) | attribute | Fourth level of page path hierarchy |  |
| `page_title` | varchar | attribute | Page title from HTML <title> tag |  |
| `page_hostname` | varchar(255) | attribute | Hostname/domain |  |
| `page_category` | varchar(100) | attribute | Business page category (Product, Category, Blog, Landing, Checkout, Account) |  |
| `page_type` | varchar(100) | attribute | Page template type (Home, PDP, PLP, Cart, Checkout, Confirmation, Content, Form) |  |
| `page_section` | varchar(100) | attribute | Site section (Main Site, Blog, Shop, Support) |  |
| `is_product_page` | boolean | attribute | True if product detail page |  |
| `is_category_page` | boolean | attribute | True if product category/collection page |  |
| `is_landing_page` | boolean | attribute | True if configured as landing page |  |
| `is_checkout_page` | boolean | attribute | True if checkout flow page |  |
| `is_conversion_page` | boolean | attribute | True if conversion/confirmation page |  |
| `page_canonical_url` | varchar | attribute | Canonical URL |  |
| `page_language` | varchar(10) | attribute | Page language (ISO 639-1) |  |
| `is_amp_page` | boolean | attribute | True if AMP (Accelerated Mobile Page) |  |
| `parent_page_id` | varchar | attribute | Business identifier of the page above this one in the site hierarchy; empty for a top-level page. |  |
| `site_hierarchy_level` | number(2,0) | attribute | Depth in site hierarchy (1-10) |  |
| `avg_page_load_time_seconds` | number(6,2) | attribute | Average page load time | zero or more |
| `avg_page_views_per_session` | number(6,2) | attribute | Average page views when page is in session |  |
| `conversion_rate_pct` | number(5,2) | attribute | Historical conversion rate for this page |  |
| `bounce_rate_pct` | number(5,2) | attribute | Historical bounce rate |  |
| `web_property_id` | varchar | business key | Web property ID | must be filled |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Source System |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_ad_performance_daily__marketing

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `ad_performance_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `ad_key` | varchar | link | FK to MARKETING.DIM_AD Text hash in the composite models; -1 when unknown. |  |
| `ad_set_key` | varchar | link | FK to MARKETING.DIM_AD_SET Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to REFERENCE_DATA.DIM_CAMPAIGN Text hash in the composite models; -1 when unknown. |  |
| `ad_account_key` | varchar | link | FK to MARKETING.DIM_AD_ACCOUNT Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `performance_date` | date | attribute | Date of performance metrics |  |
| `date_key` | number(8,0) | business key | FK to REFERENCE_DATA.DIM_DATE (YYYYMMDD format) | must be filled |
| `ad_id` | varchar | business key | Business identifier; part of the key of the ad performance daily. | must be filled |
| `ad_set_id` | varchar | link source | Business identifier of the ad set; used to find `ad_set_key`. |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `ad_account_id` | varchar | link source | Business identifier of the ad account; used to find `ad_account_key`. |  |
| `platform` | varchar(50) | business key | Advertising platform (Facebook, Google, LinkedIn) | must be filled |
| `impressions` | number(18,0) | attribute | Number of times ad was displayed | zero or more |
| `reach` | number(18,0) | attribute | Number of unique users who saw ad |  |
| `frequency` | number(10,2) | attribute | Average times each person saw ad (impressions/reach) |  |
| `clicks` | number(18,0) | attribute | Number of clicks on ad | zero or more |
| `link_clicks` | number(18,0) | attribute | Clicks specifically on links (subset of clicks) |  |
| `inline_link_clicks` | number(18,0) | attribute | Clicks on links within ad creative |  |
| `unique_clicks` | number(18,0) | attribute | Number of unique users who clicked | zero or more |
| `ctr` | number(10,4) | attribute | Click-through rate (clicks/impressions) |  |
| `unique_ctr` | number(10,4) | attribute | Unique click-through rate |  |
| `likes` | number(18,0) | attribute | Post likes/reactions |  |
| `shares` | number(18,0) | attribute | Post shares |  |
| `comments` | number(18,0) | attribute | Post comments |  |
| `follows` | number(18,0) | attribute | Page follows from ad |  |
| `engagement_count` | number(18,0) | attribute | Total engagements (likes + shares + comments) | zero or more |
| `engagement_rate` | number(10,4) | attribute | Engagement rate (engagements/impressions) |  |
| `video_views` | number(18,0) | attribute | Video views | zero or more |
| `video_views_3s` | number(18,0) | attribute | Video views at 3 seconds |  |
| `video_views_10s` | number(18,0) | attribute | Video views at 10 seconds |  |
| `video_views_25pct` | number(18,0) | attribute | Video views to 25% completion |  |
| `video_views_50pct` | number(18,0) | attribute | Video views to 50% completion |  |
| `video_views_75pct` | number(18,0) | attribute | Video views to 75% completion |  |
| `video_views_95pct` | number(18,0) | attribute | Video views to 95% completion |  |
| `video_views_100pct` | number(18,0) | attribute | Video views to 100% completion |  |
| `video_avg_watch_time_seconds` | number(10,2) | attribute | Average video watch time | zero or more |
| `conversions` | number(18,0) | attribute | Total conversions (all types) | zero or more |
| `conversion_rate` | number(10,4) | attribute | Conversion rate (conversions/clicks) |  |
| `purchase_conversions` | number(18,0) | attribute | Purchase conversions |  |
| `lead_conversions` | number(18,0) | attribute | Lead generation conversions |  |
| `signup_conversions` | number(18,0) | attribute | Sign-up conversions |  |
| `add_to_cart_conversions` | number(18,0) | attribute | Add to cart conversions |  |
| `view_content_conversions` | number(18,0) | attribute | Content view conversions |  |
| `initiate_checkout_conversions` | number(18,0) | attribute | Checkout initiation conversions |  |
| `spend_amount` | number(18,2) | attribute | Total ad spend |  |
| `currency_code` | varchar(3) | attribute | Currency of spend amount |  |
| `revenue_amount` | number(18,2) | attribute | Revenue attributed to ads |  |
| `cpm` | number(10,2) | attribute | Cost per 1000 impressions |  |
| `cpc` | number(10,2) | attribute | Cost per click |  |
| `cpa` | number(10,2) | attribute | Cost per acquisition/conversion |  |
| `cpl` | number(10,2) | attribute | Cost per lead |  |
| `roas` | number(10,4) | attribute | Return on ad spend (revenue/spend) |  |
| `roi_pct` | number(10,2) | attribute | Return on investment percentage |  |
| `view_through_conversions` | number(18,0) | attribute | Conversions where user saw ad but did not click |  |
| `click_through_conversions` | number(18,0) | attribute | Conversions where user clicked on ad |  |
| `total_orders` | number(18,0) | attribute | Orders placed (links to FACT_ORDER) |  |
| `total_revenue_from_orders` | number(18,2) | attribute | Revenue from orders (links to FACT_ORDER) |  |
| `unique_customers` | number(18,0) | attribute | Unique customers acquired |  |
| `source_system` | varchar(50) | load metadata | Source System |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_attribution_touchpoint

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `touchpoint_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to REFERENCE_DATA.DIM_CAMPAIGN (nullable) Text hash in the composite models; -1 when unknown. |  |
| `channel_key` | varchar | link | FK to MARKETING.DIM_MARKETING_CHANNEL Text hash in the composite models; -1 when unknown. |  |
| `device_key` | varchar | link | FK to REFERENCE_DATA.DIM_DEVICE Text hash in the composite models; -1 when unknown. |  |
| `ad_key` | varchar | link | FK to MARKETING.DIM_AD (if touchpoint is ad click) Text hash in the composite models; -1 when unknown. |  |
| `web_page_key` | varchar | link | FK to MARKETING.DIM_WEB_PAGE (if touchpoint is website visit) Text hash in the composite models; -1 when unknown. |  |
| `ad_account_key` | varchar | link | FK to MARKETING.DIM_AD_ACCOUNT Text hash in the composite models; -1 when unknown. |  |
| `email_send_key` | varchar | link | FK to MARKETING.FACT_EMAIL_SEND Text hash in the composite models; -1 when unknown. |  |
| `session_key` | varchar | link | FK to MARKETING.FACT_WEB_SESSION Text hash in the composite models; -1 when unknown. |  |
| `touchpoint_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `touchpoint_time_key` | integer | time key | FK to REFERENCE_DATA.DIM_TIME |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `touchpoint_id` | varchar | business key | Unique touchpoint identifier | must be filled |
| `touchpoint_timestamp` | timestamp_ntz | attribute | Touchpoint occurrence timestamp | not in the future |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `channel_id` | varchar | link source | Business identifier of the marketing channel; used to find `channel_key`. |  |
| `device_id` | varchar | link source | Business identifier of the device; used to find `device_key`. |  |
| `ad_id` | varchar | link source | Business identifier of the ad; used to find `ad_key`. |  |
| `web_page_id` | varchar | link source | Business identifier of the web page; used to find `web_page_key`. |  |
| `touchpoint_type` | varchar(100) | attribute | Touchpoint type (Ad Click, Ad Impression, Email Open, Email Click, Website Visit, Social Engagement, Direct Visit, Organic Search, Referral) |  |
| `touchpoint_category` | varchar(100) | attribute | Category (Paid, Organic, Owned, Earned) |  |
| `interaction_type` | varchar(50) | attribute | Interaction type (Click, View, Engagement) |  |
| `source` | varchar(255) | attribute | Traffic source (google, facebook, email, direct) |  |
| `medium` | varchar(255) | attribute | Traffic medium (cpc, organic, email, referral) |  |
| `campaign_name` | varchar(255) | attribute | Campaign name from UTM |  |
| `content` | varchar(500) | attribute | UTM content |  |
| `term` | varchar(500) | attribute | UTM term (keywords) |  |
| `ad_platform` | varchar(50) | link source | Ad platform (Facebook, Google, LinkedIn) |  |
| `ad_account_id` | varchar | link source | Business identifier of the ad account; used to find `ad_account_key`. |  |
| `gclid` | varchar(255) | attribute | Google Click ID |  |
| `fbclid` | varchar(255) | attribute | Facebook Click ID |  |
| `email_send_id` | varchar | attribute | Identifier of the email send that produced the touchpoint; empty for other channels. |  |
| `email_message_id` | varchar | link source | Email message ID |  |
| `session_id` | varchar | link source | Session ID |  |
| `event_name` | varchar(255) | attribute | Event name if applicable |  |
| `touchpoint_position_in_journey` | number(5,0) | attribute | Sequential position in customer journey (1, 2, 3...) |  |
| `is_first_touch` | boolean | attribute | True if first touchpoint in customer journey |  |
| `is_last_touch` | boolean | attribute | True if last touchpoint before conversion |  |
| `is_converting_touch` | boolean | attribute | True if this touchpoint resulted in conversion |  |
| `days_to_conversion` | number(10,0) | attribute | Days from this touchpoint to conversion |  |
| `hours_to_conversion` | number(10,2) | attribute | Hours from this touchpoint to conversion |  |
| `conversion_occurred` | boolean | attribute | True if customer eventually converted |  |
| `conversion_timestamp` | timestamp_ntz | attribute | Timestamp of conversion |  |
| `conversion_type` | varchar(100) | attribute | Type of conversion (Purchase, Lead, Signup, Download) |  |
| `conversion_value` | number(18,2) | attribute | Value of conversion |  |
| `conversion_order_id` | varchar | attribute | Order ID if conversion was purchase (links to FACT_ORDER) |  |
| `attribution_model` | varchar(100) | attribute | Attribution model used (First Touch, Last Touch, Linear, Time Decay, Position Based, Data Driven) |  |
| `attribution_credit_pct` | number(5,4) | attribute | Percentage of conversion credit (0.0000-1.0000) |  |
| `attributed_revenue` | number(18,2) | attribute | Revenue attributed to this touchpoint |  |
| `attributed_conversions` | number(10,4) | attribute | Fractional conversions attributed |  |
| `touchpoint_cost` | number(18,2) | attribute | Cost of this touchpoint (from ad spend) |  |
| `currency_code` | varchar(3) | attribute | Currency code |  |
| `engagement_time_seconds` | number(10,2) | attribute | Time spent engaging with touchpoint | zero or more |
| `pages_viewed` | number(10,0) | attribute | Pages viewed in session (for website visits) |  |
| `geo_country` | varchar(100) | attribute | Country |  |
| `geo_region` | varchar(100) | attribute | Region |  |
| `geo_city` | varchar(100) | attribute | City |  |
| `touchpoints_before_this` | number(5,0) | attribute | Number of touchpoints before this one in journey |  |
| `touchpoints_after_this` | number(5,0) | attribute | Number of touchpoints after this one (before conversion) |  |
| `total_touchpoints_in_journey` | number(5,0) | attribute | Total touchpoints in complete customer journey |  |
| `journey_stage` | varchar(100) | attribute | Stage in journey (Awareness, Consideration, Decision, Loyalty) |  |
| `is_cross_device_journey` | boolean | attribute | True if customer used multiple devices in journey |  |
| `is_cross_channel_journey` | boolean | attribute | True if customer engaged across multiple channels |  |
| `source_system` | varchar(100) | business key | Source system for touchpoint data | must be filled |
| `source_touchpoint_id` | varchar | attribute | Original touchpoint ID from source |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
| `web_page_property_id` | varchar | link source | Business identifier of the web page; used to find `web_page_key`. |  |
| `ad_account_platform` | varchar | link source | Business identifier of the ad account; used to find `ad_account_key`. |  |

## fact_campaign_performance

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `performance_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `campaign_key` | varchar | link | FK to MARKETING.DIM_CAMPAIGN Text hash in the composite models; -1 when unknown. |  |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE | must be filled |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `campaign_id` | varchar | business key | Business identifier; part of the key of the campaign performance. | must be filled |
| `customer_id` | varchar | business key | Business identifier; part of the key of the campaign performance. | must be filled |
| `event_date` | date | attribute | Event date |  |
| `event_timestamp` | timestamp_ntz | business key | Event timestamp | must be filled; not in the future |
| `event_type` | varchar(50) | attribute | Event type (Sent, Delivered, Opened, Clicked, Converted, Bounced, Unsubscribed) |  |
| `sent_count` | number(3,0) | attribute | Messages sent count (0/1 per row) | zero or more |
| `delivered_count` | number(3,0) | attribute | Messages delivered count | zero or more |
| `opened_count` | number(3,0) | attribute | Opens count | zero or more |
| `clicked_count` | number(3,0) | attribute | Clicks count | zero or more |
| `converted_count` | number(3,0) | attribute | Conversions count | zero or more |
| `bounced_count` | number(3,0) | attribute | Bounces count | zero or more |
| `unsubscribed_count` | number(3,0) | attribute | Unsubscribes count | zero or more |
| `conversion_value` | number(12,2) | attribute | Revenue from conversion (attributed) |  |
| `cost_amount` | number(10,2) | attribute | Allocated marketing cost |  |
| `attribution_model` | varchar(50) | attribute | Attribution model used |  |
| `attribution_weight` | number(5,4) | attribute | Attribution weight |  |
| `device_type` | varchar(50) | attribute | Device type |  |
| `browser` | varchar(50) | attribute | Browser |  |
| `operating_system` | varchar(50) | attribute | Operating system |  |
| `ip_address` | varchar(45) | attribute | IP address |  |
| `city` | varchar(100) | attribute | City from IP |  |
| `country_code` | varchar(3) | attribute | Country from IP |  |
| `click_through_rate` | number(5,4) | attribute | Clicks / Delivered |  |
| `conversion_rate` | number(5,4) | attribute | Conversions / Clicks |  |
| `cost_per_click` | number(10,2) | attribute | Cost / Clicks |  |
| `cost_per_conversion` | number(10,2) | attribute | Cost / Conversions |  |
| `roas` | number(10,2) | attribute | Return on Ad Spend (Revenue / Cost) |  |
| `audience_segment` | varchar(100) | attribute | Target audience segment name |  |
| `campaign_type` | varchar(50) | attribute | Campaign type (e.g., Retention, Acquisition) |  |
| `source_system` | varchar(50) | load metadata | Source marketing platform |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
| `date_key` | number(8,0) | business key | FK to REFERENCE_DATA.DIM_DATE | must be filled |

## fact_customer_acquisition_monthly

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `customer_acquisition_key` |  | derived | Key of the row: one per month. | must be filled |
| `month_start_date_key` |  | derived | TODO: describe |  |
| `marketing_spend` |  | derived | TODO: describe |  |
| `new_customers` |  | derived | Customers whose first order falls in the month. | zero or more |
| `first_order_revenue` |  | derived | TODO: describe |  |
| `revenue_first_90_days` |  | derived | TODO: describe |  |
| `customer_acquisition_cost` |  | derived | TODO: describe |  |
| `average_first_order_value` |  | derived | TODO: describe |  |
| `revenue_per_new_customer_90_days` |  | derived | TODO: describe |  |
| `revenue_90_days_to_cac` |  | derived | TODO: describe |  |

## fact_customer_feedback

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `feedback_key` | varchar | key | Surrogate key for feedback entry Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `channel_key` | varchar | link | FK to REFERENCE_DATA.DIM_CHANNEL (Voice of customer channel) Text hash in the composite models; -1 when unknown. |  |
| `interaction_key` | varchar | link | FK to OPERATIONS.FACT_CUSTOMER_INTERACTION when present Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to MARKETING.DIM_CAMPAIGN when feedback references campaign Text hash in the composite models; -1 when unknown. |  |
| `promotion_key` | varchar | link | FK to MARKETING.DIM_PROMOTION when promotion related Text hash in the composite models; -1 when unknown. |  |
| `offer_key` | varchar | link | FK to MARKETING.DIM_OFFER when offer related Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `customer_id` | varchar | business key | Business identifier; part of the key of the customer feedback. | must be filled |
| `date_key` | number(8,0) | business key | FK to REFERENCE_DATA.DIM_DATE representing feedback date | must be filled |
| `time_key` | number(6,0) | attribute | FK to REFERENCE_DATA.DIM_TIME representing feedback time |  |
| `channel_id` | varchar | link source | Business identifier of the channel; used to find `channel_key`. |  |
| `interaction_id` | varchar | link source | Business identifier of the customer interaction; used to find `interaction_key`. |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `promotion_id` | varchar | link source | Business identifier of the promotion; used to find `promotion_key`. |  |
| `offer_id` | varchar | link source | Business identifier of the offer; used to find `offer_key`. |  |
| `feedback_source` | varchar(50) | business key | Source (Survey, App Review, Social, Email, Chat) | must be filled |
| `feedback_type` | varchar(50) | business key | Type (NPS, CSAT, Comment, Complaint, Suggestion) | must be filled |
| `rating_score` | number(5,2) | attribute | Rating score (1-5, 1-10 depending on channel) |  |
| `nps_value` | number(3,0) | attribute | Net Promoter Score (-100 to 100) |  |
| `sentiment_score` | number(6,3) | attribute | Sentiment score from ML/NLP (-1 to 1) |  |
| `sentiment_label` | varchar(20) | attribute | Sentiment bucket (Positive, Neutral, Negative) |  |
| `topic_tags` | string | attribute | Topic classification tags (comma-separated or JSON) |  |
| `text_feedback` | string | attribute | Raw feedback text |  |
| `language` | varchar(20) | attribute | Language of feedback (ISO 639-1) |  |
| `resolution_status` | varchar(50) | attribute | Status (Open, In Progress, Resolved, Escalated) |  |
| `follow_up_required` | boolean | attribute | True when follow-up action is needed |  |
| `follow_up_owner` | varchar(100) | attribute | Assigned owner/team for follow-up |  |
| `follow_up_due_date` | date | attribute | Due date for action |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Record update timestamp |  |
| `source_system` | varchar(100) | link source | Ingesting platform (survey, social listening, help desk or app store tool) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_customer_touchpoint

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `touchpoint_key` | varchar | key | Surrogate key for customer touchpoint Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `channel_key` | varchar | link | FK to REFERENCE_DATA.DIM_CHANNEL Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to MARKETING.DIM_CAMPAIGN Text hash in the composite models; -1 when unknown. |  |
| `creative_key` | varchar | link | FK to MARKETING.DIM_CREATIVE Text hash in the composite models; -1 when unknown. |  |
| `promotion_key` | varchar | link | FK to MARKETING.DIM_PROMOTION when applicable Text hash in the composite models; -1 when unknown. |  |
| `offer_key` | varchar | link | FK to MARKETING.DIM_OFFER Text hash in the composite models; -1 when unknown. |  |
| `device_key` | varchar | link | FK to REFERENCE_DATA.DIM_DEVICE Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `customer_id` | varchar | business key | Business identifier; part of the key of the customer touchpoint. | must be filled |
| `date_key` | number(8,0) | business key | FK to REFERENCE_DATA.DIM_DATE representing touch date | must be filled |
| `time_key` | number(6,0) | attribute | FK to REFERENCE_DATA.DIM_TIME representing touch time |  |
| `channel_id` | varchar | link source | Business identifier of the channel; used to find `channel_key`. |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `creative_id` | varchar | link source | Business identifier of the creative; used to find `creative_key`. |  |
| `promotion_id` | varchar | link source | Business identifier of the promotion; used to find `promotion_key`. |  |
| `offer_id` | varchar | link source | Business identifier of the offer; used to find `offer_key`. |  |
| `device_id` | varchar | link source | Business identifier of the device; used to find `device_key`. |  |
| `session_id` | varchar | business key | Session identifier to sequence on-site touches | must be filled |
| `touchpoint_type` | varchar(50) | attribute | Type (Impression, Click, View, Call, Chat, Visit) |  |
| `touchpoint_stage` | varchar(50) | attribute | Journey stage (Awareness, Consideration, Conversion, Loyalty) |  |
| `touchpoint_sequence` | number(6,0) | business key | Ordinal sequence number within journey | must be filled |
| `lookback_window_days` | number(6,0) | attribute | Attribution lookback window applied | zero or more |
| `attribution_model` | varchar(50) | attribute | Model (First Touch, Last Touch, Linear, Data-Driven) |  |
| `attribution_weight` | number(10,6) | attribute | Weight contribution from this touch |  |
| `is_primary_touch` | boolean | attribute | True when designated as primary touch for conversion |  |
| `is_conversion_touch` | boolean | attribute | True when touch directly converted |  |
| `conversion_value` | number(12,2) | attribute | Revenue value attributed to this touch |  |
| `conversion_id` | varchar | attribute | Conversion identifier when available |  |
| `next_best_action` | varchar(100) | attribute | Recommended follow-up action from decisioning engine |  |
| `source_system` | varchar(100) | load metadata | Source platform (Attribution, CDP, Journey Orchestration) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |

## fact_digital_interaction

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `digital_interaction_key` | varchar | key | Surrogate key for interaction event Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER when known Text hash in the composite models; -1 when unknown. |  |
| `channel_key` | varchar | link | FK to REFERENCE_DATA.DIM_CHANNEL (Digital group) Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to MARKETING.DIM_CAMPAIGN when attributed Text hash in the composite models; -1 when unknown. |  |
| `creative_key` | varchar | link | FK to MARKETING.DIM_CREATIVE Text hash in the composite models; -1 when unknown. |  |
| `offer_key` | varchar | link | FK to MARKETING.DIM_OFFER when offer displayed Text hash in the composite models; -1 when unknown. |  |
| `device_key` | varchar | link | FK to REFERENCE_DATA.DIM_DEVICE Text hash in the composite models; -1 when unknown. |  |
| `date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `time_key` | integer | time key | FK to REFERENCE_DATA.DIM_TIME |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `session_id` | varchar | business key | Telemetry session identifier | must be filled |
| `event_id` | varchar | business key | Event identifier from analytics platform | must be filled |
| `channel_id` | varchar | link source | Business identifier of the channel; used to find `channel_key`. |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `creative_id` | varchar | link source | Business identifier of the creative; used to find `creative_key`. |  |
| `offer_id` | varchar | link source | Business identifier of the offer; used to find `offer_key`. |  |
| `traffic_source` | varchar(100) | attribute | Source (Direct, Organic Search, Paid Social, Affiliate) |  |
| `medium` | varchar(100) | attribute | Medium (Email, CPC, Display, Referral) |  |
| `utm_source` | varchar(100) | attribute | UTM source tag |  |
| `utm_medium` | varchar(100) | attribute | UTM medium tag |  |
| `utm_campaign` | varchar(100) | attribute | UTM campaign tag |  |
| `page_url` | string | attribute | Full URL of page or screen |  |
| `page_category` | varchar(100) | attribute | Logical category (Menu, Checkout, Loyalty, Article) |  |
| `event_type` | varchar(50) | attribute | Event type (PageView, Click, AddToCart, FormSubmit) |  |
| `event_subtype` | varchar(100) | attribute | Event subtype or custom event name |  |
| `device_id` | varchar | link source | Business identifier of the device; used to find `device_key`. |  |
| `device_type` | varchar(50) | attribute | Device type override (Desktop, Mobile, Tablet) |  |
| `browser` | varchar(50) | attribute | Browser name |  |
| `operating_system` | varchar(50) | attribute | OS name |  |
| `geo_city` | varchar(100) | attribute | Geo-resolved city |  |
| `geo_region` | varchar(100) | attribute | Geo-resolved region/state |  |
| `geo_country_code` | varchar(3) | attribute | ISO country code |  |
| `referrer_url` | string | attribute | Referrer URL |  |
| `experiment_id` | varchar | attribute | Experiment or feature flag identifier |  |
| `is_conversion` | boolean | attribute | True when event meets conversion definition |  |
| `conversion_amount` | number(12,2) | attribute | Attributed conversion revenue |  |
| `click_count` | number(10,0) | attribute | Clicks recorded within event payload | zero or more |
| `dwell_time_seconds` | number(10,2) | attribute | Time on page/section in seconds | zero or more |
| `scroll_depth_pct` | number(5,2) | attribute | Scroll depth percentage |  |
| `bounce_flag` | boolean | attribute | True when session bounced after this touch |  |
| `event_timestamp` | timestamp_ntz | attribute | Event timestamp | not in the future |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Record update timestamp |  |
| `source_system` | varchar(100) | load metadata | Source analytics platform |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_email_send

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `email_send_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to REFERENCE_DATA.DIM_CAMPAIGN Text hash in the composite models; -1 when unknown. |  |
| `channel_key` | varchar | link | FK to MARKETING.DIM_MARKETING_CHANNEL (Email) Text hash in the composite models; -1 when unknown. |  |
| `send_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `send_time_key` | integer | time key | FK to REFERENCE_DATA.DIM_TIME |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `message_id` | varchar | business key | Unique message identifier | must be filled |
| `send_timestamp` | timestamp_ntz | attribute | Email send timestamp | not in the future; not after delivered_timestamp |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `channel_id` | varchar | link source | Business identifier of the marketing channel; used to find `channel_key`. |  |
| `subject_line` | varchar | attribute | Email subject line |  |
| `from_email` | varchar(255) | attribute | Sender email address |  |
| `from_name` | varchar(255) | attribute | Sender display name |  |
| `to_email` | varchar(255) | attribute | Recipient email address |  |
| `email_platform` | varchar(100) | attribute | Email service provider |  |
| `email_template_id` | varchar | attribute | Template identifier |  |
| `email_template_name` | varchar(500) | attribute | Template name |  |
| `is_automated_send` | boolean | attribute | True if automated/triggered email |  |
| `is_transactional` | boolean | attribute | True if transactional email (order confirmation, password reset) |  |
| `automation_workflow_id` | varchar | attribute | Automation workflow ID if applicable |  |
| `ab_test_variant` | varchar(50) | attribute | A/B test variant (A, B, C, Control) |  |
| `delivery_status` | varchar(50) | attribute | Delivery status (Sent, Delivered, Bounced, Deferred, Failed) |  |
| `bounce_type` | varchar(50) | attribute | Bounce type if bounced (Hard, Soft, Block) |  |
| `bounce_reason` | varchar | attribute | Reason for bounce |  |
| `bounce_category` | varchar(100) | attribute | Bounce category (Invalid Domain, Mailbox Full, Spam Block) |  |
| `delivered_timestamp` | timestamp_ntz | attribute | Email delivered timestamp | not before send_timestamp |
| `bounced_timestamp` | timestamp_ntz | attribute | Email bounced timestamp |  |
| `opened` | boolean | attribute | True if email was opened |  |
| `open_count` | number(10,0) | attribute | Number of opens | zero or more |
| `unique_opens` | number(10,0) | attribute | Unique opens (0 or 1) | zero or more |
| `first_open_timestamp` | timestamp_ntz | attribute | First open timestamp |  |
| `last_open_timestamp` | timestamp_ntz | attribute | Last open timestamp |  |
| `clicked` | boolean | attribute | True if any link was clicked |  |
| `click_count` | number(10,0) | attribute | Number of clicks | zero or more |
| `unique_clicks` | number(10,0) | attribute | Unique clicks (0 or 1) | zero or more |
| `first_click_timestamp` | timestamp_ntz | attribute | First click timestamp |  |
| `last_click_timestamp` | timestamp_ntz | attribute | Last click timestamp |  |
| `clicked_urls` | variant | attribute | JSON array of clicked URLs |  |
| `unsubscribed` | boolean | attribute | True if recipient unsubscribed |  |
| `unsubscribe_timestamp` | timestamp_ntz | attribute | Unsubscribe timestamp |  |
| `complained` | boolean | attribute | True if marked as spam |  |
| `complaint_timestamp` | timestamp_ntz | attribute | Spam complaint timestamp |  |
| `time_to_open_minutes` | number(10,2) | attribute | Minutes from send to first open | zero or more |
| `time_to_click_minutes` | number(10,2) | attribute | Minutes from send to first click | zero or more |
| `device_type` | varchar(50) | attribute | Device type used to open (Desktop, Mobile, Tablet) |  |
| `email_client` | varchar(100) | attribute | Email client (Gmail, Outlook, Apple Mail, etc.) |  |
| `operating_system` | varchar(100) | attribute | Operating system |  |
| `geo_country` | varchar(100) | attribute | Country from IP |  |
| `geo_region` | varchar(100) | attribute | Region from IP |  |
| `geo_city` | varchar(100) | attribute | City from IP |  |
| `converted` | boolean | attribute | True if email led to conversion |  |
| `conversion_timestamp` | timestamp_ntz | attribute | Conversion timestamp |  |
| `conversion_revenue` | number(18,2) | attribute | Revenue attributed to this email |  |
| `order_id` | varchar | attribute | Order ID if email led to purchase (links to FACT_ORDER) |  |
| `email_list_id` | varchar | attribute | Mailing list ID |  |
| `email_list_name` | varchar(500) | attribute | Mailing list name |  |
| `segment_id` | varchar | attribute | Segment ID |  |
| `segment_name` | varchar(500) | attribute | Segment name |  |
| `source_system` | varchar(100) | business key | Source System (system_mailchimp, system_sendgrid, etc.) | must be filled |
| `source_system_id` | varchar | attribute | Original message ID from source |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_event_registration

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `event_registration_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `campaign_key` | varchar | link | FK to DIM_CAMPAIGN; -1 when unknown. |  |
| `customer_key` | varchar | link | FK to DIM_CUSTOMER; -1 when unknown. |  |
| `event_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `registered_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `registration_id` | varchar | business key | Business identifier; part of the key of the event registration. | must be filled |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `event_name` | varchar(255) | attribute | TODO: describe |  |
| `event_format` | varchar(50) | attribute | TODO: describe |  |
| `event_date` | date | attribute | TODO: describe |  |
| `registered_date` | date | attribute | TODO: describe |  |
| `has_attended` | boolean | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_marketing_spend_daily

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `spend_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `channel_key` | varchar | link | FK to MARKETING.DIM_MARKETING_CHANNEL Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to MARKETING.DIM_CAMPAIGN Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `date_key` | number(8,0) | business key | FK to REFERENCE_DATA.DIM_DATE | must be filled |
| `channel_id` | varchar | business key | Business identifier; part of the key of the marketing spend daily. | must be filled |
| `campaign_id` | varchar | business key | Business identifier; part of the key of the marketing spend daily. | must be filled |
| `spend_amount` | number(12,2) | attribute | Total daily spend |  |
| `impressions` | number(12,0) | attribute | Total daily impressions | zero or more |
| `clicks` | number(10,0) | attribute | Total daily clicks | zero or more |
| `conversions` | number(10,0) | attribute | Total daily conversions | zero or more |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_organic_performance

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `organic_performance_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `performance_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `organic_record_id` | varchar | business key | Business identifier; part of the key of the organic performance. | must be filled |
| `performance_date` | date | attribute | TODO: describe |  |
| `organic_channel_type` | varchar(50) | attribute | TODO: describe |  |
| `platform` | varchar(50) | attribute | TODO: describe |  |
| `page_or_post` | varchar(500) | attribute | TODO: describe |  |
| `impressions` | number(18,0) | attribute | TODO: describe |  |
| `clicks` | number(18,0) | attribute | TODO: describe |  |
| `engagements` | number(18,0) | attribute | TODO: describe |  |
| `average_position` | number(9,2) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_web_event

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `event_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `web_event_key` | varchar | link | FK to MARKETING.DIM_WEB_EVENT Text hash in the composite models; -1 when unknown. |  |
| `session_key` | varchar | link | FK to MARKETING.FACT_WEB_SESSION Text hash in the composite models; -1 when unknown. |  |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER (if identified) Text hash in the composite models; -1 when unknown. |  |
| `web_page_key` | varchar | link | FK to MARKETING.DIM_WEB_PAGE Text hash in the composite models; -1 when unknown. |  |
| `device_key` | varchar | link | FK to REFERENCE_DATA.DIM_DEVICE Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to MARKETING.DIM_CAMPAIGN Text hash in the composite models; -1 when unknown. |  |
| `product_key` | varchar | link | FK to PRODUCTS.DIM_PRODUCT (if product identified) Text hash in the composite models; -1 when unknown. |  |
| `event_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `event_time_key` | integer | time key | FK to REFERENCE_DATA.DIM_TIME |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `event_timestamp` | timestamp_ntz | business key | Event timestamp (microsecond precision from the analytics export) | must be filled; not in the future |
| `event_name` | varchar(255) | business key | Event name (page_view, purchase, add_to_cart, etc.) | must be filled |
| `web_event_id` | varchar | attribute | Identifier of the event as recorded by the web analytics tool. |  |
| `user_pseudo_id` | varchar | attribute | Anonymous user identifier |  |
| `session_id` | varchar | business key | Session identifier (user_pseudo_id + ga_session_id) | must be filled |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `user_id` | varchar | attribute | User ID if user is authenticated |  |
| `page_location` | varchar | attribute | Full page URL |  |
| `page_referrer` | varchar | attribute | Referring page URL |  |
| `web_page_id` | varchar | link source | Business identifier of the web page; used to find `web_page_key`. |  |
| `page_title` | varchar | attribute | Page title |  |
| `device_id` | varchar | link source | Business identifier of the device; used to find `device_key`. |  |
| `platform` | varchar(50) | attribute | Platform (web, ios, android) |  |
| `app_info_id` | varchar | attribute | App bundle ID (for mobile apps) |  |
| `app_info_version` | varchar(100) | attribute | App version |  |
| `event_params` | variant | attribute | JSON object with all event parameters |  |
| `engagement_time_msec` | number(18,0) | attribute | Engagement time in milliseconds |  |
| `session_engaged` | number(1,0) | attribute | 0 or 1 indicating session engagement |  |
| `page_view_count` | number(10,0) | attribute | Page view count within session | zero or more |
| `ecommerce_transaction_id` | varchar | attribute | Transaction/order ID |  |
| `ecommerce_value` | number(18,2) | attribute | Transaction value |  |
| `ecommerce_tax` | number(18,2) | attribute | Tax amount |  |
| `ecommerce_shipping` | number(18,2) | attribute | Shipping amount |  |
| `ecommerce_currency` | varchar(3) | attribute | Currency code |  |
| `ecommerce_coupon` | varchar(255) | attribute | Coupon code |  |
| `ecommerce_items` | variant | attribute | JSON array of items in transaction |  |
| `item_id` | varchar | attribute | Product/item ID |  |
| `item_name` | varchar(500) | attribute | Product/item name |  |
| `item_brand` | varchar(255) | attribute | Product brand |  |
| `item_category` | varchar(255) | attribute | Product category |  |
| `item_variant` | varchar(255) | attribute | Product variant |  |
| `item_price` | number(18,2) | attribute | Item price |  |
| `item_quantity` | number(18,2) | attribute | Item quantity | zero or more |
| `video_provider` | varchar(100) | attribute | Video provider (youtube, vimeo, etc.) |  |
| `video_title` | varchar(500) | attribute | Video title |  |
| `video_url` | varchar | attribute | Video URL |  |
| `video_current_time` | number(10,2) | attribute | Video playback position (seconds) |  |
| `video_duration` | number(10,2) | attribute | Total video duration (seconds) |  |
| `video_percent` | number(5,2) | attribute | Video completion percentage |  |
| `scroll_percent_depth` | number(5,2) | attribute | Scroll depth percentage |  |
| `file_extension` | varchar(50) | attribute | Downloaded file extension |  |
| `file_name` | varchar(500) | attribute | Downloaded file name |  |
| `link_url` | varchar | attribute | Download link URL |  |
| `campaign_source` | varchar(255) | attribute | Campaign source (UTM) |  |
| `campaign_medium` | varchar(255) | attribute | Campaign medium (UTM) |  |
| `campaign_name` | varchar(255) | attribute | Campaign name (UTM) |  |
| `campaign_term` | varchar(255) | attribute | Campaign term (UTM) |  |
| `campaign_content` | varchar(255) | attribute | Campaign content (UTM) |  |
| `campaign_id` | varchar | link source | Campaign ID |  |
| `gclid` | varchar(255) | attribute | Google Click ID |  |
| `event_value_in_usd` | number(18,2) | attribute | Event value in USD (for conversion events) |  |
| `is_conversion_event` | boolean | attribute | True if this is a conversion event |  |
| `is_key_event` | boolean | attribute | True if this is a key event (goal) |  |
| `is_page_view` | boolean | attribute | True if page_view event |  |
| `is_ecommerce_event` | boolean | attribute | True if e-commerce event |  |
| `is_engagement_event` | boolean | attribute | True if user engagement event |  |
| `geo_country` | varchar(100) | attribute | Country |  |
| `geo_region` | varchar(100) | attribute | Region |  |
| `geo_city` | varchar(100) | attribute | City |  |
| `privacy_info` | variant | attribute | JSON with privacy/consent settings |  |
| `ads_storage_status` | varchar(50) | attribute | Ads storage consent status |  |
| `analytics_storage_status` | varchar(50) | attribute | Analytics storage consent status |  |
| `order_id` | varchar | attribute | Order ID (links to FACT_ORDER if transaction mapped) |  |
| `product_id` | varchar | link source | Business identifier of the product; used to find `product_key`. |  |
| `web_property_id` | varchar | link source | Web property ID |  |
| `stream_id` | varchar | attribute | Web data stream ID |  |
| `source_system` | varchar(50) | load metadata | Source System |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_web_session

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `session_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER (if user identified) Text hash in the composite models; -1 when unknown. |  |
| `device_key` | varchar | link | FK to REFERENCE_DATA.DIM_DEVICE Text hash in the composite models; -1 when unknown. |  |
| `landing_page_key` | varchar | link | FK to MARKETING.DIM_WEB_PAGE (landing page) Text hash in the composite models; -1 when unknown. |  |
| `exit_page_key` | varchar | link | FK to MARKETING.DIM_WEB_PAGE (exit page) Text hash in the composite models; -1 when unknown. |  |
| `channel_key` | varchar | link | FK to MARKETING.DIM_MARKETING_CHANNEL Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to REFERENCE_DATA.DIM_CAMPAIGN (if attributed) Text hash in the composite models; -1 when unknown. |  |
| `session_start_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `session_start_time_key` | integer | time key | FK to REFERENCE_DATA.DIM_TIME |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `session_id` | varchar | business key | Session identifier (anonymous user ID plus session number) | must be filled |
| `user_pseudo_id` | varchar | attribute | Anonymous user identifier (cookie-based) |  |
| `ga_session_id` | varchar | attribute | Session ID |  |
| `session_start_timestamp` | timestamp_ntz | attribute | Session start timestamp |  |
| `session_end_timestamp` | timestamp_ntz | attribute | Session end timestamp (derived from last event) |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `device_id` | varchar | link source | Business identifier of the device; used to find `device_key`. |  |
| `landing_page_id` | varchar | link source | Business identifier of the web page; used to find `landing_page_key`. |  |
| `exit_page_id` | varchar | link source | Business identifier of the web page; used to find `exit_page_key`. |  |
| `channel_id` | varchar | link source | Business identifier of the marketing channel; used to find `channel_key`. |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `traffic_source` | varchar(255) | attribute | Traffic source (google, facebook, direct, etc.) |  |
| `traffic_medium` | varchar(255) | attribute | Traffic medium (organic, cpc, referral, email, etc.) |  |
| `traffic_campaign` | varchar(255) | attribute | Campaign name from UTM or auto-tagged |  |
| `traffic_content` | varchar(500) | attribute | UTM content parameter |  |
| `traffic_term` | varchar(500) | attribute | UTM term parameter (keywords) |  |
| `gclid` | varchar(255) | attribute | Google Click ID for Google Ads attribution |  |
| `fbclid` | varchar(255) | attribute | Facebook Click ID for Facebook Ads attribution |  |
| `geo_country` | varchar(100) | attribute | Country |  |
| `geo_region` | varchar(100) | attribute | Region/State |  |
| `geo_city` | varchar(100) | attribute | City |  |
| `geo_continent` | varchar(50) | attribute | Continent |  |
| `device_category` | varchar(50) | attribute | Device category (mobile, desktop, tablet) |  |
| `device_mobile_brand_name` | varchar(100) | attribute | Mobile device brand |  |
| `device_mobile_model_name` | varchar(100) | attribute | Mobile device model |  |
| `device_operating_system` | varchar(100) | attribute | Operating system |  |
| `device_browser` | varchar(100) | attribute | Browser |  |
| `page_views` | number(10,0) | attribute | Number of page views in session |  |
| `unique_pages_viewed` | number(10,0) | attribute | Number of unique pages viewed |  |
| `screen_views` | number(10,0) | attribute | Screen views (app events) |  |
| `event_count` | number(10,0) | attribute | Total events in session | zero or more |
| `engagement_time_msec` | number(18,0) | attribute | User engagement time in milliseconds |  |
| `session_duration_seconds` | number(10,2) | attribute | Session duration in seconds | zero or more |
| `is_engaged_session` | boolean | attribute | True if session is engaged (>10s or 2+ pages or conversion) |  |
| `is_bounce` | boolean | attribute | True if bounce (single page, <10s) |  |
| `bounce_rate` | number(5,4) | attribute | Bounce rate (0 or 1 for single session, aggregated for reports) |  |
| `conversion_events` | number(10,0) | attribute | Number of conversion events |  |
| `key_events` | number(10,0) | attribute | Number of key events (goals) |  |
| `ecommerce_purchase_count` | number(10,0) | attribute | Number of purchases in session | zero or more |
| `ecommerce_purchase_revenue` | number(18,2) | attribute | Total purchase revenue |  |
| `ecommerce_items_purchased` | number(10,0) | attribute | Total items purchased |  |
| `view_item_events` | number(10,0) | attribute | Product view events |  |
| `add_to_cart_events` | number(10,0) | attribute | Add to cart events |  |
| `begin_checkout_events` | number(10,0) | attribute | Begin checkout events |  |
| `is_new_user` | boolean | attribute | True if first session for user |  |
| `is_returning_user` | boolean | attribute | True if returning user |  |
| `user_lifetime_sessions` | number(10,0) | attribute | Total lifetime sessions for this user |  |
| `is_first_touch_session` | boolean | attribute | True if this is first session in customer journey |  |
| `is_last_touch_session` | boolean | attribute | True if this is last session before conversion |  |
| `days_since_last_session` | number(10,0) | attribute | Days since previous session for this user |  |
| `orders_placed` | number(10,0) | attribute | Orders placed in session (links to FACT_ORDER) |  |
| `support_tickets_created` | number(10,0) | attribute | Support tickets created in session |  |
| `web_property_id` | varchar | business key | Web property ID | must be filled |
| `stream_id` | varchar | attribute | Web data stream ID |  |
| `source_system` | varchar(50) | load metadata | Source System (system_google_analytics_4) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
