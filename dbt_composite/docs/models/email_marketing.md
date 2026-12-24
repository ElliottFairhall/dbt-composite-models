# Email marketing models

Last updated: 2026-12-23 · commit 28d0a157d

9 models. Back to the [index](index.md).

### dim_email_campaign

Email campaign dimension with SCD2. Tracks email-platform-specific campaign attributes. Complementary to REFERENCE_DATA.DIM_CAMPAIGN (generic multi-channel). Grain: one row per campaign version per source platform. dbt composite model: Type 2 dimension; key campaign_key is a hash of the business key (campaign_id, source_system); feed INTEGRATED_DB.EMAIL_MARKETING.stg_dim_email_campaign.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.EMAIL_MARKETING.stg_dim_email_campaign` |
| Key | `campaign_key`, a hash of the business key |
| Business key | `campaign_id`, `source_system` |
| History table | `ods_email_campaign` |
| Durable key | `campaign_durable_key`, the same for every version |
| Reports reading it | `dt_email_campaign_daily`, `dt_email_flow_performance`, `dt_email_programme_monthly`, `vw_email_programme_summary` |

Quality rules (warnings, from `meta.dq`): must be filled: `campaign_key`, `campaign_id`, `source_system`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `campaign_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `campaign_id` | varchar | business key |
| `campaign_name` | varchar(500) |  |
| `campaign_type` | varchar(50) |  |
| `send_date` | date |  |
| `from_email` | varchar(255) |  |
| `from_name` | varchar(255) |  |
| `status` | varchar(50) |  |
| `template_id` | varchar |  |
| `template_name` | varchar(500) |  |
| `list_id` | varchar |  |
| `is_ab_test` | boolean |  |
| `total_send_count` | number(18,0) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) | business key |
| `batch_id` | varchar |  |

</details>

### dim_email_flow

Email automation flow dimension with SCD2. Tracks flow configuration changes over time. Unique to EMAIL_MARKETING domain — no equivalent in MARKETING schema. dbt composite model: Type 2 dimension; key flow_key is a hash of the business key (flow_id, source_system); feed INTEGRATED_DB.EMAIL_MARKETING.stg_dim_email_flow.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.EMAIL_MARKETING.stg_dim_email_flow` |
| Key | `flow_key`, a hash of the business key |
| Business key | `flow_id`, `source_system` |
| History table | `ods_email_flow` |
| Durable key | `flow_durable_key`, the same for every version |

Quality rules (warnings, from `meta.dq`): must be filled: `flow_key`, `flow_id`, `source_system`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `flow_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `flow_id` | varchar | business key |
| `flow_name` | varchar(500) |  |
| `trigger_type` | varchar(100) |  |
| `status` | varchar(50) |  |
| `flow_category` | varchar(100) |  |
| `created_date` | date |  |
| `step_count` | number(5,0) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) | business key |
| `batch_id` | varchar |  |

</details>

### dim_email_list

Email list and audience dimension (SCD1 — current state only). Tracks mailing list configuration. Snapshot history is captured in FACT_LIST_SNAPSHOT_DAILY. Unique to EMAIL_MARKETING domain. dbt composite model: Type 1 dimension; key list_key is a hash of the business key (list_id, source_system); feed INTEGRATED_DB.EMAIL_MARKETING.stg_dim_email_list.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.EMAIL_MARKETING.stg_dim_email_list` |
| Key | `list_key`, a hash of the business key |
| Business key | `list_id`, `source_system` |
| Joined from | `fact_list_snapshot_daily` |

Derived columns: `is_active`.

Quality rules (warnings, from `meta.dq`): must be filled: `list_key`, `list_id`, `source_system`; zero or more: `subscriber_count`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `list_key` | derived | added by the model |
| `is_active` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `list_id` | varchar | business key |
| `list_name` | varchar(500) |  |
| `list_type` | varchar(50) |  |
| `subscriber_count` | number(18,0) |  |
| `created_date` | date |  |
| `is_double_opt_in` | boolean |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) | business key |
| `batch_id` | varchar |  |

</details>

### fact_email_campaign_daily

Daily campaign-level email performance fact (aggregate from message-recipient events). Grain: one row per campaign per send date per source platform. Avoids duplication with MARKETING.FACT_EMAIL_SEND (per-recipient grain). Mutable — platforms re-state metrics. dbt composite model: table built by its own SQL.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |
| Freshness column | `load_timestamp` |

Quality rules (warnings, from `meta.dq`): must be filled: `email_campaign_daily_key`, `campaign_id`, `send_date`; zero or more: `sends`, `deliveries`, `opens`, `unique_opens`, `clicks`, `unique_clicks`, `unsubscribes`, `bounces`, `hard_bounces`, `spam_complaints`, `conversions`; `deliveries` not after `sends`; `unique_opens` not after `deliveries`; `unique_opens` not after `opens`; `unique_clicks` not after `clicks`; `hard_bounces` not after `bounces`; `bounces` not after `sends`.

### fact_list_snapshot_daily

Daily list health snapshot fact. Grain: one row per list per day per source platform. Tracks list growth, churn, and hygiene over time. Unique to EMAIL_MARKETING domain — no equivalent in MARKETING schema. dbt composite model: Fact; key list_snapshot_key is a hash of the grain (list_id, snapshot_date, source_system); feed INTEGRATED_DB.EMAIL_MARKETING.stg_fact_list_snapshot.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.EMAIL_MARKETING.stg_fact_list_snapshot` |
| Key | `list_snapshot_key`, a hash of the grain |
| Grain | `list_id`, `snapshot_date`, `source_system` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_email_list_health`, `dt_email_list_health_daily` |
| Joins to | `dim_email_list` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `list_key` | `dim_email_list` | list_id, source_system | domain `email_marketing` |

Derived columns: `date_key`, `net_subscriber_change`.

Quality rules (warnings, from `meta.dq`): must be filled: `list_snapshot_key`, `list_id`, `snapshot_date`, `source_system`; zero or more: `total_subscribers`, `new_subscribers`, `unsubscribes`, `bounces`, `spam_complaints`, `cleaned_count`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `list_snapshot_key` | derived | added by the model |
| `list_key` | derived | added by the model |
| `date_key` | derived | added by the model |
| `net_subscriber_change` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `snapshot_date` | date | business key |
| `list_id` | varchar(100) | business key |
| `total_subscribers` | number(18,0) |  |
| `new_subscribers` | number(18,0) |  |
| `unsubscribes` | number(18,0) |  |
| `bounces` | number(18,0) |  |
| `spam_complaints` | number(18,0) |  |
| `cleaned_count` | number(18,0) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) | business key |
| `batch_id` | number(38,0) |  |

</details>

### ods_email_campaign

History of the email campaign: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_email_campaign.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_email_campaign` |

### ods_email_flow

History of the email flow: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_email_flow.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_email_flow` |

### stg_email_campaign

Staging view of email campaign: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.EMAIL_MARKETING.stg_dim_email_campaign` |
| Business key | `campaign_id`, `source_system` |
| Left out of history | `load_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `campaign_id` | varchar | business key |
| `campaign_name` | varchar(500) |  |
| `campaign_type` | varchar(50) |  |
| `send_date` | date |  |
| `from_email` | varchar(255) |  |
| `from_name` | varchar(255) |  |
| `status` | varchar(50) |  |
| `template_id` | varchar |  |
| `template_name` | varchar(500) |  |
| `list_id` | varchar |  |
| `is_ab_test` | boolean |  |
| `total_send_count` | number(18,0) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) | business key |
| `batch_id` | varchar |  |

</details>

### stg_email_flow

Staging view of email flow: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.EMAIL_MARKETING.stg_dim_email_flow` |
| Business key | `flow_id`, `source_system` |
| Left out of history | `load_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `flow_id` | varchar | business key |
| `flow_name` | varchar(500) |  |
| `trigger_type` | varchar(100) |  |
| `status` | varchar(50) |  |
| `flow_category` | varchar(100) |  |
| `created_date` | date |  |
| `step_count` | number(5,0) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) | business key |
| `batch_id` | varchar |  |

</details>
