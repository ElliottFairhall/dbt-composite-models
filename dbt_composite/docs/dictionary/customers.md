# Customers data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_customer_preference

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `preference_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `customer_id` | varchar | business key | Business identifier; part of the key of the customer preference. | must be filled |
| `source_system` | varchar(100) | load metadata | Origin system delivering preference data |  |
| `preference_type` | varchar(100) | business key | Type of preference (Content, Channel, Frequency, Social) | must be filled |
| `preference_value` | varchar(255) | attribute | Value or label representing the preference |  |
| `social_platform` | varchar(50) | attribute | Platform when preference is social-specific (Instagram, TikTok, etc.) |  |
| `content_interest` | varchar(100) | attribute | Interest category (Wellness, Promotions, Recipes) |  |
| `send_frequency` | varchar(50) | attribute | Preferred outreach cadence (Daily, Weekly, Monthly, Triggered) |  |
| `quiet_hours_start` | time | attribute | Start of do-not-disturb window in customer timezone |  |
| `quiet_hours_end` | time | attribute | End of do-not-disturb window |  |
| `blackout_start_date` | date | attribute | Start date of temporary blackout period |  |
| `blackout_end_date` | date | attribute | End date of temporary blackout period |  |
| `is_opted_in` | boolean | attribute | True when customer explicitly opted into this preference/channel |  |
| `opt_in_source` | varchar(100) | attribute | Where consent was captured (Web, App, Store, Social) |  |
| `opt_in_timestamp` | timestamp_ntz | attribute | Timestamp of most recent opt-in |  |
| `opt_out_timestamp` | timestamp_ntz | attribute | Timestamp of most recent opt-out |  |
| `preference_rank` | number(5,0) | attribute | Rank ordering when multiple preferences exist of same type |  |
| `notes` | string | attribute | Free-form metadata or preference attributes JSON |  |
| `created_by` | varchar(100) | attribute | Creating user/process |  |
| `updated_by` | varchar(100) | attribute | Updating user/process |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_membership

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `membership_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `membership_durable_key` | varchar | durable key | The same for every version of one membership. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | Current version flag |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL=current) |  |
| `md5_hash` | varchar | version | Hashdiff (hex) of Type-2 tracked attributes to detect changes |  |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `membership_id` | varchar | business key | Unique membership ID | must be filled |
| `customer_id` | varchar | link source | Customer business ID (denormalised) |  |
| `program_name` | varchar(100) | attribute | Membership/loyalty program name |  |
| `program_type` | varchar(50) | attribute | Program type (Loyalty, Subscription, VIP, Employee) |  |
| `membership_tier` | varchar(50) | attribute | Tier (Bronze, Silver, Gold, Platinum, Diamond) |  |
| `tier_rank` | number(3,0) | attribute | Numeric tier rank |  |
| `enrollment_date` | date | attribute | Enrolment date |  |
| `enrollment_channel` | varchar(50) | attribute | Enrolment channel |  |
| `membership_status` | varchar(20) | attribute | Status (Active, Suspended, Expired, Cancelled) |  |
| `renewal_date` | date | attribute | Next renewal date |  |
| `expiration_date` | date | attribute | Expiration date |  |
| `cancellation_date` | date | attribute | Cancellation date |  |
| `cancellation_reason` | varchar(255) | attribute | Cancellation reason |  |
| `points_balance` | number(12,0) | attribute | Current points balance |  |
| `points_earned_lifetime` | number(12,0) | attribute | Lifetime points earned |  |
| `points_redeemed_lifetime` | number(12,0) | attribute | Lifetime points redeemed |  |
| `tier_qualifying_spend` | number(12,2) | attribute | Spend toward next tier |  |
| `tier_qualifying_threshold` | number(12,2) | attribute | Spend threshold for next tier |  |
| `is_paid_membership` | boolean | attribute | Paid subscription flag |  |
| `subscription_fee` | number(10,2) | attribute | Subscription fee |  |
| `subscription_frequency` | varchar(20) | attribute | Billing frequency |  |
| `payment_method` | varchar(50) | attribute | Payment method |  |
| `auto_renew` | boolean | attribute | Auto-renewal enabled |  |
| `last_activity_date` | date | attribute | Last membership activity date |  |
| `days_since_activity` | number(10,0) | attribute | Days since last activity |  |
| `total_visits` | number(10,0) | attribute | Total visits since enrolment |  |
| `total_transactions` | number(10,0) | attribute | Total member transactions |  |
| `member_lifetime_value` | number(18,2) | attribute | Lifetime value as member |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Origin system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_customer_score

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `customer_score_key` | varchar | key | Surrogate key for score record Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `customer_id` | varchar | business key | Business identifier; part of the key of the customer score. | must be filled |
| `score_type` | varchar(50) | business key | Score type (Churn, Propensity, Lifetime Value, Affinity) | must be filled |
| `score_name` | varchar(100) | attribute | Specific model name or version (e.g., CHURN_V3) |  |
| `score_value` | number(18,6) | attribute | Numeric value generated by model |  |
| `score_percentile` | number(5,2) | attribute | Percentile ranking (0-100) |  |
| `score_bucket` | varchar(50) | attribute | Bucket label (High, Medium, Low) |  |
| `score_date` | date | business key | Business date representing score effective date | must be filled |
| `lookback_window_days` | number(6,0) | attribute | Lookback window used by model | zero or more |
| `model_version` | varchar(50) | attribute | Model or notebook version identifier |  |
| `model_run_id` | varchar | business key | Unique execution/run identifier | must be filled |
| `threshold_low` | number(18,6) | attribute | Lower threshold for bucket segmentation |  |
| `threshold_high` | number(18,6) | attribute | Upper threshold for bucket segmentation |  |
| `is_actionable` | boolean | attribute | True when score meets action criteria |  |
| `next_best_action` | varchar(100) | attribute | Recommended action (Promo, Outreach, Suppress) |  |
| `score_explanation` | variant | attribute | Explainability payload (feature contributions, SHAP values) |  |
| `source_system` | varchar(100) | load metadata | Modeling or ML platform (Snowpark, SageMaker, Databricks) |  |
| `batch_id` | varchar | load metadata | ETL or model batch identifier |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |

## fact_membership_activity

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `membership_activity_key` | varchar | key | Surrogate key for membership activity Text hash in the composite models; -1 when unknown. | must be filled |
| `membership_key` | varchar | link | FK to DIM_MEMBERSHIP Text hash in the composite models; -1 when unknown. |  |
| `customer_key` | varchar | link | FK to DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `promotion_key` | varchar | link | FK to DIM_PROMOTION when triggered by a promotion Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `membership_id` | varchar | business key | Business identifier; part of the key of the membership activity. | must be filled |
| `customer_id` | varchar | business key | Business identifier; part of the key of the membership activity. | must be filled |
| `date_key` | number(8,0) | business key | Date surrogate key | must be filled |
| `time_key` | number(6,0) | attribute | Time surrogate key |  |
| `activity_type` | varchar(50) | business key | Type (Earn, Redeem, Adjustment, Bonus, Tier Evaluation) | must be filled |
| `activity_subtype` | varchar(50) | attribute | Subtype or reward campaign identifier |  |
| `points_earned` | number(10,0) | attribute | Points earned |  |
| `points_redeemed` | number(10,0) | attribute | Points redeemed |  |
| `tier_name_before` | varchar(50) | attribute | Tier before activity |  |
| `tier_name_after` | varchar(50) | attribute | Tier after activity |  |
| `qualifying_spend_amount` | number(12,2) | attribute | Spend contributing to tier qualification |  |
| `activity_value_amount` | number(12,2) | attribute | Monetary value of activity (gift card, coupon, etc.) |  |
| `order_id` | varchar | attribute | Related order identifier when applicable |  |
| `promotion_id` | varchar | link source | Business identifier of the promotion; used to find `promotion_key`. |  |
| `source_system` | varchar(50) | load metadata | Source loyalty platform |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Record update timestamp |  |
