# Subscriptions models

Last updated: 2026-12-23 · commit 28d0a157d

10 models. Back to the [index](index.md).

### dim_subscription

Subscription dimension (SCD2). Each version captures a change in status, plan, or MRR. IS_CURRENT = TRUE gives the current subscription state. dbt composite model: Type 2 dimension; key subscription_key is a hash of the business key (subscription_id); feed INTEGRATED_DB.SUBSCRIPTIONS.stg_dim_subscription.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.SUBSCRIPTIONS.stg_dim_subscription` |
| Key | `subscription_key`, a hash of the business key |
| Business key | `subscription_id` |
| History table | `ods_subscription` |
| Durable key | `subscription_durable_key`, the same for every version |
| Reports reading it | `dt_mrr_movement_daily`, `dt_subscription_health`, `dt_subscription_metrics_daily`, `vw_revenue_forecast` |
| Joined from | `fact_invoice`, `fact_subscription_mrr_movement`, `fact_usage_record` |
| Joins to | `dim_customer`, `dim_subscription_plan` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `plan_key` | `dim_subscription_plan` | plan_id | version in force at event time; domain `subscriptions` |

Quality rules (warnings, from `meta.dq`): must be filled: `subscription_key`, `subscription_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `subscription_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `plan_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `subscription_id` | varchar | business key |
| `customer_id` | varchar |  |
| `plan_id` | varchar |  |
| `status` | varchar(30) |  |
| `mrr` | number(12,2) |  |
| `currency` | varchar(3) |  |
| `current_period_start` | timestamp_ntz |  |
| `current_period_end` | timestamp_ntz |  |
| `trial_start` | timestamp_ntz |  |
| `trial_end` | timestamp_ntz |  |
| `cancel_at` | timestamp_ntz |  |
| `canceled_at` | timestamp_ntz |  |
| `cancel_at_period_end` | boolean |  |
| `collection_method` | varchar(30) |  |
| `record_created_at` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_subscription_plan

Subscription plan dimension (SCD2). Tracks changes to pricing and billing interval over time. dbt composite model: Type 2 dimension; key plan_key is a hash of the business key (plan_id); feed INTEGRATED_DB.SUBSCRIPTIONS.stg_dim_subscription_plan.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.SUBSCRIPTIONS.stg_dim_subscription_plan` |
| Key | `plan_key`, a hash of the business key |
| Business key | `plan_id` |
| History table | `ods_subscription_plan` |
| Durable key | `plan_durable_key`, the same for every version |
| Joined from | `dim_subscription`, `fact_subscription_mrr_movement` |

Quality rules (warnings, from `meta.dq`): must be filled: `plan_key`, `plan_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `plan_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `plan_id` | varchar | business key |
| `plan_name` | varchar(255) |  |
| `billing_interval` | varchar(20) |  |
| `billing_interval_count` | number(5,0) |  |
| `amount` | number(12,2) |  |
| `currency` | varchar(3) |  |
| `trial_days` | number(5,0) |  |
| `is_active` | boolean |  |
| `record_created_at` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_invoice

Invoice fact. Mutable — status updates (open → paid) are applied in place via INVOICE_ID. Drives billing health, dunning recovery, and revenue recognition reporting. dbt composite model: Fact; key invoice_key is a hash of the grain (invoice_id); feed INTEGRATED_DB.SUBSCRIPTIONS.stg_fact_invoice.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SUBSCRIPTIONS.stg_fact_invoice` |
| Key | `invoice_key`, a hash of the grain |
| Grain | `invoice_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_billing_health_daily` |
| Joins to | `dim_customer`, `dim_subscription` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `subscription_key` | `dim_subscription` | subscription_id | version in force at event time; domain `subscriptions` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |

Derived columns: `period_start_key`, `is_overdue`, `is_paid`.

Quality rules (warnings, from `meta.dq`): must be filled: `invoice_key`, `invoice_id`; zero or more: `attempt_count`; `period_start` not after `period_end`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `invoice_key` | derived | added by the model |
| `subscription_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `period_start_key` | derived | added by the model |
| `is_overdue` | derived | added by the model |
| `is_paid` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `invoice_id` | varchar | business key |
| `subscription_id` | varchar |  |
| `customer_id` | varchar |  |
| `status` | varchar(30) |  |
| `currency` | varchar(3) |  |
| `amount_due` | number(18,2) |  |
| `amount_paid` | number(18,2) |  |
| `amount_remaining` | number(18,2) |  |
| `subtotal` | number(18,2) |  |
| `discount_amount` | number(18,2) |  |
| `tax_amount` | number(18,2) |  |
| `period_start` | timestamp_ntz |  |
| `period_end` | timestamp_ntz |  |
| `due_date` | date |  |
| `paid_at` | timestamp_ntz |  |
| `voided_at` | timestamp_ntz |  |
| `attempt_count` | number(5,0) |  |
| `dunning_status` | varchar(30) |  |
| `record_created_at` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_revenue_retention_monthly

Recurring revenue retention by currency and month from the first movement to the current month: opening MRR, new, expansion, contraction, churn, reactivation, closing MRR, gross and net revenue retention. Contraction and churn are negative. dbt composite model: table built by its own SQL; key revenue_retention_key is a hash of the grain (currency, month_start_date); reads fact_subscription_mrr_movement, dim_date.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `revenue_retention_key`, `month_start_date`.

### fact_subscription_mrr_movement

MRR movement fact. One row per subscription lifecycle event (create, upgrade, downgrade, cancel, reactivate). Drives MRR waterfall, churn, and net revenue retention reporting. dbt composite model: Fact; key mrr_movement_key is a hash of the grain (event_id); feed INTEGRATED_DB.SUBSCRIPTIONS.stg_fact_subscription_event.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SUBSCRIPTIONS.stg_fact_subscription_event` |
| Key | `mrr_movement_key`, a hash of the grain |
| Grain | `event_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_mrr_movement_daily`, `dt_subscription_churn_daily`, `dt_subscription_metrics_daily` |
| Joins to | `dim_subscription`, `dim_subscription_plan` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `subscription_key` | `dim_subscription` | subscription_id | version in force at event time; domain `subscriptions` |
| `plan_key` | `dim_subscription_plan` | new_plan_id | version in force at event time; domain `subscriptions` |

Derived columns: `date_key`, `movement_type`, `mrr_amount`.

Quality rules (warnings, from `meta.dq`): must be filled: `mrr_movement_key`, `event_id`; not in the future: `event_timestamp`; `movement_type` one of new, expansion, contraction, churn, reactivation, other.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `mrr_movement_key` | derived | added by the model |
| `subscription_key` | derived | added by the model |
| `plan_key` | derived | added by the model |
| `date_key` | derived | added by the model |
| `movement_type` | derived | added by the model |
| `mrr_amount` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `event_id` | varchar(100) | business key |
| `subscription_id` | varchar(100) |  |
| `customer_id` | varchar(100) |  |
| `event_type` | varchar(50) |  |
| `event_timestamp` | timestamp_ntz |  |
| `previous_plan_id` | varchar(100) |  |
| `new_plan_id` | varchar(100) |  |
| `previous_status` | varchar(30) |  |
| `new_status` | varchar(30) |  |
| `previous_mrr` | number(18,2) |  |
| `new_mrr` | number(18,2) |  |
| `currency` | varchar(3) |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | number(38,0) |  |

</details>

### fact_usage_record

One row per amount of metered usage on a subscription.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SUBSCRIPTIONS.stg_fact_usage_record` |
| Key | `usage_record_key`, a hash of the grain |
| Grain | `usage_record_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_usage_monthly` |
| Joins to | `dim_customer`, `dim_subscription` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `subscription_key` | `dim_subscription` | subscription_id | version in force at event time; domain `subscriptions` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |

Derived columns: `usage_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `usage_record_key`, `usage_record_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `usage_record_key` | derived | added by the model |
| `subscription_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `usage_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `usage_record_id` | varchar | business key |
| `subscription_id` | varchar |  |
| `customer_id` | varchar |  |
| `usage_date` | date |  |
| `metric_name` | varchar(255) |  |
| `usage_quantity` | number(18,4) |  |
| `unit_price` | number(18,6) |  |
| `usage_amount` | number(18,2) |  |
| `currency` | varchar(3) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### ods_subscription

History of the subscription: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_subscription.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_subscription` |

### ods_subscription_plan

History of the subscription plan: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_subscription_plan.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_subscription_plan` |

### stg_subscription

Staging view of subscription: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.SUBSCRIPTIONS.stg_dim_subscription` |
| Business key | `subscription_id` |
| Left out of history | `load_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `subscription_id` | varchar | business key |
| `customer_id` | varchar |  |
| `plan_id` | varchar |  |
| `status` | varchar(30) |  |
| `mrr` | number(12,2) |  |
| `currency` | varchar(3) |  |
| `current_period_start` | timestamp_ntz |  |
| `current_period_end` | timestamp_ntz |  |
| `trial_start` | timestamp_ntz |  |
| `trial_end` | timestamp_ntz |  |
| `cancel_at` | timestamp_ntz |  |
| `canceled_at` | timestamp_ntz |  |
| `cancel_at_period_end` | boolean |  |
| `collection_method` | varchar(30) |  |
| `record_created_at` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### stg_subscription_plan

Staging view of subscription plan: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.SUBSCRIPTIONS.stg_dim_subscription_plan` |
| Business key | `plan_id` |
| Left out of history | `load_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `plan_id` | varchar | business key |
| `plan_name` | varchar(255) |  |
| `billing_interval` | varchar(20) |  |
| `billing_interval_count` | number(5,0) |  |
| `amount` | number(12,2) |  |
| `currency` | varchar(3) |  |
| `trial_days` | number(5,0) |  |
| `is_active` | boolean |  |
| `record_created_at` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>
