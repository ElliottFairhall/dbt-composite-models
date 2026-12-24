# Shared data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## bridge_customer_identity

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `previous_unified_customer_id` |  | derived | The shared ID this record had before two groups joined. |  |
| `previous_unified_customer_id` | varchar | derived | The shared ID this record had before two groups joined. |  |

## bridge_customer_match

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `customer_match_key` |  | derived | Key of the pair. | must be filled |
| `left_record_key` |  | derived | One record of the pair. | must be filled |
| `right_record_key` |  | derived | The other record of the pair. | must be filled |
| `match_rule` |  | derived | The first rule that applied, strongest first; manual_link or manual_split for a person's decision. | must be filled |
| `match_action` |  | derived | auto, review or split. |  |
| `o` |  | derived | TODO: describe |  |

## dim_customer

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `customer_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_durable_key` | varchar | durable key | The same for every version of one customer. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True if the current version of the record |  |
| `effective_from_date` | date | version | SCD2 start date (row validity from) |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff (hex) of Type-2 tracked attributes to detect changes |  |
| `master_customer_key` | varchar | link | FK to master customer record if this is a duplicate Text hash in the composite models; -1 when unknown. |  |
| `push_notification_opt_in` | boolean | attribute | Consent flag for push notifications (Type 1) |  |
| `phone_opt_in` | boolean | attribute | Consent flag for phone marketing (Type 1) |  |
| `sms_opt_in` | boolean | attribute | Consent flag for SMS marketing (Type 1) |  |
| `email_opt_in` | boolean | attribute | Consent flag for email marketing (Type 1) |  |
| `time_zone` | varchar(50) | attribute | IANA time zone |  |
| `preferred_contact_method` | varchar(20) | attribute | Preferred communication channel |  |
| `customer_since_date` | date | attribute | First engagement date (Type 0) |  |
| `monetary_score` | number(3, 0) | attribute | RFM monetary score (1-10) |  |
| `frequency_score` | number(3, 0) | attribute | RFM frequency score (1-10) |  |
| `recency_days` | number(10, 0) | attribute | Days since last purchase |  |
| `total_orders` | number(10, 0) | attribute | Total orders placed historically |  |
| `rfm_segment` | varchar(20) | attribute | RFM segment label |  |
| `lifecycle_stage` | varchar(50) | attribute | Journey stage (Prospect, New, Active, At-Risk, Churned) - Type 2 |  |
| `customer_status` | varchar(20) | attribute | Customer status (Active, Inactive, Suspended, Closed) - Type 2 |  |
| `load_timestamp` | timestamp_ntz | load metadata | Source load timestamp of this version (set by dbt) |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `customer_id` | varchar | business key | Stable business customer identifier | must be filled |
| `first_name` | varchar(100) | attribute | Customer first name |  |
| `last_name` | varchar(100) | attribute | Customer last name |  |
| `middle_name` | varchar(100) | attribute | Customer middle name/initial |  |
| `full_name` | varchar(300) | attribute | Computed full name |  |
| `date_of_birth` | date | attribute | Birth date (Type 0 - never changes) |  |
| `primary_email` | varchar(255) | attribute | Primary email address (Type 2) |  |
| `secondary_email` | varchar(255) | attribute | Secondary email address (Type 2) |  |
| `primary_phone` | varchar(30) | attribute | Primary phone number (Type 2) |  |
| `secondary_phone` | varchar(30) | attribute | Secondary phone number (Type 2) |  |
| `address_line_1` | varchar(255) | attribute | Street address line 1 (Type 2) |  |
| `address_line_2` | varchar(255) | attribute | Street address line 2 (Type 2) |  |
| `city` | varchar(100) | attribute | City (Type 2) |  |
| `state_province` | varchar(100) | attribute | State or province (Type 2) |  |
| `postal_code` | varchar(20) | attribute | Postal/ZIP code (Type 2) |  |
| `country_code` | varchar(3) | attribute | ISO 3166-1 alpha-3 country code (Type 2) |  |
| `customer_type` | varchar(50) | attribute | Customer type (B2C, B2B, B2B2C) |  |
| `gender` | varchar(20) | attribute | Gender identity |  |
| `preferred_language` | varchar(10) | attribute | Preferred language (ISO 639-1) |  |
| `nationality` | varchar(100) | attribute | Nationality of the customer, where given. |  |
| `communication_preference` | varchar(50) | attribute | Channel the customer prefers to be contacted on. |  |
| `is_email_opted_in` | boolean | attribute | True when the customer has agreed to receive email marketing. |  |
| `is_sms_opted_in` | boolean | attribute | True when the customer has agreed to receive text message marketing. |  |
| `is_push_opted_in` | boolean | attribute | True when the customer has agreed to receive push notifications. |  |
| `is_mail_opted_in` | boolean | attribute | True when the customer has agreed to receive postal marketing. |  |
| `gdpr_consent_date` | date | attribute | Timestamp of GDPR consent |  |
| `gdpr_consent_version` | varchar(50) | attribute | Version of the consent wording the customer agreed to. |  |
| `first_order_date` | date | attribute | Date of the customer's first order. |  |
| `last_order_date` | date | attribute | Most recent order date |  |
| `total_order_count` | number(10,0) | attribute | Number of orders the customer has placed. |  |
| `total_lifetime_value` | number(18,2) | attribute | Total revenue across all time for customer |  |
| `average_order_value` | number(10,2) | attribute | Mean order value (LTV/orders) |  |
| `customer_tier` | varchar(50) | attribute | Loyalty tier (Bronze, Silver, Gold, Platinum) - Type 2 |  |
| `customer_segment` | varchar(100) | attribute | Marketing segment (Type 2) |  |
| `rfm_recency_score` | number(3,0) | attribute | Recency score from the RFM segmentation: higher means a more recent order. |  |
| `rfm_frequency_score` | number(3,0) | attribute | Frequency score from the RFM segmentation: higher means more frequent orders. |  |
| `rfm_monetary_score` | number(3,0) | attribute | Monetary score from the RFM segmentation: higher means more spend. |  |
| `acquisition_source` | varchar(100) | attribute | Where the customer first came from, for example a channel or referral. |  |
| `acquisition_campaign_id` | varchar | attribute | Business identifier of the campaign that acquired the customer. |  |
| `acquisition_date` | date | attribute | Date the customer was acquired. |  |
| `is_active` | boolean | attribute | True while the customer is treated as active. |  |
| `is_employee` | boolean | attribute | True when the customer is also an employee. |  |
| `is_test_account` | boolean | attribute | True for test accounts, which reports normally leave out. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `attributes` | variant | attribute | Client-specific fields with no standard column, as a JSON object of name and value pairs. Read them with attributes:field_name; promote a field to its own column once reports use it. |  |
| `source_system` | varchar(100) | load metadata | Originating source system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
| `master_customer_id` | varchar | attribute | Business identifier of the customer this record was merged into; empty when it is not a duplicate. |  |

## dim_unified_customer

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `first_name` |  | derived | First name from the most preferred record that has one. |  |
| `last_name` |  | derived | Last name from the most preferred record that has one. |  |
| `full_name` |  | derived | Full name from the most preferred record that has one. |  |
| `primary_email` |  | derived | Email address, cleaned. |  |
| `primary_phone` |  | derived | Phone number as the source wrote it. |  |
| `address_line_1` |  | derived | First line of the address. |  |
| `city` |  | derived | Town or city. |  |
| `postal_code` |  | derived | Postcode. |  |
| `country_code` |  | derived | Country code. |  |
| `customer_type` |  | derived | Individual or business, as the source says. |  |
| `date_of_birth` | date | derived | Date of birth. |  |
| `is_email_opted_in` |  | derived | False if any record has opted out of email. |  |
| `is_sms_opted_in` |  | derived | False if any record has opted out of text messages. |  |
| `is_mail_opted_in` |  | derived | False if any record has opted out of post. |  |
| `source_record_count` |  | derived | Source records behind the ID. |  |
| `source_system_count` |  | derived | Systems that hold the person or business. |  |
| `first_seen_timestamp` |  | derived | When the earliest record was created. |  |
| `is_deleted` |  | derived | True when every source record has been deleted. |  |
