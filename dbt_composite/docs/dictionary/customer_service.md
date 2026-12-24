# Customer service data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_agent

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `agent_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `agent_durable_key` | varchar | durable key | The same for every version of one agent. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True if current version |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes |  |
| `employee_key` | varchar | link | FK to REFERENCE_DATA.DIM_EMPLOYEE (master employee record) Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `agent_id` | varchar | business key | Business identifier for agent | must be filled |
| `employee_id` | varchar | link source | Business identifier of the employee; used to find `employee_key`. |  |
| `agent_name` | varchar(500) | attribute | Agent full name |  |
| `agent_email` | varchar(255) | attribute | Agent email address |  |
| `agent_role` | varchar(100) | attribute | Agent role (Agent, Team Lead, Manager, Admin) |  |
| `agent_tier` | varchar(20) | attribute | Support tier (T1, T2, T3, Specialist) |  |
| `specialties` | variant | attribute | JSON array of agent specialties/skills |  |
| `languages_supported` | variant | attribute | JSON array of supported languages |  |
| `certifications` | variant | attribute | JSON array of certifications |  |
| `team_name` | varchar(255) | attribute | Support team name |  |
| `team_id` | varchar | attribute | Support team ID |  |
| `territory` | varchar(255) | attribute | Assigned territory/region |  |
| `shift` | varchar(50) | attribute | Assigned shift (Day, Evening, Night, 24/7) |  |
| `is_active` | boolean | attribute | True if agent is currently active |  |
| `status` | varchar(50) | attribute | Current status (Available, Busy, Away, Offline) |  |
| `max_concurrent_tickets` | number(5,0) | attribute | Maximum concurrent ticket capacity |  |
| `average_resolution_time_hours` | number(10,2) | attribute | Average ticket resolution time |  |
| `average_csat_score` | number(5,2) | attribute | Average customer satisfaction score (1-5) |  |
| `total_tickets_resolved` | number(18,0) | attribute | Lifetime tickets resolved |  |
| `first_response_time_minutes` | number(10,2) | attribute | Average first response time |  |
| `hire_date` | date | attribute | Agent hire date |  |
| `training_completion_date` | date | attribute | Training completion date |  |
| `last_active_date` | date | attribute | Last active date |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system (help desk, chat or email platform) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_ticket_category

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `ticket_category_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `parent_category_key` | varchar | link | FK to parent category (self-referencing hierarchy) Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `category_id` | varchar | business key | Business identifier for category | must be filled |
| `category_name` | varchar(255) | attribute | Category display name |  |
| `parent_category_id` | varchar | attribute | Business identifier of the category above this one; empty for a top-level category. |  |
| `category_level` | number(2,0) | attribute | Hierarchy level (1 = top level) |  |
| `category_path` | varchar(1000) | attribute | Full hierarchy path (e.g., "Technical > Software > Login Issues") |  |
| `category_type` | varchar(50) | attribute | Type (Issue, Question, Feature Request, Bug, Complaint) |  |
| `priority_default` | varchar(20) | attribute | Default priority for this category (Low, Medium, High, Urgent) |  |
| `department` | varchar(100) | attribute | Responsible department |  |
| `sla_first_response_minutes` | number(10,0) | attribute | Target first response time in minutes | zero or more |
| `sla_resolution_hours` | number(10,2) | attribute | Target resolution time in hours | zero or more |
| `is_active` | boolean | attribute | True if category is currently in use |  |
| `description` | varchar | attribute | Category description and usage guidelines |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system (help desk, chat or email platform) |  |

## fact_customer_interaction

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `interaction_key` | varchar | key | Surrogate key for customer interaction Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `channel_key` | varchar | link | FK to DIM_CHANNEL Text hash in the composite models; -1 when unknown. |  |
| `device_key` | varchar | link | FK to DIM_DEVICE Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | Optional FK to MARKETING.DIM_CAMPAIGN Text hash in the composite models; -1 when unknown. |  |
| `promotion_key` | varchar | link | Optional FK to MARKETING.DIM_PROMOTION Text hash in the composite models; -1 when unknown. |  |
| `date_key` | integer | date key | Date surrogate key |  |
| `time_key` | integer | time key | Time surrogate key |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `channel_id` | varchar | link source | Business identifier of the channel; used to find `channel_key`. |  |
| `device_id` | varchar | link source | Business identifier of the device; used to find `device_key`. |  |
| `interaction_type` | varchar(50) | attribute | Type (Website Visit, Support Ticket, Chat, Call, Social) |  |
| `interaction_subtype` | varchar(50) | attribute | Subtype or event name |  |
| `session_id` | varchar | attribute | Session identifier for digital events |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `promotion_id` | varchar | link source | Business identifier of the promotion; used to find `promotion_key`. |  |
| `order_id` | varchar | attribute | Related order identifier when present |  |
| `event_count` | number(6,0) | attribute | Count of events aggregated in this record | zero or more |
| `duration_seconds` | number(10,0) | attribute | Duration in seconds for the interaction | zero or more |
| `outcome_code` | varchar(50) | attribute | Outcome (Resolved, Escalated, Converted) |  |
| `satisfaction_score` | number(3,0) | attribute | CSAT / NPS like score (1-10) |  |
| `notes` | string | attribute | Free-form notes or transcript reference |  |
| `source_system` | varchar(50) | business key | Source system capturing the interaction | must be filled |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Record last update timestamp |  |
| `interaction_id` | varchar | business key | Business identifier; part of the key of the customer interaction. | must be filled |
| `interaction_timestamp` | timestamp_ntz | attribute | When the interaction took place, in UTC. | not in the future |

## fact_support_ticket

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `support_ticket_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER (unified customer) Text hash in the composite models; -1 when unknown. |  |
| `assigned_agent_key` | varchar | link | FK to CUSTOMER_SERVICE.DIM_AGENT (currently assigned) Text hash in the composite models; -1 when unknown. |  |
| `created_by_agent_key` | varchar | link | FK to CUSTOMER_SERVICE.DIM_AGENT (agent who created) Text hash in the composite models; -1 when unknown. |  |
| `category_key` | varchar | link | FK to CUSTOMER_SERVICE.DIM_TICKET_CATEGORY Text hash in the composite models; -1 when unknown. |  |
| `escalated_to_agent_key` | varchar | link | FK to agent escalated to Text hash in the composite models; -1 when unknown. |  |
| `product_key` | varchar | link | FK to PRODUCTS.DIM_PRODUCT (if product-related) Text hash in the composite models; -1 when unknown. |  |
| `created_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `first_response_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `solved_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `closed_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `created_time_key` | integer | time key | FK to REFERENCE_DATA.DIM_TIME |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `ticket_id` | varchar | business key | Ticket ID from support system | must be filled |
| `ticket_number` | varchar(100) | attribute | User-facing ticket number |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `assigned_agent_id` | varchar | link source | Business identifier of the agent; used to find `assigned_agent_key`. |  |
| `created_by_agent_id` | varchar | link source | Business identifier of the agent; used to find `created_by_agent_key`. |  |
| `category_id` | varchar | link source | Business identifier of the ticket category; used to find `category_key`. |  |
| `ticket_type` | varchar(100) | attribute | Type (Question, Incident, Problem, Task, Feature Request) |  |
| `priority` | varchar(20) | attribute | Priority (Low, Medium, High, Urgent) |  |
| `severity` | varchar(20) | attribute | Severity (Minor, Major, Critical) |  |
| `status` | varchar(50) | attribute | Status (New, Open, Pending, On Hold, Solved, Closed) |  |
| `channel` | varchar(100) | attribute | Contact channel (Email, Chat, Phone, Web Portal, Social Media, SMS) |  |
| `sub_channel` | varchar(100) | attribute | Sub-channel (Twitter, Facebook, WhatsApp) |  |
| `created_timestamp` | timestamp_ntz | attribute | Ticket creation timestamp |  |
| `first_response_timestamp` | timestamp_ntz | attribute | First agent response timestamp |  |
| `solved_timestamp` | timestamp_ntz | attribute | Ticket solved timestamp |  |
| `closed_timestamp` | timestamp_ntz | attribute | Ticket closed timestamp |  |
| `last_update_timestamp` | timestamp_ntz | attribute | Last update timestamp |  |
| `time_to_first_response_minutes` | number(18,2) | attribute | Minutes from creation to first response | zero or more |
| `time_to_resolution_hours` | number(18,2) | attribute | Hours from creation to solved | zero or more |
| `time_to_closed_hours` | number(18,2) | attribute | Hours from creation to closed | zero or more |
| `total_handle_time_minutes` | number(18,2) | attribute | Total agent time spent on ticket | zero or more |
| `first_response_sla_breached` | boolean | attribute | True if first response SLA missed |  |
| `resolution_sla_breached` | boolean | attribute | True if resolution SLA missed |  |
| `sla_breach_count` | number(5,0) | attribute | Number of SLA breaches | zero or more |
| `agent_touch_count` | number(10,0) | attribute | Number of agent responses | zero or more |
| `customer_reply_count` | number(10,0) | attribute | Number of customer replies | zero or more |
| `total_message_count` | number(10,0) | attribute | Total messages in ticket | zero or more |
| `internal_note_count` | number(10,0) | attribute | Internal notes/comments | zero or more |
| `reopen_count` | number(5,0) | attribute | Number of times ticket was reopened | zero or more |
| `is_reopened` | boolean | attribute | True if ticket has been reopened |  |
| `first_solve_date` | date | attribute | Date of first solve (before any reopens) |  |
| `csat_score` | number(5,2) | attribute | Customer satisfaction score (1-5) |  |
| `csat_comment` | varchar | attribute | Customer satisfaction comment |  |
| `csat_submitted_date` | date | attribute | Date CSAT survey submitted |  |
| `assigned_team` | varchar(255) | attribute | Assigned support team |  |
| `escalation_level` | number(2,0) | attribute | Escalation level (1, 2, 3, etc.) |  |
| `is_escalated` | boolean | attribute | True if ticket was escalated |  |
| `escalated_to_agent_id` | varchar | link source | Business identifier of the agent; used to find `escalated_to_agent_key`. |  |
| `parent_ticket_id` | varchar | attribute | Parent ticket ID (for follow-ups) |  |
| `merged_into_ticket_id` | varchar | attribute | Ticket ID this was merged into |  |
| `is_merged` | boolean | attribute | True if ticket was merged |  |
| `is_first_ticket` | boolean | attribute | True if customer's first ticket |  |
| `customer_total_tickets` | number(10,0) | attribute | Customer's total ticket count at creation |  |
| `account_value` | number(18,2) | attribute | Account value/LTV of customer |  |
| `product_id` | varchar | link source | Business identifier of the product; used to find `product_key`. |  |
| `order_id` | varchar | attribute | Related order ID (links to ORDERS.FACT_ORDER) |  |
| `is_open` | boolean | attribute | True if ticket is currently open |  |
| `is_solved` | boolean | attribute | True if ticket is solved |  |
| `is_closed` | boolean | attribute | True if ticket is closed |  |
| `is_pending` | boolean | attribute | True if waiting on customer |  |
| `tags` | variant | attribute | JSON array of ticket tags |  |
| `keywords` | varchar | attribute | Extracted keywords for search/analytics |  |
| `subject` | varchar(1000) | attribute | Ticket subject line |  |
| `description` | varchar | attribute | Full ticket description (first message) |  |
| `description_length` | number(10,0) | attribute | Character length of description |  |
| `sentiment_score` | number(5,2) | attribute | Sentiment score (-1 to 1, negative to positive) |  |
| `sentiment_category` | varchar(20) | attribute | Sentiment category (Negative, Neutral, Positive) |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `source_system` | varchar(50) | business key | Source system (help desk, chat or email platform) | must be filled |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_ticket_message

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `ticket_message_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `support_ticket_key` | varchar | link | FK to CUSTOMER_SERVICE.FACT_SUPPORT_TICKET Text hash in the composite models; -1 when unknown. |  |
| `author_agent_key` | varchar | link | FK to CUSTOMER_SERVICE.DIM_AGENT (if agent) Text hash in the composite models; -1 when unknown. |  |
| `author_customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER (if customer) Text hash in the composite models; -1 when unknown. |  |
| `message_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `message_time_key` | integer | time key | FK to REFERENCE_DATA.DIM_TIME |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `message_id` | varchar | business key | Message ID from support system | must be filled |
| `ticket_id` | varchar | link source | Parent ticket ID (links to FACT_SUPPORT_TICKET) |  |
| `message_sequence` | number(10,0) | attribute | Message sequence number within ticket |  |
| `message_timestamp` | timestamp_ntz | attribute | Message creation timestamp |  |
| `author_type` | varchar(50) | attribute | Author type (Agent, Customer, System) |  |
| `author_agent_id` | varchar | link source | Business identifier of the agent; used to find `author_agent_key`. |  |
| `author_customer_id` | varchar | link source | Business identifier of the customer; used to find `author_customer_key`. |  |
| `message_type` | varchar(50) | attribute | Message type (Reply, Note, Internal Comment, System Message) |  |
| `is_public` | boolean | attribute | True if visible to customer |  |
| `is_internal` | boolean | attribute | True if internal note (agent-only) |  |
| `is_automated` | boolean | attribute | True if automated/bot message |  |
| `message_body` | varchar | attribute | Full message body |  |
| `message_body_plain_text` | varchar | attribute | Plain text version (no HTML) |  |
| `message_length` | number(10,0) | attribute | Character count of message |  |
| `word_count` | number(10,0) | attribute | Word count | zero or more |
| `attachment_count` | number(5,0) | attribute | Number of attachments | zero or more |
| `attachment_urls` | variant | attribute | JSON array of attachment URLs |  |
| `has_attachments` | boolean | attribute | True if message has attachments |  |
| `channel` | varchar(100) | attribute | Message channel (Email, Chat, Phone Note, SMS) |  |
| `via_reference` | varchar(255) | attribute | Channel reference (email address, phone number) |  |
| `sentiment_score` | number(5,2) | attribute | Sentiment score (-1 to 1) |  |
| `sentiment_category` | varchar(20) | attribute | Sentiment (Negative, Neutral, Positive) |  |
| `urgency_score` | number(5,2) | attribute | Detected urgency level (0-1) |  |
| `intent_primary` | varchar(255) | attribute | Primary detected intent |  |
| `intent_confidence` | number(5,2) | attribute | ML confidence score (0-1) |  |
| `time_since_last_message_minutes` | number(18,2) | attribute | Minutes since previous message in ticket | zero or more |
| `is_first_response` | boolean | attribute | True if first agent response to ticket |  |
| `email_from` | varchar(500) | attribute | From email address |  |
| `email_to` | varchar(500) | attribute | To email address |  |
| `email_cc` | varchar | attribute | CC email addresses |  |
| `email_subject` | varchar(1000) | attribute | Email subject |  |
| `status_change_from` | varchar(50) | attribute | Ticket status before message |  |
| `status_change_to` | varchar(50) | attribute | Ticket status after message |  |
| `did_change_status` | boolean | attribute | True if message changed ticket status |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `source_system` | varchar(50) | business key | Source system (help desk, chat or email platform) | must be filled |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
