# Subscriptions data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_subscription

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `subscription_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `subscription_durable_key` | varchar | durable key | The same for every version of one subscription. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | Current version flag |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff of tracked attributes: STATUS, PLAN_ID, MRR, CANCEL_AT_PERIOD_END |  |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `plan_key` | varchar | link | FK to SUBSCRIPTIONS.DIM_SUBSCRIPTION_PLAN (current plan at time of SCD2 version) Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `subscription_id` | varchar | business key | Natural key from source platform | must be filled |
| `customer_id` | varchar | link source | Customer business ID (denormalised) |  |
| `plan_id` | varchar | link source | Plan natural key (denormalised) |  |
| `status` | varchar(30) | attribute | Subscription status: active \| trialing \| past_due \| canceled \| paused \| unpaid |  |
| `mrr` | number(12,2) | attribute | Monthly recurring revenue at this version |  |
| `currency` | varchar(3) | attribute | ISO 4217 currency code |  |
| `current_period_start` | timestamp_ntz | attribute | Start of current billing period |  |
| `current_period_end` | timestamp_ntz | attribute | End of current billing period |  |
| `trial_start` | timestamp_ntz | attribute | Trial period start timestamp |  |
| `trial_end` | timestamp_ntz | attribute | Trial period end timestamp |  |
| `cancel_at` | timestamp_ntz | attribute | Scheduled cancellation timestamp |  |
| `canceled_at` | timestamp_ntz | attribute | Actual cancellation timestamp |  |
| `cancel_at_period_end` | boolean | attribute | Whether subscription cancels at end of current period |  |
| `collection_method` | varchar(30) | attribute | Payment collection method: charge_automatically \| send_invoice |  |
| `record_created_at` | timestamp_ntz | attribute | Record creation timestamp in source platform |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Origin platform identifier |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_subscription_plan

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `plan_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `plan_durable_key` | varchar | durable key | The same for every version of one plan. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | Current version flag |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff of tracked attributes: PLAN_NAME, BILLING_INTERVAL, AMOUNT, IS_ACTIVE |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `plan_id` | varchar | business key | Natural key from source platform | must be filled |
| `plan_name` | varchar(255) | attribute | Human-readable plan name |  |
| `billing_interval` | varchar(20) | attribute | Billing frequency: month \| year \| week |  |
| `billing_interval_count` | number(5,0) | attribute | Number of billing intervals between charges, for example 3 with a monthly interval means every three months. |  |
| `amount` | number(12,2) | attribute | Recurring billing amount |  |
| `currency` | varchar(3) | attribute | ISO 4217 currency code |  |
| `trial_days` | number(5,0) | attribute | Free trial length in days (0 = no trial) |  |
| `is_active` | boolean | attribute | Whether plan is available for new subscriptions |  |
| `record_created_at` | timestamp_ntz | attribute | Record creation timestamp in source platform |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Origin platform identifier |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_invoice

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `invoice_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `subscription_key` | varchar | link | FK to SUBSCRIPTIONS.DIM_SUBSCRIPTION Text hash in the composite models; -1 when unknown. |  |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER (via subscription) Text hash in the composite models; -1 when unknown. |  |
| `period_start_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE (billing period start) |  |
| `is_overdue` | expression | calculated | True when DUE_DATE < CURRENT_DATE and STATUS not paid/void |  |
| `is_paid` | expression | calculated | True when STATUS = paid |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `invoice_id` | varchar | business key | Natural key from source platform (deduplication) | must be filled |
| `subscription_id` | varchar | link source | Subscription natural key (denormalised) |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `status` | varchar(30) | attribute | Invoice status: draft \| open \| paid \| uncollectible \| void |  |
| `currency` | varchar(3) | attribute | ISO 4217 currency code |  |
| `amount_due` | number(18,2) | attribute | Total amount due |  |
| `amount_paid` | number(18,2) | attribute | Amount already collected |  |
| `amount_remaining` | number(18,2) | attribute | Outstanding balance |  |
| `subtotal` | number(18,2) | attribute | Subtotal before discounts and tax |  |
| `discount_amount` | number(18,2) | attribute | Total discount applied |  |
| `tax_amount` | number(18,2) | attribute | Tax charged |  |
| `period_start` | timestamp_ntz | attribute | Billing period start | not after period_end |
| `period_end` | timestamp_ntz | attribute | Billing period end | not before period_start |
| `due_date` | date | attribute | Payment due date |  |
| `paid_at` | timestamp_ntz | attribute | Timestamp invoice was paid (NULL if unpaid) |  |
| `voided_at` | timestamp_ntz | attribute | Timestamp invoice was voided (NULL if not voided) |  |
| `attempt_count` | number(5,0) | attribute | Number of payment attempts | zero or more |
| `dunning_status` | varchar(30) | attribute | Dunning state: none \| in_progress \| recovered \| failed |  |
| `record_created_at` | timestamp_ntz | attribute | Invoice creation timestamp in source platform |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(100) | load metadata | Origin platform identifier |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_revenue_retention_monthly

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `revenue_retention_key` |  | derived | Key of the row: one per currency and month. | must be filled |
| `month_start_date_key` |  | derived | TODO: describe |  |
| `opening_mrr` |  | derived | TODO: describe |  |
| `gross_revenue_retention` |  | derived | TODO: describe |  |
| `net_revenue_retention` |  | derived | TODO: describe |  |

## fact_subscription_mrr_movement

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `mrr_movement_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `subscription_key` | varchar | link | FK to SUBSCRIPTIONS.DIM_SUBSCRIPTION (IS_CURRENT at load time) Text hash in the composite models; -1 when unknown. |  |
| `plan_key` | varchar | link | FK to SUBSCRIPTIONS.DIM_SUBSCRIPTION_PLAN (new plan after event) Text hash in the composite models; -1 when unknown. |  |
| `date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE (event date) |  |
| `movement_type` | expression | calculated | MRR movement classification: new \| expansion \| contraction \| churn \| reactivation \| other | one of new, expansion, contraction, churn, reactivation, other |
| `mrr_amount` | expression | calculated | Net MRR change (NEW_MRR - PREVIOUS_MRR; positive=growth, negative=decline) |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `event_id` | varchar(100) | business key | Natural key from source event (deduplication) | must be filled |
| `subscription_id` | varchar(100) | link source | Subscription natural key (denormalised) |  |
| `customer_id` | varchar(100) | attribute | Business identifier of the customer whose monthly recurring revenue moved. |  |
| `event_type` | varchar(50) | attribute | The billing system's event, mapped through the subscription_event_type code set to Started, Changed, Cancelled or Reactivated; other values pass through. |  |
| `event_timestamp` | timestamp_ntz | attribute | Timestamp the subscription event occurred | not in the future |
| `previous_plan_id` | varchar(100) | attribute | Business identifier of the plan before the movement; empty for a new subscription. |  |
| `new_plan_id` | varchar(100) | link source | Business identifier of the subscription plan; used to find `plan_key`. |  |
| `previous_status` | varchar(30) | attribute | Subscription status before the movement. |  |
| `new_status` | varchar(30) | attribute | Subscription status after the movement. |  |
| `previous_mrr` | number(18,2) | attribute | MRR before the event |  |
| `new_mrr` | number(18,2) | attribute | MRR after the event |  |
| `currency` | varchar(3) | attribute | ISO 4217 currency code |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | Origin platform identifier |  |
| `batch_id` | number(38,0) | load metadata | ETL batch identifier |  |

## fact_usage_record

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `usage_record_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `subscription_key` | varchar | link | FK to DIM_SUBSCRIPTION; -1 when unknown. |  |
| `customer_key` | varchar | link | FK to DIM_CUSTOMER; -1 when unknown. |  |
| `usage_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `usage_record_id` | varchar | business key | Business identifier; part of the key of the usage record. | must be filled |
| `subscription_id` | varchar | link source | Business identifier of the subscription; used to find `subscription_key`. |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `usage_date` | date | attribute | TODO: describe |  |
| `metric_name` | varchar(255) | attribute | TODO: describe |  |
| `usage_quantity` | number(18,4) | attribute | TODO: describe |  |
| `unit_price` | number(18,6) | attribute | TODO: describe |  |
| `usage_amount` | number(18,2) | attribute | TODO: describe |  |
| `currency` | varchar(3) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
