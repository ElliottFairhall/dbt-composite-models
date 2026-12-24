# Email marketing source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_email_campaign

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `campaign_key` | varchar | derived | md5 of the version's row key and its valid_from. | CAMPAIGN_KEY | was a number; now a text hash |
| `campaign_durable_key` | varchar | derived | md5 of the business key (campaign_id, source_system). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `load_timestamp` | timestamp_ntz | stg_dim_email_campaign.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_email_campaign.is_deleted | Passed through from the version's history row. |  | new |
| `campaign_id` | varchar | stg_dim_email_campaign.campaign_id | Passed through from the version's history row. | CAMPAIGN_ID | type was varchar(100) |
| `campaign_name` | varchar(500) | stg_dim_email_campaign.campaign_name | Passed through from the version's history row. | CAMPAIGN_NAME | same |
| `campaign_type` | varchar(50) | stg_dim_email_campaign.campaign_type | Passed through from the version's history row. | CAMPAIGN_TYPE | same |
| `send_date` | date | stg_dim_email_campaign.send_date | Passed through from the version's history row. | SEND_DATE | same |
| `from_email` | varchar(255) | stg_dim_email_campaign.from_email | Passed through from the version's history row. | FROM_EMAIL | same |
| `from_name` | varchar(255) | stg_dim_email_campaign.from_name | Passed through from the version's history row. | FROM_NAME | same |
| `status` | varchar(50) | stg_dim_email_campaign.status | Passed through from the version's history row. | STATUS | same |
| `template_id` | varchar | stg_dim_email_campaign.template_id | Passed through from the version's history row. | TEMPLATE_ID | type was varchar(100) |
| `template_name` | varchar(500) | stg_dim_email_campaign.template_name | Passed through from the version's history row. | TEMPLATE_NAME | same |
| `list_id` | varchar | stg_dim_email_campaign.list_id | Passed through from the version's history row. | LIST_ID | type was varchar(100) |
| `is_ab_test` | boolean | stg_dim_email_campaign.is_ab_test | Passed through from the version's history row. | IS_AB_TEST | same |
| `total_send_count` | number(18,0) | stg_dim_email_campaign.total_send_count | Passed through from the version's history row. | TOTAL_SEND_COUNT | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_email_campaign.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_email_campaign.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_email_campaign.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_email_flow

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `flow_key` | varchar | derived | md5 of the version's row key and its valid_from. | FLOW_KEY | was a number; now a text hash |
| `flow_durable_key` | varchar | derived | md5 of the business key (flow_id, source_system). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `load_timestamp` | timestamp_ntz | stg_dim_email_flow.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_email_flow.is_deleted | Passed through from the version's history row. |  | new |
| `flow_id` | varchar | stg_dim_email_flow.flow_id | Passed through from the version's history row. | FLOW_ID | type was varchar(100) |
| `flow_name` | varchar(500) | stg_dim_email_flow.flow_name | Passed through from the version's history row. | FLOW_NAME | same |
| `trigger_type` | varchar(100) | stg_dim_email_flow.trigger_type | Passed through from the version's history row. | TRIGGER_TYPE | same |
| `status` | varchar(50) | stg_dim_email_flow.status | Passed through from the version's history row. | STATUS | same |
| `flow_category` | varchar(100) | stg_dim_email_flow.flow_category | Passed through from the version's history row. | FLOW_CATEGORY | same |
| `created_date` | date | stg_dim_email_flow.created_date | Passed through from the version's history row. | CREATED_DATE | same |
| `step_count` | number(5,0) | stg_dim_email_flow.step_count | Passed through from the version's history row. | STEP_COUNT | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_email_flow.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_email_flow.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_email_flow.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_email_list

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `list_key` | varchar | derived | md5 of the business key (list_id, source_system); -1 when any part is null. | LIST_KEY | was a number; now a text hash |
| `is_active` | expression | derived | True | IS_ACTIVE | type was boolean |
| `load_timestamp` | timestamp_ntz | stg_dim_email_list.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_email_list.is_deleted | Passed through from the latest row. |  | new |
| `list_id` | varchar | stg_dim_email_list.list_id | Passed through from the latest row. | LIST_ID | type was varchar(100) |
| `list_name` | varchar(500) | stg_dim_email_list.list_name | Passed through from the latest row. | LIST_NAME | same |
| `list_type` | varchar(50) | stg_dim_email_list.list_type | Passed through from the latest row. | LIST_TYPE | same |
| `subscriber_count` | number(18,0) | stg_dim_email_list.subscriber_count | Passed through from the latest row. | SUBSCRIBER_COUNT | same |
| `created_date` | date | stg_dim_email_list.created_date | Passed through from the latest row. | CREATED_DATE | same |
| `is_double_opt_in` | boolean | stg_dim_email_list.is_double_opt_in | Passed through from the latest row. | IS_DOUBLE_OPT_IN | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_email_list.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_email_list.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_email_list.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_email_campaign_daily

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `email_campaign_daily_key` | number(38,0) | model SQL | See the model SQL. | EMAIL_CAMPAIGN_DAILY_KEY | same |
| `campaign_key` | number(38,0) | model SQL | See the model SQL. | CAMPAIGN_KEY | same |
| `date_key` | number(38,0) | model SQL | See the model SQL. | DATE_KEY | same |
| `open_rate` | number(8,4) | model SQL | See the model SQL. | OPEN_RATE | same |
| `click_rate` | number(8,4) | model SQL | See the model SQL. | CLICK_RATE | same |
| `click_to_open_rate` | number(8,4) | model SQL | See the model SQL. | CLICK_TO_OPEN_RATE | same |
| `unsubscribe_rate` | number(8,4) | model SQL | See the model SQL. | UNSUBSCRIBE_RATE | same |
| `bounce_rate` | number(8,4) | model SQL | See the model SQL. | BOUNCE_RATE | same |
| `spam_rate` | number(8,4) | model SQL | See the model SQL. | SPAM_RATE | same |
| `revenue_per_email` | number(12,4) | model SQL | See the model SQL. | REVENUE_PER_EMAIL | same |

## fact_list_snapshot_daily

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `list_snapshot_key` | varchar | derived | md5 of the grain (list_id, snapshot_date, source_system); empty parts allowed. | LIST_SNAPSHOT_KEY | was a number; now a text hash |
| `list_key` | varchar | derived | Hash of feed list_id, source_system matches `dim_email_list.list_key`; -1 when it has not arrived. | LIST_KEY | was a number; now a text hash |
| `date_key` | integer | derived | YYYYMMDD of feed snapshot_date. | DATE_KEY | type was number(38,0) |
| `net_subscriber_change` | expression | derived | f.new_subscribers - f.unsubscribes - f.bounces - f.cleaned_count | NET_SUBSCRIBER_CHANGE | type was number(18,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_list_snapshot.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_list_snapshot.is_deleted | Passed through from the latest row. |  | new |
| `snapshot_date` | date | stg_fact_list_snapshot.snapshot_date | Passed through from the latest row. | SNAPSHOT_DATE | same |
| `list_id` | varchar(100) | stg_fact_list_snapshot.list_id | Passed through from the latest row. | LIST_ID | same |
| `total_subscribers` | number(18,0) | stg_fact_list_snapshot.total_subscribers | Passed through from the latest row. | TOTAL_SUBSCRIBERS | same |
| `new_subscribers` | number(18,0) | stg_fact_list_snapshot.new_subscribers | Passed through from the latest row. | NEW_SUBSCRIBERS | same |
| `unsubscribes` | number(18,0) | stg_fact_list_snapshot.unsubscribes | Passed through from the latest row. | UNSUBSCRIBES | same |
| `bounces` | number(18,0) | stg_fact_list_snapshot.bounces | Passed through from the latest row. | BOUNCES | same |
| `spam_complaints` | number(18,0) | stg_fact_list_snapshot.spam_complaints | Passed through from the latest row. | SPAM_COMPLAINTS | same |
| `cleaned_count` | number(18,0) | stg_fact_list_snapshot.cleaned_count | Passed through from the latest row. | CLEANED_COUNT | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_list_snapshot.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_fact_list_snapshot.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | number(38,0) | stg_fact_list_snapshot.batch_id | Passed through from the latest row. | BATCH_ID | same |
