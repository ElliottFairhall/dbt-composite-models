# Shared source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## bridge_customer_identity

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `previous_unified_customer_id` |  | model SQL | See the model SQL. |  | new |
| `previous_unified_customer_id` | varchar | model SQL | See the model SQL. |  | new |

## bridge_customer_match

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `customer_match_key` |  | model SQL | See the model SQL. |  | new |
| `left_record_key` |  | model SQL | See the model SQL. |  | new |
| `right_record_key` |  | model SQL | See the model SQL. |  | new |
| `match_rule` |  | model SQL | See the model SQL. |  | new |
| `match_action` |  | model SQL | See the model SQL. |  | new |
| `o` |  | model SQL | See the model SQL. |  | new |

## dim_customer

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `customer_key` | varchar | derived | md5 of the version's row key and its valid_from. | CUSTOMER_KEY | was a number; now a text hash |
| `customer_durable_key` | varchar | derived | md5 of the business key (customer_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `master_customer_key` | varchar | derived | Hash of feed master_customer_id gives the parent's durable key. | MASTER_CUSTOMER_KEY | was a number; now a text hash |
| `push_notification_opt_in` | boolean | stg_dim_customer.push_notification_opt_in | Passed through from the version's history row. | PUSH_NOTIFICATION_OPT_IN | same |
| `phone_opt_in` | boolean | stg_dim_customer.phone_opt_in | Passed through from the version's history row. | PHONE_OPT_IN | same |
| `sms_opt_in` | boolean | stg_dim_customer.sms_opt_in | Passed through from the version's history row. | SMS_OPT_IN | same |
| `email_opt_in` | boolean | stg_dim_customer.email_opt_in | Passed through from the version's history row. | EMAIL_OPT_IN | same |
| `time_zone` | varchar(50) | stg_dim_customer.time_zone | Passed through from the version's history row. | TIME_ZONE | same |
| `preferred_contact_method` | varchar(20) | stg_dim_customer.preferred_contact_method | Passed through from the version's history row. | PREFERRED_CONTACT_METHOD | same |
| `customer_since_date` | date | stg_dim_customer.customer_since_date | Passed through from the version's history row. | CUSTOMER_SINCE_DATE | same |
| `monetary_score` | number(3, 0) | stg_dim_customer.monetary_score | Passed through from the version's history row. | MONETARY_SCORE | same |
| `frequency_score` | number(3, 0) | stg_dim_customer.frequency_score | Passed through from the version's history row. | FREQUENCY_SCORE | same |
| `recency_days` | number(10, 0) | stg_dim_customer.recency_days | Passed through from the version's history row. | RECENCY_DAYS | same |
| `total_orders` | number(10, 0) | stg_dim_customer.total_orders | Passed through from the version's history row. | TOTAL_ORDERS | same |
| `rfm_segment` | varchar(20) | stg_dim_customer.rfm_segment | Passed through from the version's history row. | RFM_SEGMENT | same |
| `lifecycle_stage` | varchar(50) | stg_dim_customer.lifecycle_stage | Passed through from the version's history row. | LIFECYCLE_STAGE | same |
| `customer_status` | varchar(20) | stg_dim_customer.customer_status | Passed through from the version's history row. | CUSTOMER_STATUS | same |
| `load_timestamp` | timestamp_ntz | stg_dim_customer.load_timestamp | Passed through from the version's history row. | LOAD_TIMESTAMP | same |
| `is_deleted` | boolean | stg_dim_customer.is_deleted | Passed through from the version's history row. |  | new |
| `customer_id` | varchar | stg_dim_customer.customer_id | Passed through from the version's history row. | CUSTOMER_ID | same |
| `first_name` | varchar(100) | stg_dim_customer.first_name | Passed through from the version's history row. | FIRST_NAME | type was varchar |
| `last_name` | varchar(100) | stg_dim_customer.last_name | Passed through from the version's history row. | LAST_NAME | type was varchar |
| `middle_name` | varchar(100) | stg_dim_customer.middle_name | Passed through from the version's history row. | MIDDLE_NAME | type was varchar |
| `full_name` | varchar(300) | stg_dim_customer.full_name | Passed through from the version's history row. | FULL_NAME | type was varchar |
| `date_of_birth` | date | stg_dim_customer.date_of_birth | Passed through from the version's history row. | DATE_OF_BIRTH | same |
| `primary_email` | varchar(255) | stg_dim_customer.primary_email | Passed through from the version's history row. | PRIMARY_EMAIL | type was varchar |
| `secondary_email` | varchar(255) | stg_dim_customer.secondary_email | Passed through from the version's history row. | SECONDARY_EMAIL | type was varchar |
| `primary_phone` | varchar(30) | stg_dim_customer.primary_phone | Passed through from the version's history row. | PRIMARY_PHONE | type was varchar |
| `secondary_phone` | varchar(30) | stg_dim_customer.secondary_phone | Passed through from the version's history row. | SECONDARY_PHONE | type was varchar |
| `address_line_1` | varchar(255) | stg_dim_customer.address_line_1 | Passed through from the version's history row. | ADDRESS_LINE_1 | type was varchar |
| `address_line_2` | varchar(255) | stg_dim_customer.address_line_2 | Passed through from the version's history row. | ADDRESS_LINE_2 | type was varchar |
| `city` | varchar(100) | stg_dim_customer.city | Passed through from the version's history row. | CITY | type was varchar |
| `state_province` | varchar(100) | stg_dim_customer.state_province | Passed through from the version's history row. | STATE_PROVINCE | type was varchar |
| `postal_code` | varchar(20) | stg_dim_customer.postal_code | Passed through from the version's history row. | POSTAL_CODE | type was varchar |
| `country_code` | varchar(3) | stg_dim_customer.country_code | Passed through from the version's history row. | COUNTRY_CODE | same |
| `customer_type` | varchar(50) | stg_dim_customer.customer_type | Passed through from the version's history row. | CUSTOMER_TYPE | type was varchar(20) |
| `gender` | varchar(20) | stg_dim_customer.gender | Passed through from the version's history row. | GENDER | type was varchar |
| `preferred_language` | varchar(10) | stg_dim_customer.preferred_language | Passed through from the version's history row. | PREFERRED_LANGUAGE | same |
| `nationality` | varchar(100) | stg_dim_customer.nationality | Passed through from the version's history row. |  | new |
| `communication_preference` | varchar(50) | stg_dim_customer.communication_preference | Passed through from the version's history row. |  | new |
| `is_email_opted_in` | boolean | stg_dim_customer.is_email_opted_in | Passed through from the version's history row. |  | new |
| `is_sms_opted_in` | boolean | stg_dim_customer.is_sms_opted_in | Passed through from the version's history row. |  | new |
| `is_push_opted_in` | boolean | stg_dim_customer.is_push_opted_in | Passed through from the version's history row. |  | new |
| `is_mail_opted_in` | boolean | stg_dim_customer.is_mail_opted_in | Passed through from the version's history row. |  | new |
| `gdpr_consent_date` | date | stg_dim_customer.gdpr_consent_date | Passed through from the version's history row. | GDPR_CONSENT_DATE | type was timestamp_ntz |
| `gdpr_consent_version` | varchar(50) | stg_dim_customer.gdpr_consent_version | Passed through from the version's history row. |  | new |
| `first_order_date` | date | stg_dim_customer.first_order_date | Passed through from the version's history row. |  | new |
| `last_order_date` | date | stg_dim_customer.last_order_date | Passed through from the version's history row. | LAST_ORDER_DATE | same |
| `total_order_count` | number(10,0) | stg_dim_customer.total_order_count | Passed through from the version's history row. |  | new |
| `total_lifetime_value` | number(18,2) | stg_dim_customer.total_lifetime_value | Passed through from the version's history row. | TOTAL_LIFETIME_VALUE | same |
| `average_order_value` | number(10,2) | stg_dim_customer.average_order_value | Passed through from the version's history row. | AVERAGE_ORDER_VALUE | same |
| `customer_tier` | varchar(50) | stg_dim_customer.customer_tier | Passed through from the version's history row. | CUSTOMER_TIER | same |
| `customer_segment` | varchar(100) | stg_dim_customer.customer_segment | Passed through from the version's history row. | CUSTOMER_SEGMENT | type was varchar(50) |
| `rfm_recency_score` | number(3,0) | stg_dim_customer.rfm_recency_score | Passed through from the version's history row. |  | new |
| `rfm_frequency_score` | number(3,0) | stg_dim_customer.rfm_frequency_score | Passed through from the version's history row. |  | new |
| `rfm_monetary_score` | number(3,0) | stg_dim_customer.rfm_monetary_score | Passed through from the version's history row. |  | new |
| `acquisition_source` | varchar(100) | stg_dim_customer.acquisition_source | Passed through from the version's history row. |  | new |
| `acquisition_campaign_id` | varchar | stg_dim_customer.acquisition_campaign_id | Passed through from the version's history row. |  | new |
| `acquisition_date` | date | stg_dim_customer.acquisition_date | Passed through from the version's history row. |  | new |
| `is_active` | boolean | stg_dim_customer.is_active | Passed through from the version's history row. |  | new |
| `is_employee` | boolean | stg_dim_customer.is_employee | Passed through from the version's history row. |  | new |
| `is_test_account` | boolean | stg_dim_customer.is_test_account | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_customer.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_customer.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `attributes` | variant | stg_dim_customer.attributes | Passed through from the version's history row. |  | new |
| `source_system` | varchar(100) | stg_dim_customer.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | type was varchar(50) |
| `batch_id` | varchar | stg_dim_customer.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |
| `master_customer_id` | varchar | stg_dim_customer.master_customer_id | Passed through from the version's history row. |  | new |

## dim_unified_customer

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `first_name` |  | model SQL | See the model SQL. |  | new |
| `last_name` |  | model SQL | See the model SQL. |  | new |
| `full_name` |  | model SQL | See the model SQL. |  | new |
| `primary_email` |  | model SQL | See the model SQL. |  | new |
| `primary_phone` |  | model SQL | See the model SQL. |  | new |
| `address_line_1` |  | model SQL | See the model SQL. |  | new |
| `city` |  | model SQL | See the model SQL. |  | new |
| `postal_code` |  | model SQL | See the model SQL. |  | new |
| `country_code` |  | model SQL | See the model SQL. |  | new |
| `customer_type` |  | model SQL | See the model SQL. |  | new |
| `date_of_birth` | date | model SQL | See the model SQL. |  | new |
| `is_email_opted_in` |  | model SQL | See the model SQL. |  | new |
| `is_sms_opted_in` |  | model SQL | See the model SQL. |  | new |
| `is_mail_opted_in` |  | model SQL | See the model SQL. |  | new |
| `source_record_count` |  | model SQL | See the model SQL. |  | new |
| `source_system_count` |  | model SQL | See the model SQL. |  | new |
| `first_seen_timestamp` |  | model SQL | See the model SQL. |  | new |
| `is_deleted` |  | model SQL | See the model SQL. |  | new |
