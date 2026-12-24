# Email marketing data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_email_campaign

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `campaign_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `campaign_durable_key` | varchar | durable key | The same for every version of one campaign. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True for the active version |  |
| `effective_from_date` | date | version | Date this version became active |  |
| `effective_to_date` | date | version | Date this version was superseded (NULL = current) |  |
| `md5_hash` | varchar | version | MD5 of tracked attributes: CAMPAIGN_NAME, CAMPAIGN_TYPE, STATUS, FROM_EMAIL |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `campaign_id` | varchar | business key | Natural key from source platform | must be filled |
| `campaign_name` | varchar(500) | attribute | Campaign display name |  |
| `campaign_type` | varchar(50) | attribute | regular \| automated \| ab_test \| rss \| plaintext |  |
| `send_date` | date | attribute | Scheduled or actual send date (NULL for automations) |  |
| `from_email` | varchar(255) | attribute | Sender email address |  |
| `from_name` | varchar(255) | attribute | Sender display name |  |
| `status` | varchar(50) | attribute | draft \| scheduled \| sending \| sent \| paused \| cancelled \| archived |  |
| `template_id` | varchar | attribute | Email template identifier |  |
| `template_name` | varchar(500) | attribute | Email template name |  |
| `list_id` | varchar | attribute | Primary list or audience ID |  |
| `is_ab_test` | boolean | attribute | True if A/B or multivariate test |  |
| `total_send_count` | number(18,0) | attribute | Total recipients targeted |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | ETL load timestamp |  |
| `source_system` | varchar(100) | business key | Origin platform (the email service provider) | must be filled |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_email_flow

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `flow_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `flow_durable_key` | varchar | durable key | The same for every version of one flow. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True for the active version |  |
| `effective_from_date` | date | version | Date this version became active |  |
| `effective_to_date` | date | version | Date this version was superseded (NULL = current) |  |
| `md5_hash` | varchar | version | MD5 of tracked attributes: FLOW_NAME, STATUS, TRIGGER_TYPE |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `flow_id` | varchar | business key | Natural key from source platform | must be filled |
| `flow_name` | varchar(500) | attribute | Automation flow or sequence name |  |
| `trigger_type` | varchar(100) | attribute | Trigger: signup \| purchase \| abandoned_cart \| date \| segment \| custom |  |
| `status` | varchar(50) | attribute | active \| draft \| paused \| archived |  |
| `flow_category` | varchar(100) | attribute | welcome \| nurture \| re-engagement \| transactional \| winback |  |
| `created_date` | date | attribute | Flow creation date |  |
| `step_count` | number(5,0) | attribute | Number of steps/messages in the flow |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | ETL load timestamp |  |
| `source_system` | varchar(100) | business key | Origin platform (the email service provider) | must be filled |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_email_list

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `list_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `is_active` | expression | calculated | True if list is currently active |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `list_id` | varchar | business key | Natural key from source platform | must be filled |
| `list_name` | varchar(500) | attribute | Mailing list or audience name |  |
| `list_type` | varchar(50) | attribute | list \| segment \| tag \| audience \| contact_group |  |
| `subscriber_count` | number(18,0) | attribute | Current total subscriber count (updated at each load) | zero or more |
| `created_date` | date | attribute | List creation date |  |
| `is_double_opt_in` | boolean | attribute | True if double opt-in is required |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | ETL load timestamp |  |
| `source_system` | varchar(100) | business key | Origin platform (the email service provider) | must be filled |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_email_campaign_daily

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `email_campaign_daily_key` | number(38,0) | derived | Surrogate primary key | must be filled |
| `campaign_key` | number(38,0) | derived | FK to EMAIL_MARKETING.DIM_EMAIL_CAMPAIGN |  |
| `date_key` | number(38,0) | derived | FK to REFERENCE_DATA.DIM_DATE |  |
| `open_rate` | number(8,4) | derived | Unique opens / Deliveries |  |
| `click_rate` | number(8,4) | derived | Unique clicks / Deliveries |  |
| `click_to_open_rate` | number(8,4) | derived | Unique clicks / Unique opens |  |
| `unsubscribe_rate` | number(8,4) | derived | Unsubscribes / Deliveries |  |
| `bounce_rate` | number(8,4) | derived | Bounces / Sends |  |
| `spam_rate` | number(8,4) | derived | Spam complaints / Deliveries |  |
| `revenue_per_email` | number(12,4) | derived | Revenue attributed / Deliveries |  |

## fact_list_snapshot_daily

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `list_snapshot_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `list_key` | varchar | link | FK to EMAIL_MARKETING.DIM_EMAIL_LIST Text hash in the composite models; -1 when unknown. |  |
| `date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `net_subscriber_change` | expression | calculated | NEW_SUBSCRIBERS - UNSUBSCRIBES - BOUNCES - CLEANED_COUNT |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `snapshot_date` | date | business key | Snapshot date (natural key component) | must be filled |
| `list_id` | varchar(100) | business key | Natural key (retained for deduplication) | must be filled |
| `total_subscribers` | number(18,0) | attribute | Total subscriber count at end of day | zero or more |
| `new_subscribers` | number(18,0) | attribute | New subscribers gained since previous snapshot | zero or more |
| `unsubscribes` | number(18,0) | attribute | Unsubscribes since previous snapshot | zero or more |
| `bounces` | number(18,0) | attribute | Hard bounces removed since previous snapshot | zero or more |
| `spam_complaints` | number(18,0) | attribute | Spam complaints since previous snapshot | zero or more |
| `cleaned_count` | number(18,0) | attribute | Cleaned/suppressed addresses since previous snapshot | zero or more |
| `record_updated_timestamp` | timestamp_ntz | load metadata | ETL load timestamp |  |
| `source_system` | varchar(100) | business key | Origin platform | must be filled |
| `batch_id` | number(38,0) | load metadata | ETL batch identifier |  |
