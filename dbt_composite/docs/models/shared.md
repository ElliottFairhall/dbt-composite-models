# Shared models

Last updated: 2026-12-23 · commit 28d0a157d

7 models. Back to the [index](index.md).

### bridge_customer_identity

The shared ID of every customer source record. Records linked directly or through others share it. dbt composite model: table; reads stg_identity_customer and bridge_customer_match.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | incremental |

Quality rules (warnings, from `meta.dq`): must be filled: `record_key`, `unified_customer_id`.

### bridge_customer_match

Pairs of source records that look alike: the rule that says so and what follows. 'auto' links them, 'review' asks a person, 'split' keeps them apart. dbt composite model: table; reads stg_identity_customer.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `customer_match_key`, `left_record_key`, `right_record_key`, `match_rule`.

### dim_customer

Customer master (conformed) SCD2 with MD5 hashdiff to avoid unnecessary versioning. ENHANCED: Unified customer 360 view; other systems' IDs sit in DIM_SOURCE_ID for cross-system customer matching and MDM-style deduplication. Supports B2B/B2C classification and multi-source tracking. dbt composite model: Type 2 dimension; key customer_key is a hash of the business key (customer_id); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_customer.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_customer` |
| Key | `customer_key`, a hash of the business key |
| Business key | `customer_id` |
| History table | `ods_customer` |
| Durable key | `customer_durable_key`, the same for every version |
| Reports reading it | `dt_ar_aging_summary`, `dt_customer_lifetime_value`, `dt_customer_marketing_360`, `dt_customer_value_segments` |
| Joined from | `dim_account`, `dim_contact`, `dim_contract`, `dim_customer_preference`, `dim_membership`, `dim_product_user`, `dim_project`, `dim_subscription`, `fact_abandoned_cart`, `fact_ar_invoice`, `fact_ar_receipt`, `fact_attribution_touchpoint`, `fact_campaign_performance`, `fact_customer_feedback`, `fact_customer_interaction`, `fact_customer_score`, `fact_customer_touchpoint`, `fact_data_request`, `fact_digital_interaction`, `fact_email_send`, `fact_event_registration`, `fact_general_ledger`, `fact_inventory_transaction`, `fact_invoice`, `fact_membership_activity`, `fact_order`, `fact_order_return`, `fact_payment`, `fact_payment_transaction`, `fact_pipeline_snapshot_daily`, `fact_revenue_schedule`, `fact_shipment`, `fact_support_ticket`, `fact_table_reservation`, `fact_ticket_message`, `fact_usage_record`, `fact_web_event`, `fact_web_session` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `master_customer_key` | `dim_customer` (durable key) | master_customer_id | parent or manager |

Quality rules (warnings, from `meta.dq`): must be filled: `customer_key`, `customer_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `customer_key` | derived | added by the model |
| `master_customer_key` | derived | added by the model |
| `push_notification_opt_in` | boolean |  |
| `phone_opt_in` | boolean |  |
| `sms_opt_in` | boolean |  |
| `email_opt_in` | boolean |  |
| `time_zone` | varchar(50) |  |
| `preferred_contact_method` | varchar(20) |  |
| `customer_since_date` | date |  |
| `monetary_score` | number(3, 0) |  |
| `frequency_score` | number(3, 0) |  |
| `recency_days` | number(10, 0) |  |
| `total_orders` | number(10, 0) |  |
| `rfm_segment` | varchar(20) |  |
| `lifecycle_stage` | varchar(50) |  |
| `customer_status` | varchar(20) |  |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `customer_id` | varchar | business key |
| `first_name` | varchar(100) |  |
| `last_name` | varchar(100) |  |
| `middle_name` | varchar(100) |  |
| `full_name` | varchar(300) |  |
| `date_of_birth` | date |  |
| `primary_email` | varchar(255) |  |
| `secondary_email` | varchar(255) |  |
| `primary_phone` | varchar(30) |  |
| `secondary_phone` | varchar(30) |  |
| `address_line_1` | varchar(255) |  |
| `address_line_2` | varchar(255) |  |
| `city` | varchar(100) |  |
| `state_province` | varchar(100) |  |
| `postal_code` | varchar(20) |  |
| `country_code` | varchar(3) |  |
| `customer_type` | varchar(50) |  |
| `gender` | varchar(20) |  |
| `preferred_language` | varchar(10) |  |
| `nationality` | varchar(100) |  |
| `communication_preference` | varchar(50) |  |
| `is_email_opted_in` | boolean |  |
| `is_sms_opted_in` | boolean |  |
| `is_push_opted_in` | boolean |  |
| `is_mail_opted_in` | boolean |  |
| `gdpr_consent_date` | date |  |
| `gdpr_consent_version` | varchar(50) |  |
| `first_order_date` | date |  |
| `last_order_date` | date |  |
| `total_order_count` | number(10,0) |  |
| `total_lifetime_value` | number(18,2) |  |
| `average_order_value` | number(10,2) |  |
| `customer_tier` | varchar(50) |  |
| `customer_segment` | varchar(100) |  |
| `rfm_recency_score` | number(3,0) |  |
| `rfm_frequency_score` | number(3,0) |  |
| `rfm_monetary_score` | number(3,0) |  |
| `acquisition_source` | varchar(100) |  |
| `acquisition_campaign_id` | varchar |  |
| `acquisition_date` | date |  |
| `is_active` | boolean |  |
| `is_employee` | boolean |  |
| `is_test_account` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `attributes` | variant |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |
| `master_customer_id` | varchar |  |

</details>

### dim_unified_customer

One row per person or business: the best value of each field from its source records. Marketing consent takes the most restrictive answer. dbt composite model: table; reads bridge_customer_identity and stg_identity_customer.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `unified_customer_id`.

### ods_customer

History of the customer: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_customer.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_customer` |

### stg_customer

Staging view of customer: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_customer` |
| Business key | `customer_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id`, `source_system` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `push_notification_opt_in` | boolean |  |
| `phone_opt_in` | boolean |  |
| `sms_opt_in` | boolean |  |
| `email_opt_in` | boolean |  |
| `time_zone` | varchar(50) |  |
| `preferred_contact_method` | varchar(20) |  |
| `customer_since_date` | date |  |
| `monetary_score` | number(3, 0) |  |
| `frequency_score` | number(3, 0) |  |
| `recency_days` | number(10, 0) |  |
| `total_orders` | number(10, 0) |  |
| `rfm_segment` | varchar(20) |  |
| `lifecycle_stage` | varchar(50) |  |
| `customer_status` | varchar(20) |  |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `customer_id` | varchar | business key |
| `first_name` | varchar(100) |  |
| `last_name` | varchar(100) |  |
| `middle_name` | varchar(100) |  |
| `full_name` | varchar(300) |  |
| `date_of_birth` | date |  |
| `primary_email` | varchar(255) |  |
| `secondary_email` | varchar(255) |  |
| `primary_phone` | varchar(30) |  |
| `secondary_phone` | varchar(30) |  |
| `address_line_1` | varchar(255) |  |
| `address_line_2` | varchar(255) |  |
| `city` | varchar(100) |  |
| `state_province` | varchar(100) |  |
| `postal_code` | varchar(20) |  |
| `country_code` | varchar(3) |  |
| `customer_type` | varchar(50) |  |
| `gender` | varchar(20) |  |
| `preferred_language` | varchar(10) |  |
| `nationality` | varchar(100) |  |
| `communication_preference` | varchar(50) |  |
| `is_email_opted_in` | boolean |  |
| `is_sms_opted_in` | boolean |  |
| `is_push_opted_in` | boolean |  |
| `is_mail_opted_in` | boolean |  |
| `gdpr_consent_date` | date |  |
| `gdpr_consent_version` | varchar(50) |  |
| `first_order_date` | date |  |
| `last_order_date` | date |  |
| `total_order_count` | number(10,0) |  |
| `total_lifetime_value` | number(18,2) |  |
| `average_order_value` | number(10,2) |  |
| `customer_tier` | varchar(50) |  |
| `customer_segment` | varchar(100) |  |
| `rfm_recency_score` | number(3,0) |  |
| `rfm_frequency_score` | number(3,0) |  |
| `rfm_monetary_score` | number(3,0) |  |
| `acquisition_source` | varchar(100) |  |
| `acquisition_campaign_id` | varchar |  |
| `acquisition_date` | date |  |
| `is_active` | boolean |  |
| `is_employee` | boolean |  |
| `is_test_account` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `attributes` | variant |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |
| `master_customer_id` | varchar |  |

</details>

### stg_identity_customer

One row per customer source record (system and ID together), with the values matching compares, cleaned the same way for every system.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_customer` |
| Business key |  |
| Left out of history |  |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `push_notification_opt_in` | boolean |  |
| `phone_opt_in` | boolean |  |
| `sms_opt_in` | boolean |  |
| `email_opt_in` | boolean |  |
| `time_zone` | varchar(50) |  |
| `preferred_contact_method` | varchar(20) |  |
| `customer_since_date` | date |  |
| `monetary_score` | number(3, 0) |  |
| `frequency_score` | number(3, 0) |  |
| `recency_days` | number(10, 0) |  |
| `total_orders` | number(10, 0) |  |
| `rfm_segment` | varchar(20) |  |
| `lifecycle_stage` | varchar(50) |  |
| `customer_status` | varchar(20) |  |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `customer_id` | varchar |  |
| `first_name` | varchar(100) |  |
| `last_name` | varchar(100) |  |
| `middle_name` | varchar(100) |  |
| `full_name` | varchar(300) |  |
| `date_of_birth` | date |  |
| `primary_email` | varchar(255) |  |
| `secondary_email` | varchar(255) |  |
| `primary_phone` | varchar(30) |  |
| `secondary_phone` | varchar(30) |  |
| `address_line_1` | varchar(255) |  |
| `address_line_2` | varchar(255) |  |
| `city` | varchar(100) |  |
| `state_province` | varchar(100) |  |
| `postal_code` | varchar(20) |  |
| `country_code` | varchar(3) |  |
| `customer_type` | varchar(50) |  |
| `gender` | varchar(20) |  |
| `preferred_language` | varchar(10) |  |
| `nationality` | varchar(100) |  |
| `communication_preference` | varchar(50) |  |
| `is_email_opted_in` | boolean |  |
| `is_sms_opted_in` | boolean |  |
| `is_push_opted_in` | boolean |  |
| `is_mail_opted_in` | boolean |  |
| `gdpr_consent_date` | date |  |
| `gdpr_consent_version` | varchar(50) |  |
| `first_order_date` | date |  |
| `last_order_date` | date |  |
| `total_order_count` | number(10,0) |  |
| `total_lifetime_value` | number(18,2) |  |
| `average_order_value` | number(10,2) |  |
| `customer_tier` | varchar(50) |  |
| `customer_segment` | varchar(100) |  |
| `rfm_recency_score` | number(3,0) |  |
| `rfm_frequency_score` | number(3,0) |  |
| `rfm_monetary_score` | number(3,0) |  |
| `acquisition_source` | varchar(100) |  |
| `acquisition_campaign_id` | varchar |  |
| `acquisition_date` | date |  |
| `is_active` | boolean |  |
| `is_employee` | boolean |  |
| `is_test_account` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `attributes` | variant |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |
| `master_customer_id` | varchar |  |

</details>
