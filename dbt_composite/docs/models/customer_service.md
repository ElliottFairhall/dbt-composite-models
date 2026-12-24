# Customer service models

Last updated: 2026-12-23 · commit 28d0a157d

7 models. Back to the [index](index.md).

### dim_agent

Support agent dimension (SCD2) extending REFERENCE_DATA.DIM_EMPLOYEE with customer service attributes. Tracks agent tier, specialties, team assignment, and performance metrics. Links to the help desk system's agent records. dbt composite model: Type 2 dimension; key agent_key is a hash of the business key (agent_id); feed INTEGRATED_DB.CUSTOMER_SERVICE.stg_dim_agent.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.CUSTOMER_SERVICE.stg_dim_agent` |
| Key | `agent_key`, a hash of the business key |
| Business key | `agent_id` |
| History table | `ods_agent` |
| Durable key | `agent_durable_key`, the same for every version |
| Reports reading it | `dt_agent_performance`, `dt_agent_performance_weekly` |
| Joined from | `fact_support_ticket`, `fact_ticket_message` |
| Joins to | `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `agent_key`, `agent_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `agent_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `agent_id` | varchar | business key |
| `employee_id` | varchar |  |
| `agent_name` | varchar(500) |  |
| `agent_email` | varchar(255) |  |
| `agent_role` | varchar(100) |  |
| `agent_tier` | varchar(20) |  |
| `specialties` | variant |  |
| `languages_supported` | variant |  |
| `certifications` | variant |  |
| `team_name` | varchar(255) |  |
| `team_id` | varchar |  |
| `territory` | varchar(255) |  |
| `shift` | varchar(50) |  |
| `is_active` | boolean |  |
| `status` | varchar(50) |  |
| `max_concurrent_tickets` | number(5,0) |  |
| `average_resolution_time_hours` | number(10,2) |  |
| `average_csat_score` | number(5,2) |  |
| `total_tickets_resolved` | number(18,0) |  |
| `first_response_time_minutes` | number(10,2) |  |
| `hire_date` | date |  |
| `training_completion_date` | date |  |
| `last_active_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### dim_ticket_category

Ticket category/classification dimension with hierarchical support. Defines ticket types, priorities, and SLA targets for customer service analytics. Used for ticket routing and performance tracking. dbt composite model: Type 1 dimension; key ticket_category_key is a hash of the business key (category_id); feed INTEGRATED_DB.CUSTOMER_SERVICE.stg_dim_ticket_category.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.CUSTOMER_SERVICE.stg_dim_ticket_category` |
| Key | `ticket_category_key`, a hash of the business key |
| Business key | `category_id` |
| Joined from | `fact_support_ticket` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `parent_category_key` | `dim_ticket_category` (durable key) | parent_category_id | parent or manager |

Quality rules (warnings, from `meta.dq`): must be filled: `ticket_category_key`, `category_id`; zero or more: `sla_first_response_minutes`, `sla_resolution_hours`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `ticket_category_key` | derived | added by the model |
| `parent_category_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `category_id` | varchar | business key |
| `category_name` | varchar(255) |  |
| `parent_category_id` | varchar |  |
| `category_level` | number(2,0) |  |
| `category_path` | varchar(1000) |  |
| `category_type` | varchar(50) |  |
| `priority_default` | varchar(20) |  |
| `department` | varchar(100) |  |
| `sla_first_response_minutes` | number(10,0) |  |
| `sla_resolution_hours` | number(10,2) |  |
| `is_active` | boolean |  |
| `description` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |

</details>

### fact_customer_interaction

Customer interaction fact covering METADATA, digital, and engagement events across channels. dbt composite model: Fact; key interaction_key is a hash of the grain (source_system, interaction_id); feed INTEGRATED_DB.CUSTOMER_SERVICE.stg_fact_customer_interaction.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.CUSTOMER_SERVICE.stg_fact_customer_interaction` |
| Key | `interaction_key`, a hash of the grain |
| Grain | `source_system`, `interaction_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_customer_marketing_360`, `vw_stg_customer_interactions` |
| Joined from | `fact_customer_feedback` |
| Joins to | `dim_campaign`, `dim_channel`, `dim_customer`, `dim_device`, `dim_promotion` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `channel_key` | `dim_channel` | channel_id | domain `reference_data` |
| `device_key` | `dim_device` | device_id | domain `reference_data` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `promotion_key` | `dim_promotion` | promotion_id | version in force at event time; domain `reference_data` |

Derived columns: `date_key`, `time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `interaction_key`, `source_system`, `interaction_id`; zero or more: `event_count`, `duration_seconds`; not in the future: `interaction_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `interaction_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `channel_key` | derived | added by the model |
| `device_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `promotion_key` | derived | added by the model |
| `date_key` | derived | added by the model |
| `time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `customer_id` | varchar |  |
| `channel_id` | varchar |  |
| `device_id` | varchar |  |
| `interaction_type` | varchar(50) |  |
| `interaction_subtype` | varchar(50) |  |
| `session_id` | varchar |  |
| `campaign_id` | varchar |  |
| `promotion_id` | varchar |  |
| `order_id` | varchar |  |
| `event_count` | number(6,0) |  |
| `duration_seconds` | number(10,0) |  |
| `outcome_code` | varchar(50) |  |
| `satisfaction_score` | number(3,0) |  |
| `notes` | string |  |
| `source_system` | varchar(50) | business key |
| `batch_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `interaction_id` | varchar | business key |
| `interaction_timestamp` | timestamp_ntz |  |

</details>

### fact_support_ticket

Support ticket fact (accumulating snapshot) from the help desk system. Tracks customer service requests with milestone timestamps (created, first response, solved, closed), SLA metrics, satisfaction scores, and resolution details. Links to REFERENCE_DATA.DIM_CUSTOMER (via ZENDESK_USER_ID) for customer 360. Supports agent productivity, SLA compliance, and customer satisfaction analytics. dbt composite model: Fact; key support_ticket_key is a hash of the grain (source_system, ticket_id); feed INTEGRATED_DB.CUSTOMER_SERVICE.stg_fact_support_ticket.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.CUSTOMER_SERVICE.stg_fact_support_ticket` |
| Key | `support_ticket_key`, a hash of the grain |
| Grain | `source_system`, `ticket_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_agent_performance`, `dt_agent_performance_weekly`, `dt_support_metrics_daily`, `dt_ticket_backlog`, `dt_ticket_metrics_daily` |
| Joined from | `fact_ticket_message` |
| Joins to | `dim_agent`, `dim_customer`, `dim_product`, `dim_ticket_category` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `assigned_agent_key` | `dim_agent` | assigned_agent_id | version in force at event time; domain `customer_service` |
| `created_by_agent_key` | `dim_agent` | created_by_agent_id | version in force at event time; domain `customer_service` |
| `category_key` | `dim_ticket_category` | category_id | domain `customer_service` |
| `escalated_to_agent_key` | `dim_agent` | escalated_to_agent_id | version in force at event time; domain `customer_service` |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |

Derived columns: `created_date_key`, `first_response_date_key`, `solved_date_key`, `closed_date_key`, `created_time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `support_ticket_key`, `source_system`, `ticket_id`; zero or more: `time_to_first_response_minutes`, `time_to_resolution_hours`, `time_to_closed_hours`, `total_handle_time_minutes`, `sla_breach_count`, `agent_touch_count`, `customer_reply_count`, `total_message_count`, `internal_note_count`, `reopen_count`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `support_ticket_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `assigned_agent_key` | derived | added by the model |
| `created_by_agent_key` | derived | added by the model |
| `category_key` | derived | added by the model |
| `escalated_to_agent_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `created_date_key` | derived | added by the model |
| `first_response_date_key` | derived | added by the model |
| `solved_date_key` | derived | added by the model |
| `closed_date_key` | derived | added by the model |
| `created_time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `ticket_id` | varchar | business key |
| `ticket_number` | varchar(100) |  |
| `customer_id` | varchar |  |
| `assigned_agent_id` | varchar |  |
| `created_by_agent_id` | varchar |  |
| `category_id` | varchar |  |
| `ticket_type` | varchar(100) |  |
| `priority` | varchar(20) |  |
| `severity` | varchar(20) |  |
| `status` | varchar(50) |  |
| `channel` | varchar(100) |  |
| `sub_channel` | varchar(100) |  |
| `created_timestamp` | timestamp_ntz |  |
| `first_response_timestamp` | timestamp_ntz |  |
| `solved_timestamp` | timestamp_ntz |  |
| `closed_timestamp` | timestamp_ntz |  |
| `last_update_timestamp` | timestamp_ntz |  |
| `time_to_first_response_minutes` | number(18,2) |  |
| `time_to_resolution_hours` | number(18,2) |  |
| `time_to_closed_hours` | number(18,2) |  |
| `total_handle_time_minutes` | number(18,2) |  |
| `first_response_sla_breached` | boolean |  |
| `resolution_sla_breached` | boolean |  |
| `sla_breach_count` | number(5,0) |  |
| `agent_touch_count` | number(10,0) |  |
| `customer_reply_count` | number(10,0) |  |
| `total_message_count` | number(10,0) |  |
| `internal_note_count` | number(10,0) |  |
| `reopen_count` | number(5,0) |  |
| `is_reopened` | boolean |  |
| `first_solve_date` | date |  |
| `csat_score` | number(5,2) |  |
| `csat_comment` | varchar |  |
| `csat_submitted_date` | date |  |
| `assigned_team` | varchar(255) |  |
| `escalation_level` | number(2,0) |  |
| `is_escalated` | boolean |  |
| `escalated_to_agent_id` | varchar |  |
| `parent_ticket_id` | varchar |  |
| `merged_into_ticket_id` | varchar |  |
| `is_merged` | boolean |  |
| `is_first_ticket` | boolean |  |
| `customer_total_tickets` | number(10,0) |  |
| `account_value` | number(18,2) |  |
| `product_id` | varchar |  |
| `order_id` | varchar |  |
| `is_open` | boolean |  |
| `is_solved` | boolean |  |
| `is_closed` | boolean |  |
| `is_pending` | boolean |  |
| `tags` | variant |  |
| `keywords` | varchar |  |
| `subject` | varchar(1000) |  |
| `description` | varchar |  |
| `description_length` | number(10,0) |  |
| `sentiment_score` | number(5,2) |  |
| `sentiment_category` | varchar(20) |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) | business key |
| `batch_id` | varchar |  |

</details>

### fact_ticket_message

Ticket message/comment fact at message grain from the help desk system. Captures all messages, notes, and interactions within support tickets. Includes sentiment analysis, response time tracking, and content analytics. Enables conversation analysis, agent communication patterns, and customer sentiment trending. dbt composite model: Fact; key ticket_message_key is a hash of the grain (source_system, message_id); feed INTEGRATED_DB.CUSTOMER_SERVICE.stg_fact_ticket_message.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.CUSTOMER_SERVICE.stg_fact_ticket_message` |
| Key | `ticket_message_key`, a hash of the grain |
| Grain | `source_system`, `message_id` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_agent`, `dim_customer`, `fact_support_ticket` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `support_ticket_key` | `fact_support_ticket` | source_system, ticket_id | a fact, key built from its grain; domain `customer_service` |
| `author_agent_key` | `dim_agent` | author_agent_id | version in force at event time; domain `customer_service` |
| `author_customer_key` | `dim_customer` | author_customer_id | version in force at event time; domain `customer` |

Derived columns: `message_date_key`, `message_time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `ticket_message_key`, `source_system`, `message_id`; zero or more: `word_count`, `attachment_count`, `time_since_last_message_minutes`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `ticket_message_key` | derived | added by the model |
| `support_ticket_key` | derived | added by the model |
| `author_agent_key` | derived | added by the model |
| `author_customer_key` | derived | added by the model |
| `message_date_key` | derived | added by the model |
| `message_time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `message_id` | varchar | business key |
| `ticket_id` | varchar |  |
| `message_sequence` | number(10,0) |  |
| `message_timestamp` | timestamp_ntz |  |
| `author_type` | varchar(50) |  |
| `author_agent_id` | varchar |  |
| `author_customer_id` | varchar |  |
| `message_type` | varchar(50) |  |
| `is_public` | boolean |  |
| `is_internal` | boolean |  |
| `is_automated` | boolean |  |
| `message_body` | varchar |  |
| `message_body_plain_text` | varchar |  |
| `message_length` | number(10,0) |  |
| `word_count` | number(10,0) |  |
| `attachment_count` | number(5,0) |  |
| `attachment_urls` | variant |  |
| `has_attachments` | boolean |  |
| `channel` | varchar(100) |  |
| `via_reference` | varchar(255) |  |
| `sentiment_score` | number(5,2) |  |
| `sentiment_category` | varchar(20) |  |
| `urgency_score` | number(5,2) |  |
| `intent_primary` | varchar(255) |  |
| `intent_confidence` | number(5,2) |  |
| `time_since_last_message_minutes` | number(18,2) |  |
| `is_first_response` | boolean |  |
| `email_from` | varchar(500) |  |
| `email_to` | varchar(500) |  |
| `email_cc` | varchar |  |
| `email_subject` | varchar(1000) |  |
| `status_change_from` | varchar(50) |  |
| `status_change_to` | varchar(50) |  |
| `did_change_status` | boolean |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) | business key |
| `batch_id` | varchar |  |

</details>

### ods_agent

History of the agent: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_agent.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_agent` |

### stg_agent

Staging view of agent: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.CUSTOMER_SERVICE.stg_dim_agent` |
| Business key | `agent_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `agent_id` | varchar | business key |
| `employee_id` | varchar |  |
| `agent_name` | varchar(500) |  |
| `agent_email` | varchar(255) |  |
| `agent_role` | varchar(100) |  |
| `agent_tier` | varchar(20) |  |
| `specialties` | variant |  |
| `languages_supported` | variant |  |
| `certifications` | variant |  |
| `team_name` | varchar(255) |  |
| `team_id` | varchar |  |
| `territory` | varchar(255) |  |
| `shift` | varchar(50) |  |
| `is_active` | boolean |  |
| `status` | varchar(50) |  |
| `max_concurrent_tickets` | number(5,0) |  |
| `average_resolution_time_hours` | number(10,2) |  |
| `average_csat_score` | number(5,2) |  |
| `total_tickets_resolved` | number(18,0) |  |
| `first_response_time_minutes` | number(10,2) |  |
| `hire_date` | date |  |
| `training_completion_date` | date |  |
| `last_active_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>
