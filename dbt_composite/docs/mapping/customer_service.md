# Customer service source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_agent

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `agent_key` | varchar | derived | md5 of the version's row key and its valid_from. | AGENT_KEY | was a number; now a text hash |
| `agent_durable_key` | varchar | derived | md5 of the business key (agent_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` current version; -1 when it has not arrived. | EMPLOYEE_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_agent.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_agent.is_deleted | Passed through from the version's history row. |  | new |
| `agent_id` | varchar | stg_dim_agent.agent_id | Passed through from the version's history row. | AGENT_ID | type was varchar(255) |
| `employee_id` | varchar | stg_dim_agent.employee_id | Passed through from the version's history row. |  | new |
| `agent_name` | varchar(500) | stg_dim_agent.agent_name | Passed through from the version's history row. | AGENT_NAME | same |
| `agent_email` | varchar(255) | stg_dim_agent.agent_email | Passed through from the version's history row. | AGENT_EMAIL | same |
| `agent_role` | varchar(100) | stg_dim_agent.agent_role | Passed through from the version's history row. | AGENT_ROLE | same |
| `agent_tier` | varchar(20) | stg_dim_agent.agent_tier | Passed through from the version's history row. | AGENT_TIER | same |
| `specialties` | variant | stg_dim_agent.specialties | Passed through from the version's history row. | SPECIALTIES | same |
| `languages_supported` | variant | stg_dim_agent.languages_supported | Passed through from the version's history row. | LANGUAGES_SUPPORTED | same |
| `certifications` | variant | stg_dim_agent.certifications | Passed through from the version's history row. | CERTIFICATIONS | same |
| `team_name` | varchar(255) | stg_dim_agent.team_name | Passed through from the version's history row. | TEAM_NAME | same |
| `team_id` | varchar | stg_dim_agent.team_id | Passed through from the version's history row. | TEAM_ID | type was varchar(100) |
| `territory` | varchar(255) | stg_dim_agent.territory | Passed through from the version's history row. | TERRITORY | same |
| `shift` | varchar(50) | stg_dim_agent.shift | Passed through from the version's history row. | SHIFT | same |
| `is_active` | boolean | stg_dim_agent.is_active | Passed through from the version's history row. | IS_ACTIVE | same |
| `status` | varchar(50) | stg_dim_agent.status | Passed through from the version's history row. | STATUS | same |
| `max_concurrent_tickets` | number(5,0) | stg_dim_agent.max_concurrent_tickets | Passed through from the version's history row. | MAX_CONCURRENT_TICKETS | same |
| `average_resolution_time_hours` | number(10,2) | stg_dim_agent.average_resolution_time_hours | Passed through from the version's history row. | AVERAGE_RESOLUTION_TIME_HOURS | same |
| `average_csat_score` | number(5,2) | stg_dim_agent.average_csat_score | Passed through from the version's history row. | AVERAGE_CSAT_SCORE | same |
| `total_tickets_resolved` | number(18,0) | stg_dim_agent.total_tickets_resolved | Passed through from the version's history row. | TOTAL_TICKETS_RESOLVED | same |
| `first_response_time_minutes` | number(10,2) | stg_dim_agent.first_response_time_minutes | Passed through from the version's history row. | FIRST_RESPONSE_TIME_MINUTES | same |
| `hire_date` | date | stg_dim_agent.hire_date | Passed through from the version's history row. | HIRE_DATE | same |
| `training_completion_date` | date | stg_dim_agent.training_completion_date | Passed through from the version's history row. | TRAINING_COMPLETION_DATE | same |
| `last_active_date` | date | stg_dim_agent.last_active_date | Passed through from the version's history row. | LAST_ACTIVE_DATE | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_agent.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_agent.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_dim_agent.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_agent.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_ticket_category

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `ticket_category_key` | varchar | derived | md5 of the business key (category_id); -1 when any part is null. | TICKET_CATEGORY_KEY | was a number; now a text hash |
| `parent_category_key` | varchar | derived | Hash of feed parent_category_id gives the parent's durable key. | PARENT_CATEGORY_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_ticket_category.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_ticket_category.is_deleted | Passed through from the latest row. |  | new |
| `category_id` | varchar | stg_dim_ticket_category.category_id | Passed through from the latest row. | CATEGORY_ID | type was varchar(100) |
| `category_name` | varchar(255) | stg_dim_ticket_category.category_name | Passed through from the latest row. | CATEGORY_NAME | same |
| `parent_category_id` | varchar | stg_dim_ticket_category.parent_category_id | Passed through from the latest row. |  | new |
| `category_level` | number(2,0) | stg_dim_ticket_category.category_level | Passed through from the latest row. | CATEGORY_LEVEL | same |
| `category_path` | varchar(1000) | stg_dim_ticket_category.category_path | Passed through from the latest row. | CATEGORY_PATH | same |
| `category_type` | varchar(50) | stg_dim_ticket_category.category_type | Passed through from the latest row. | CATEGORY_TYPE | same |
| `priority_default` | varchar(20) | stg_dim_ticket_category.priority_default | Passed through from the latest row. | PRIORITY_DEFAULT | same |
| `department` | varchar(100) | stg_dim_ticket_category.department | Passed through from the latest row. | DEPARTMENT | same |
| `sla_first_response_minutes` | number(10,0) | stg_dim_ticket_category.sla_first_response_minutes | Passed through from the latest row. | SLA_FIRST_RESPONSE_MINUTES | same |
| `sla_resolution_hours` | number(10,2) | stg_dim_ticket_category.sla_resolution_hours | Passed through from the latest row. | SLA_RESOLUTION_HOURS | same |
| `is_active` | boolean | stg_dim_ticket_category.is_active | Passed through from the latest row. | IS_ACTIVE | same |
| `description` | varchar | stg_dim_ticket_category.description | Passed through from the latest row. | DESCRIPTION | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_ticket_category.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_ticket_category.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_dim_ticket_category.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |

## fact_customer_interaction

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `interaction_key` | varchar | derived | md5 of the grain (source_system, interaction_id); empty parts allowed. | INTERACTION_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `channel_key` | varchar | derived | Hash of feed channel_id matches `dim_channel.channel_key`; -1 when it has not arrived. | CHANNEL_KEY | was a number; now a text hash |
| `device_key` | varchar | derived | Hash of feed device_id matches `dim_device.device_key`; -1 when it has not arrived. | DEVICE_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `promotion_key` | varchar | derived | Hash of feed promotion_id finds the `dim_promotion` version in force at the event time; -1 when it has not arrived. | PROMOTION_KEY | was a number; now a text hash |
| `date_key` | integer | derived | YYYYMMDD of feed interaction_timestamp. | DATE_KEY | type was number(8,0) |
| `time_key` | integer | derived | HHMMSS of feed interaction_timestamp. | TIME_KEY | type was number(6,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_customer_interaction.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_customer_interaction.is_deleted | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_customer_interaction.customer_id | Passed through from the latest row. |  | new |
| `channel_id` | varchar | stg_fact_customer_interaction.channel_id | Passed through from the latest row. |  | new |
| `device_id` | varchar | stg_fact_customer_interaction.device_id | Passed through from the latest row. |  | new |
| `interaction_type` | varchar(50) | stg_fact_customer_interaction.interaction_type | Passed through from the latest row. | INTERACTION_TYPE | same |
| `interaction_subtype` | varchar(50) | stg_fact_customer_interaction.interaction_subtype | Passed through from the latest row. | INTERACTION_SUBTYPE | same |
| `session_id` | varchar | stg_fact_customer_interaction.session_id | Passed through from the latest row. | SESSION_ID | type was varchar(100) |
| `campaign_id` | varchar | stg_fact_customer_interaction.campaign_id | Passed through from the latest row. |  | new |
| `promotion_id` | varchar | stg_fact_customer_interaction.promotion_id | Passed through from the latest row. |  | new |
| `order_id` | varchar | stg_fact_customer_interaction.order_id | Passed through from the latest row. | ORDER_ID | type was varchar(50) |
| `event_count` | number(6,0) | stg_fact_customer_interaction.event_count | Passed through from the latest row. | EVENT_COUNT | same |
| `duration_seconds` | number(10,0) | stg_fact_customer_interaction.duration_seconds | Passed through from the latest row. | DURATION_SECONDS | same |
| `outcome_code` | varchar(50) | stg_fact_customer_interaction.outcome_code | Passed through from the latest row. | OUTCOME_CODE | same |
| `satisfaction_score` | number(3,0) | stg_fact_customer_interaction.satisfaction_score | Passed through from the latest row. | SATISFACTION_SCORE | same |
| `notes` | string | stg_fact_customer_interaction.notes | Passed through from the latest row. | NOTES | same |
| `source_system` | varchar(50) | stg_fact_customer_interaction.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_customer_interaction.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
| `record_created_timestamp` | timestamp_ntz | stg_fact_customer_interaction.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_customer_interaction.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `interaction_id` | varchar | stg_fact_customer_interaction.interaction_id | Passed through from the latest row. |  | new |
| `interaction_timestamp` | timestamp_ntz | stg_fact_customer_interaction.interaction_timestamp | Passed through from the latest row. |  | new |

## fact_support_ticket

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `support_ticket_key` | varchar | derived | md5 of the grain (source_system, ticket_id); empty parts allowed. | SUPPORT_TICKET_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `assigned_agent_key` | varchar | derived | Hash of feed assigned_agent_id finds the `dim_agent` version in force at the event time; -1 when it has not arrived. | ASSIGNED_AGENT_KEY | was a number; now a text hash |
| `created_by_agent_key` | varchar | derived | Hash of feed created_by_agent_id finds the `dim_agent` version in force at the event time; -1 when it has not arrived. | CREATED_BY_AGENT_KEY | was a number; now a text hash |
| `category_key` | varchar | derived | Hash of feed category_id matches `dim_ticket_category.ticket_category_key`; -1 when it has not arrived. | CATEGORY_KEY | was a number; now a text hash |
| `escalated_to_agent_key` | varchar | derived | Hash of feed escalated_to_agent_id finds the `dim_agent` version in force at the event time; -1 when it has not arrived. | ESCALATED_TO_AGENT_KEY | was a number; now a text hash |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. | PRODUCT_KEY | was a number; now a text hash |
| `created_date_key` | integer | derived | YYYYMMDD of feed created_timestamp. | CREATED_DATE_KEY | type was number(8,0) |
| `first_response_date_key` | integer | derived | YYYYMMDD of feed first_response_timestamp. | FIRST_RESPONSE_DATE_KEY | type was number(8,0) |
| `solved_date_key` | integer | derived | YYYYMMDD of feed solved_timestamp. | SOLVED_DATE_KEY | type was number(8,0) |
| `closed_date_key` | integer | derived | YYYYMMDD of feed closed_timestamp. | CLOSED_DATE_KEY | type was number(8,0) |
| `created_time_key` | integer | derived | HHMMSS of feed created_timestamp. | CREATED_TIME_KEY | type was number(6,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_support_ticket.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_support_ticket.is_deleted | Passed through from the latest row. |  | new |
| `ticket_id` | varchar | stg_fact_support_ticket.ticket_id | Passed through from the latest row. | TICKET_ID | type was varchar(255) |
| `ticket_number` | varchar(100) | stg_fact_support_ticket.ticket_number | Passed through from the latest row. | TICKET_NUMBER | same |
| `customer_id` | varchar | stg_fact_support_ticket.customer_id | Passed through from the latest row. |  | new |
| `assigned_agent_id` | varchar | stg_fact_support_ticket.assigned_agent_id | Passed through from the latest row. |  | new |
| `created_by_agent_id` | varchar | stg_fact_support_ticket.created_by_agent_id | Passed through from the latest row. |  | new |
| `category_id` | varchar | stg_fact_support_ticket.category_id | Passed through from the latest row. |  | new |
| `ticket_type` | varchar(100) | stg_fact_support_ticket.ticket_type | Passed through from the latest row. | TICKET_TYPE | same |
| `priority` | varchar(20) | stg_fact_support_ticket.priority | Passed through from the latest row. | PRIORITY | same |
| `severity` | varchar(20) | stg_fact_support_ticket.severity | Passed through from the latest row. | SEVERITY | same |
| `status` | varchar(50) | stg_fact_support_ticket.status | Passed through from the latest row. | STATUS | same |
| `channel` | varchar(100) | stg_fact_support_ticket.channel | Passed through from the latest row. | CHANNEL | same |
| `sub_channel` | varchar(100) | stg_fact_support_ticket.sub_channel | Passed through from the latest row. | SUB_CHANNEL | same |
| `created_timestamp` | timestamp_ntz | stg_fact_support_ticket.created_timestamp | Passed through from the latest row. | CREATED_TIMESTAMP | same |
| `first_response_timestamp` | timestamp_ntz | stg_fact_support_ticket.first_response_timestamp | Passed through from the latest row. | FIRST_RESPONSE_TIMESTAMP | same |
| `solved_timestamp` | timestamp_ntz | stg_fact_support_ticket.solved_timestamp | Passed through from the latest row. | SOLVED_TIMESTAMP | same |
| `closed_timestamp` | timestamp_ntz | stg_fact_support_ticket.closed_timestamp | Passed through from the latest row. | CLOSED_TIMESTAMP | same |
| `last_update_timestamp` | timestamp_ntz | stg_fact_support_ticket.last_update_timestamp | Passed through from the latest row. | LAST_UPDATE_TIMESTAMP | same |
| `time_to_first_response_minutes` | number(18,2) | stg_fact_support_ticket.time_to_first_response_minutes | Passed through from the latest row. | TIME_TO_FIRST_RESPONSE_MINUTES | same |
| `time_to_resolution_hours` | number(18,2) | stg_fact_support_ticket.time_to_resolution_hours | Passed through from the latest row. | TIME_TO_RESOLUTION_HOURS | same |
| `time_to_closed_hours` | number(18,2) | stg_fact_support_ticket.time_to_closed_hours | Passed through from the latest row. | TIME_TO_CLOSED_HOURS | same |
| `total_handle_time_minutes` | number(18,2) | stg_fact_support_ticket.total_handle_time_minutes | Passed through from the latest row. | TOTAL_HANDLE_TIME_MINUTES | same |
| `first_response_sla_breached` | boolean | stg_fact_support_ticket.first_response_sla_breached | Passed through from the latest row. | FIRST_RESPONSE_SLA_BREACHED | same |
| `resolution_sla_breached` | boolean | stg_fact_support_ticket.resolution_sla_breached | Passed through from the latest row. | RESOLUTION_SLA_BREACHED | same |
| `sla_breach_count` | number(5,0) | stg_fact_support_ticket.sla_breach_count | Passed through from the latest row. | SLA_BREACH_COUNT | same |
| `agent_touch_count` | number(10,0) | stg_fact_support_ticket.agent_touch_count | Passed through from the latest row. | AGENT_TOUCH_COUNT | same |
| `customer_reply_count` | number(10,0) | stg_fact_support_ticket.customer_reply_count | Passed through from the latest row. | CUSTOMER_REPLY_COUNT | same |
| `total_message_count` | number(10,0) | stg_fact_support_ticket.total_message_count | Passed through from the latest row. | TOTAL_MESSAGE_COUNT | same |
| `internal_note_count` | number(10,0) | stg_fact_support_ticket.internal_note_count | Passed through from the latest row. | INTERNAL_NOTE_COUNT | same |
| `reopen_count` | number(5,0) | stg_fact_support_ticket.reopen_count | Passed through from the latest row. | REOPEN_COUNT | same |
| `is_reopened` | boolean | stg_fact_support_ticket.is_reopened | Passed through from the latest row. | IS_REOPENED | same |
| `first_solve_date` | date | stg_fact_support_ticket.first_solve_date | Passed through from the latest row. | FIRST_SOLVE_DATE | same |
| `csat_score` | number(5,2) | stg_fact_support_ticket.csat_score | Passed through from the latest row. | CSAT_SCORE | same |
| `csat_comment` | varchar | stg_fact_support_ticket.csat_comment | Passed through from the latest row. | CSAT_COMMENT | same |
| `csat_submitted_date` | date | stg_fact_support_ticket.csat_submitted_date | Passed through from the latest row. | CSAT_SUBMITTED_DATE | same |
| `assigned_team` | varchar(255) | stg_fact_support_ticket.assigned_team | Passed through from the latest row. | ASSIGNED_TEAM | same |
| `escalation_level` | number(2,0) | stg_fact_support_ticket.escalation_level | Passed through from the latest row. | ESCALATION_LEVEL | same |
| `is_escalated` | boolean | stg_fact_support_ticket.is_escalated | Passed through from the latest row. | IS_ESCALATED | same |
| `escalated_to_agent_id` | varchar | stg_fact_support_ticket.escalated_to_agent_id | Passed through from the latest row. |  | new |
| `parent_ticket_id` | varchar | stg_fact_support_ticket.parent_ticket_id | Passed through from the latest row. | PARENT_TICKET_ID | type was varchar(255) |
| `merged_into_ticket_id` | varchar | stg_fact_support_ticket.merged_into_ticket_id | Passed through from the latest row. | MERGED_INTO_TICKET_ID | type was varchar(255) |
| `is_merged` | boolean | stg_fact_support_ticket.is_merged | Passed through from the latest row. | IS_MERGED | same |
| `is_first_ticket` | boolean | stg_fact_support_ticket.is_first_ticket | Passed through from the latest row. | IS_FIRST_TICKET | same |
| `customer_total_tickets` | number(10,0) | stg_fact_support_ticket.customer_total_tickets | Passed through from the latest row. | CUSTOMER_TOTAL_TICKETS | same |
| `account_value` | number(18,2) | stg_fact_support_ticket.account_value | Passed through from the latest row. | ACCOUNT_VALUE | same |
| `product_id` | varchar | stg_fact_support_ticket.product_id | Passed through from the latest row. |  | new |
| `order_id` | varchar | stg_fact_support_ticket.order_id | Passed through from the latest row. | ORDER_ID | type was varchar(255) |
| `is_open` | boolean | stg_fact_support_ticket.is_open | Passed through from the latest row. | IS_OPEN | same |
| `is_solved` | boolean | stg_fact_support_ticket.is_solved | Passed through from the latest row. | IS_SOLVED | same |
| `is_closed` | boolean | stg_fact_support_ticket.is_closed | Passed through from the latest row. | IS_CLOSED | same |
| `is_pending` | boolean | stg_fact_support_ticket.is_pending | Passed through from the latest row. | IS_PENDING | same |
| `tags` | variant | stg_fact_support_ticket.tags | Passed through from the latest row. | TAGS | same |
| `keywords` | varchar | stg_fact_support_ticket.keywords | Passed through from the latest row. | KEYWORDS | same |
| `subject` | varchar(1000) | stg_fact_support_ticket.subject | Passed through from the latest row. | SUBJECT | same |
| `description` | varchar | stg_fact_support_ticket.description | Passed through from the latest row. | DESCRIPTION | same |
| `description_length` | number(10,0) | stg_fact_support_ticket.description_length | Passed through from the latest row. | DESCRIPTION_LENGTH | same |
| `sentiment_score` | number(5,2) | stg_fact_support_ticket.sentiment_score | Passed through from the latest row. | SENTIMENT_SCORE | same |
| `sentiment_category` | varchar(20) | stg_fact_support_ticket.sentiment_category | Passed through from the latest row. | SENTIMENT_CATEGORY | same |
| `loaded_timestamp` | timestamp_ntz | stg_fact_support_ticket.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_support_ticket.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_support_ticket.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_ticket_message

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `ticket_message_key` | varchar | derived | md5 of the grain (source_system, message_id); empty parts allowed. | TICKET_MESSAGE_KEY | was a number; now a text hash |
| `support_ticket_key` | varchar | derived | Hash of feed source_system, ticket_id matches `fact_support_ticket.support_ticket_key`; -1 when it has not arrived. | SUPPORT_TICKET_KEY | was a number; now a text hash |
| `author_agent_key` | varchar | derived | Hash of feed author_agent_id finds the `dim_agent` version in force at the event time; -1 when it has not arrived. | AUTHOR_AGENT_KEY | was a number; now a text hash |
| `author_customer_key` | varchar | derived | Hash of feed author_customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | AUTHOR_CUSTOMER_KEY | was a number; now a text hash |
| `message_date_key` | integer | derived | YYYYMMDD of feed message_timestamp. | MESSAGE_DATE_KEY | type was number(8,0) |
| `message_time_key` | integer | derived | HHMMSS of feed message_timestamp. | MESSAGE_TIME_KEY | type was number(6,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_ticket_message.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_ticket_message.is_deleted | Passed through from the latest row. |  | new |
| `message_id` | varchar | stg_fact_ticket_message.message_id | Passed through from the latest row. | MESSAGE_ID | type was varchar(255) |
| `ticket_id` | varchar | stg_fact_ticket_message.ticket_id | Passed through from the latest row. | TICKET_ID | type was varchar(255) |
| `message_sequence` | number(10,0) | stg_fact_ticket_message.message_sequence | Passed through from the latest row. | MESSAGE_SEQUENCE | same |
| `message_timestamp` | timestamp_ntz | stg_fact_ticket_message.message_timestamp | Passed through from the latest row. | MESSAGE_TIMESTAMP | same |
| `author_type` | varchar(50) | stg_fact_ticket_message.author_type | Passed through from the latest row. | AUTHOR_TYPE | same |
| `author_agent_id` | varchar | stg_fact_ticket_message.author_agent_id | Passed through from the latest row. |  | new |
| `author_customer_id` | varchar | stg_fact_ticket_message.author_customer_id | Passed through from the latest row. |  | new |
| `message_type` | varchar(50) | stg_fact_ticket_message.message_type | Passed through from the latest row. | MESSAGE_TYPE | same |
| `is_public` | boolean | stg_fact_ticket_message.is_public | Passed through from the latest row. | IS_PUBLIC | same |
| `is_internal` | boolean | stg_fact_ticket_message.is_internal | Passed through from the latest row. | IS_INTERNAL | same |
| `is_automated` | boolean | stg_fact_ticket_message.is_automated | Passed through from the latest row. | IS_AUTOMATED | same |
| `message_body` | varchar | stg_fact_ticket_message.message_body | Passed through from the latest row. | MESSAGE_BODY | same |
| `message_body_plain_text` | varchar | stg_fact_ticket_message.message_body_plain_text | Passed through from the latest row. | MESSAGE_BODY_PLAIN_TEXT | same |
| `message_length` | number(10,0) | stg_fact_ticket_message.message_length | Passed through from the latest row. | MESSAGE_LENGTH | same |
| `word_count` | number(10,0) | stg_fact_ticket_message.word_count | Passed through from the latest row. | WORD_COUNT | same |
| `attachment_count` | number(5,0) | stg_fact_ticket_message.attachment_count | Passed through from the latest row. | ATTACHMENT_COUNT | same |
| `attachment_urls` | variant | stg_fact_ticket_message.attachment_urls | Passed through from the latest row. | ATTACHMENT_URLS | same |
| `has_attachments` | boolean | stg_fact_ticket_message.has_attachments | Passed through from the latest row. | HAS_ATTACHMENTS | same |
| `channel` | varchar(100) | stg_fact_ticket_message.channel | Passed through from the latest row. | CHANNEL | same |
| `via_reference` | varchar(255) | stg_fact_ticket_message.via_reference | Passed through from the latest row. | VIA_REFERENCE | same |
| `sentiment_score` | number(5,2) | stg_fact_ticket_message.sentiment_score | Passed through from the latest row. | SENTIMENT_SCORE | same |
| `sentiment_category` | varchar(20) | stg_fact_ticket_message.sentiment_category | Passed through from the latest row. | SENTIMENT_CATEGORY | same |
| `urgency_score` | number(5,2) | stg_fact_ticket_message.urgency_score | Passed through from the latest row. | URGENCY_SCORE | same |
| `intent_primary` | varchar(255) | stg_fact_ticket_message.intent_primary | Passed through from the latest row. | INTENT_PRIMARY | same |
| `intent_confidence` | number(5,2) | stg_fact_ticket_message.intent_confidence | Passed through from the latest row. | INTENT_CONFIDENCE | same |
| `time_since_last_message_minutes` | number(18,2) | stg_fact_ticket_message.time_since_last_message_minutes | Passed through from the latest row. | TIME_SINCE_LAST_MESSAGE_MINUTES | same |
| `is_first_response` | boolean | stg_fact_ticket_message.is_first_response | Passed through from the latest row. | IS_FIRST_RESPONSE | same |
| `email_from` | varchar(500) | stg_fact_ticket_message.email_from | Passed through from the latest row. | EMAIL_FROM | same |
| `email_to` | varchar(500) | stg_fact_ticket_message.email_to | Passed through from the latest row. | EMAIL_TO | same |
| `email_cc` | varchar | stg_fact_ticket_message.email_cc | Passed through from the latest row. | EMAIL_CC | same |
| `email_subject` | varchar(1000) | stg_fact_ticket_message.email_subject | Passed through from the latest row. | EMAIL_SUBJECT | same |
| `status_change_from` | varchar(50) | stg_fact_ticket_message.status_change_from | Passed through from the latest row. | STATUS_CHANGE_FROM | same |
| `status_change_to` | varchar(50) | stg_fact_ticket_message.status_change_to | Passed through from the latest row. | STATUS_CHANGE_TO | same |
| `did_change_status` | boolean | stg_fact_ticket_message.did_change_status | Passed through from the latest row. | DID_CHANGE_STATUS | same |
| `loaded_timestamp` | timestamp_ntz | stg_fact_ticket_message.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_ticket_message.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_ticket_message.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
