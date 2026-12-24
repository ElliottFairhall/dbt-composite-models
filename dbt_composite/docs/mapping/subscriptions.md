# Subscriptions source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_subscription

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `subscription_key` | varchar | derived | md5 of the version's row key and its valid_from. | SUBSCRIPTION_KEY | was a number; now a text hash |
| `subscription_durable_key` | varchar | derived | md5 of the business key (subscription_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` current version; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `plan_key` | varchar | derived | Hash of feed plan_id finds the `dim_subscription_plan` current version; -1 when it has not arrived. | PLAN_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_subscription.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_subscription.is_deleted | Passed through from the version's history row. |  | new |
| `subscription_id` | varchar | stg_dim_subscription.subscription_id | Passed through from the version's history row. | SUBSCRIPTION_ID | type was varchar(100) |
| `customer_id` | varchar | stg_dim_subscription.customer_id | Passed through from the version's history row. | CUSTOMER_ID | type was varchar(100) |
| `plan_id` | varchar | stg_dim_subscription.plan_id | Passed through from the version's history row. | PLAN_ID | type was varchar(100) |
| `status` | varchar(30) | stg_dim_subscription.status | Passed through from the version's history row. | STATUS | same |
| `mrr` | number(12,2) | stg_dim_subscription.mrr | Passed through from the version's history row. | MRR | same |
| `currency` | varchar(3) | stg_dim_subscription.currency | Passed through from the version's history row. | CURRENCY | same |
| `current_period_start` | timestamp_ntz | stg_dim_subscription.current_period_start | Passed through from the version's history row. | CURRENT_PERIOD_START | same |
| `current_period_end` | timestamp_ntz | stg_dim_subscription.current_period_end | Passed through from the version's history row. | CURRENT_PERIOD_END | same |
| `trial_start` | timestamp_ntz | stg_dim_subscription.trial_start | Passed through from the version's history row. | TRIAL_START | same |
| `trial_end` | timestamp_ntz | stg_dim_subscription.trial_end | Passed through from the version's history row. | TRIAL_END | same |
| `cancel_at` | timestamp_ntz | stg_dim_subscription.cancel_at | Passed through from the version's history row. | CANCEL_AT | same |
| `canceled_at` | timestamp_ntz | stg_dim_subscription.canceled_at | Passed through from the version's history row. | CANCELED_AT | same |
| `cancel_at_period_end` | boolean | stg_dim_subscription.cancel_at_period_end | Passed through from the version's history row. | CANCEL_AT_PERIOD_END | same |
| `collection_method` | varchar(30) | stg_dim_subscription.collection_method | Passed through from the version's history row. | COLLECTION_METHOD | type was varchar(50) |
| `record_created_at` | timestamp_ntz | stg_dim_subscription.record_created_at | Passed through from the version's history row. | RECORD_CREATED_AT | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_subscription.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_subscription.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_subscription.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## dim_subscription_plan

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `plan_key` | varchar | derived | md5 of the version's row key and its valid_from. | PLAN_KEY | was a number; now a text hash |
| `plan_durable_key` | varchar | derived | md5 of the business key (plan_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `load_timestamp` | timestamp_ntz | stg_dim_subscription_plan.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_subscription_plan.is_deleted | Passed through from the version's history row. |  | new |
| `plan_id` | varchar | stg_dim_subscription_plan.plan_id | Passed through from the version's history row. | PLAN_ID | type was varchar(100) |
| `plan_name` | varchar(255) | stg_dim_subscription_plan.plan_name | Passed through from the version's history row. | PLAN_NAME | type was varchar(100) |
| `billing_interval` | varchar(20) | stg_dim_subscription_plan.billing_interval | Passed through from the version's history row. | BILLING_INTERVAL | same |
| `billing_interval_count` | number(5,0) | stg_dim_subscription_plan.billing_interval_count | Passed through from the version's history row. |  | new |
| `amount` | number(12,2) | stg_dim_subscription_plan.amount | Passed through from the version's history row. | AMOUNT | same |
| `currency` | varchar(3) | stg_dim_subscription_plan.currency | Passed through from the version's history row. | CURRENCY | same |
| `trial_days` | number(5,0) | stg_dim_subscription_plan.trial_days | Passed through from the version's history row. | TRIAL_DAYS | same |
| `is_active` | boolean | stg_dim_subscription_plan.is_active | Passed through from the version's history row. | IS_ACTIVE | same |
| `record_created_at` | timestamp_ntz | stg_dim_subscription_plan.record_created_at | Passed through from the version's history row. | RECORD_CREATED_AT | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_subscription_plan.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_dim_subscription_plan.source_system | Passed through from the version's history row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_dim_subscription_plan.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## fact_invoice

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `invoice_key` | varchar | derived | md5 of the grain (invoice_id); empty parts allowed. | INVOICE_KEY | was a number; now a text hash |
| `subscription_key` | varchar | derived | Hash of feed subscription_id finds the `dim_subscription` version in force at the event time; -1 when it has not arrived. | SUBSCRIPTION_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `period_start_key` | integer | derived | YYYYMMDD of feed period_start. | PERIOD_START_KEY | type was number(38,0) |
| `is_overdue` | expression | derived | (f.status not in ('paid', 'void', 'uncollectible') and f.due_date < current_date) | IS_OVERDUE | type was boolean |
| `is_paid` | expression | derived | (f.status = 'paid') | IS_PAID | type was boolean |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_invoice.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_invoice.is_deleted | Passed through from the latest row. |  | new |
| `invoice_id` | varchar | stg_fact_invoice.invoice_id | Passed through from the latest row. | INVOICE_ID | type was varchar(100) |
| `subscription_id` | varchar | stg_fact_invoice.subscription_id | Passed through from the latest row. | SUBSCRIPTION_ID | type was varchar(100) |
| `customer_id` | varchar | stg_fact_invoice.customer_id | Passed through from the latest row. |  | new |
| `status` | varchar(30) | stg_fact_invoice.status | Passed through from the latest row. | STATUS | same |
| `currency` | varchar(3) | stg_fact_invoice.currency | Passed through from the latest row. | CURRENCY | same |
| `amount_due` | number(18,2) | stg_fact_invoice.amount_due | Passed through from the latest row. | AMOUNT_DUE | same |
| `amount_paid` | number(18,2) | stg_fact_invoice.amount_paid | Passed through from the latest row. | AMOUNT_PAID | same |
| `amount_remaining` | number(18,2) | stg_fact_invoice.amount_remaining | Passed through from the latest row. | AMOUNT_REMAINING | same |
| `subtotal` | number(18,2) | stg_fact_invoice.subtotal | Passed through from the latest row. | SUBTOTAL | same |
| `discount_amount` | number(18,2) | stg_fact_invoice.discount_amount | Passed through from the latest row. | DISCOUNT_AMOUNT | same |
| `tax_amount` | number(18,2) | stg_fact_invoice.tax_amount | Passed through from the latest row. | TAX_AMOUNT | same |
| `period_start` | timestamp_ntz | stg_fact_invoice.period_start | Passed through from the latest row. | PERIOD_START | same |
| `period_end` | timestamp_ntz | stg_fact_invoice.period_end | Passed through from the latest row. | PERIOD_END | same |
| `due_date` | date | stg_fact_invoice.due_date | Passed through from the latest row. | DUE_DATE | same |
| `paid_at` | timestamp_ntz | stg_fact_invoice.paid_at | Passed through from the latest row. | PAID_AT | same |
| `voided_at` | timestamp_ntz | stg_fact_invoice.voided_at | Passed through from the latest row. | VOIDED_AT | same |
| `attempt_count` | number(5,0) | stg_fact_invoice.attempt_count | Passed through from the latest row. | ATTEMPT_COUNT | same |
| `dunning_status` | varchar(30) | stg_fact_invoice.dunning_status | Passed through from the latest row. | DUNNING_STATUS | same |
| `record_created_at` | timestamp_ntz | stg_fact_invoice.record_created_at | Passed through from the latest row. | RECORD_CREATED_AT | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_invoice.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(100) | stg_fact_invoice.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_invoice.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_revenue_retention_monthly

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `revenue_retention_key` |  | model SQL | See the model SQL. |  | new |
| `month_start_date_key` |  | model SQL | See the model SQL. |  | new |
| `opening_mrr` |  | model SQL | See the model SQL. |  | new |
| `gross_revenue_retention` |  | model SQL | See the model SQL. |  | new |
| `net_revenue_retention` |  | model SQL | See the model SQL. |  | new |

## fact_subscription_mrr_movement

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `mrr_movement_key` | varchar | derived | md5 of the grain (event_id); empty parts allowed. | MRR_MOVEMENT_KEY | was a number; now a text hash |
| `subscription_key` | varchar | derived | Hash of feed subscription_id finds the `dim_subscription` version in force at the event time; -1 when it has not arrived. | SUBSCRIPTION_KEY | was a number; now a text hash |
| `plan_key` | varchar | derived | Hash of feed new_plan_id finds the `dim_subscription_plan` version in force at the event time; -1 when it has not arrived. | PLAN_KEY | was a number; now a text hash |
| `date_key` | integer | derived | YYYYMMDD of feed event_timestamp. | DATE_KEY | type was number(38,0) |
| `movement_type` | expression | derived | See the model SQL. | MOVEMENT_TYPE | type was varchar(30) |
| `mrr_amount` | expression | derived | See the model SQL. | MRR_AMOUNT | type was number(12,2) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_subscription_event.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_subscription_event.is_deleted | Passed through from the latest row. |  | new |
| `event_id` | varchar(100) | stg_fact_subscription_event.event_id | Passed through from the latest row. | EVENT_ID | same |
| `subscription_id` | varchar(100) | stg_fact_subscription_event.subscription_id | Passed through from the latest row. | SUBSCRIPTION_ID | same |
| `customer_id` | varchar(100) | stg_fact_subscription_event.customer_id | Passed through from the latest row. |  | new |
| `event_type` | varchar(50) | stg_fact_subscription_event.event_type | Passed through from the latest row. |  | new |
| `event_timestamp` | timestamp_ntz | stg_fact_subscription_event.event_timestamp | Passed through from the latest row. | EVENT_TIMESTAMP | same |
| `previous_plan_id` | varchar(100) | stg_fact_subscription_event.previous_plan_id | Passed through from the latest row. |  | new |
| `new_plan_id` | varchar(100) | stg_fact_subscription_event.new_plan_id | Passed through from the latest row. |  | new |
| `previous_status` | varchar(30) | stg_fact_subscription_event.previous_status | Passed through from the latest row. |  | new |
| `new_status` | varchar(30) | stg_fact_subscription_event.new_status | Passed through from the latest row. |  | new |
| `previous_mrr` | number(18,2) | stg_fact_subscription_event.previous_mrr | Passed through from the latest row. | PREVIOUS_MRR | type was number(12,2) |
| `new_mrr` | number(18,2) | stg_fact_subscription_event.new_mrr | Passed through from the latest row. | NEW_MRR | type was number(12,2) |
| `currency` | varchar(3) | stg_fact_subscription_event.currency | Passed through from the latest row. | CURRENCY | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_subscription_event.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_subscription_event.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | number(38,0) | stg_fact_subscription_event.batch_id | Passed through from the latest row. | BATCH_ID | same |

## fact_usage_record

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `usage_record_key` | varchar | derived | md5 of the grain (usage_record_id); empty parts allowed. |  | new |
| `subscription_key` | varchar | derived | Hash of feed subscription_id finds the `dim_subscription` version in force at the event time; -1 when it has not arrived. |  | new |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. |  | new |
| `usage_date_key` | integer | derived | YYYYMMDD of feed usage_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_usage_record.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_usage_record.is_deleted | Passed through from the latest row. |  | new |
| `usage_record_id` | varchar | stg_fact_usage_record.usage_record_id | Passed through from the latest row. |  | new |
| `subscription_id` | varchar | stg_fact_usage_record.subscription_id | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_usage_record.customer_id | Passed through from the latest row. |  | new |
| `usage_date` | date | stg_fact_usage_record.usage_date | Passed through from the latest row. |  | new |
| `metric_name` | varchar(255) | stg_fact_usage_record.metric_name | Passed through from the latest row. |  | new |
| `usage_quantity` | number(18,4) | stg_fact_usage_record.usage_quantity | Passed through from the latest row. |  | new |
| `unit_price` | number(18,6) | stg_fact_usage_record.unit_price | Passed through from the latest row. |  | new |
| `usage_amount` | number(18,2) | stg_fact_usage_record.usage_amount | Passed through from the latest row. |  | new |
| `currency` | varchar(3) | stg_fact_usage_record.currency | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_usage_record.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_usage_record.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_usage_record.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_usage_record.batch_id | Passed through from the latest row. |  | staging only |
