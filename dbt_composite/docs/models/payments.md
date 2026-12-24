# Payments models

Last updated: 2026-12-23 · commit 879f6d199

4 models. Back to the [index](index.md).

### fact_payment

Payment fact capturing tender activity, refunds, and processor details per order. dbt composite model: Fact; key payment_key is a hash of the grain (order_id, payment_timestamp); feed INTEGRATED_DB.PAYMENTS.stg_fact_payment.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PAYMENTS.stg_fact_payment` |
| Key | `payment_key`, a hash of the grain |
| Grain | `order_id`, `payment_timestamp` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_revenue_daily` |
| Joins to | `dim_channel`, `dim_customer`, `dim_location`, `fact_order` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `order_line_key` | `fact_order` | order_id, order_line_number | a fact, key built from its grain; domain `orders` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `channel_key` | `dim_channel` | channel_id | domain `reference_data` |

Derived columns: `date_key`, `time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `payment_key`, `order_id`, `payment_timestamp`; not in the future: `payment_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `payment_key` | derived | added by the model |
| `order_line_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `channel_key` | derived | added by the model |
| `date_key` | derived | added by the model |
| `time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `order_id` | varchar | business key |
| `transaction_reference` | varchar(100) |  |
| `order_line_number` | number(5,0) |  |
| `customer_id` | varchar |  |
| `location_id` | varchar |  |
| `date_key` | number(8,0) |  |
| `time_key` | number(6,0) |  |
| `channel_id` | varchar |  |
| `payment_method_code` | varchar(30) |  |
| `payment_status` | varchar(20) |  |
| `payment_amount` | number(12,2) |  |
| `tip_amount` | number(10,2) |  |
| `fee_amount` | number(10,2) |  |
| `currency_code` | varchar(3) |  |
| `payment_processor` | varchar(50) |  |
| `is_refund` | boolean |  |
| `refund_reference` | varchar(100) |  |
| `payment_timestamp` | timestamp_ntz | business key |
| `is_successful` | boolean |  |
| `error_message` | varchar(255) |  |
| `processing_fee_amount` | number(10,2) |  |
| `net_payment_amount` | number(12,2) |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |

</details>

### fact_payment_dispute

Payment dispute and chargeback fact table. Tracks lifecycle of disputes from the payment processor, including financial impact and resolution status. dbt composite model: Fact; key dispute_key is a hash of the grain (dispute_id); feed INTEGRATED_DB.PAYMENTS.stg_fact_payment_dispute.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PAYMENTS.stg_fact_payment_dispute` |
| Key | `dispute_key`, a hash of the grain |
| Grain | `dispute_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_chargeback_summary`, `dt_payment_gateway_metrics` |
| Joins to | `dim_currency`, `fact_payment_transaction` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `payment_transaction_key` | `fact_payment_transaction` | payment_transaction_id, payment_gateway | a fact, key built from its grain; domain `payments` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `dispute_key`, `dispute_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `dispute_key` | derived | added by the model |
| `payment_transaction_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `payment_gateway` | varchar |  |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `dispute_id` | varchar | business key |
| `payment_transaction_id` | varchar |  |
| `dispute_date_key` | number(38,0) |  |
| `currency_id` | varchar |  |
| `dispute_reason_code` | varchar(100) |  |
| `dispute_reason_description` | varchar(500) |  |
| `dispute_status` | varchar(50) |  |
| `dispute_stage` | varchar(50) |  |
| `dispute_amount` | number(18,2) |  |
| `fee_amount` | number(18,2) |  |
| `net_loss_amount` | number(18,2) |  |
| `evidence_submitted_date` | date |  |
| `evidence_due_date` | date |  |
| `resolution_date` | date |  |
| `win_probability` | number(5,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_payment_transaction

Payment transaction fact at transaction grain from payment processors and gateways. Tracks authorisations, captures, sales, refunds, and voids with detailed payment method, fee, fraud, and settlement information. Links to ORDERS.FACT_ORDER via ORDER_ID for revenue reconciliation. Enables payment analytics, fraud detection, chargeback analysis, and gateway fee optimisation. dbt composite model: Fact; key payment_transaction_key is a hash of the grain (transaction_id, payment_gateway); feed INTEGRATED_DB.PAYMENTS.stg_fact_payment_transaction.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PAYMENTS.stg_fact_payment_transaction` |
| Key | `payment_transaction_key`, a hash of the grain |
| Grain | `transaction_id`, `payment_gateway` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_chargeback_summary`, `dt_payment_gateway_daily`, `dt_payment_gateway_metrics`, `dt_payout_reconciliation`, `dt_saas_metrics_daily` |
| Joined from | `fact_payment_dispute` |
| Joins to | `dim_currency`, `dim_customer`, `dim_payment_method` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |
| `payment_method_key` | `dim_payment_method` | payment_method_id | domain `reference_data` |

Derived columns: `transaction_date_key`, `transaction_time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `payment_transaction_key`, `transaction_id`, `payment_gateway`; not in the future: `transaction_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `payment_transaction_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `payment_method_key` | derived | added by the model |
| `transaction_date_key` | derived | added by the model |
| `transaction_time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `transaction_id` | varchar | business key |
| `parent_transaction_id` | varchar |  |
| `transaction_timestamp` | timestamp_ntz |  |
| `customer_id` | varchar |  |
| `order_id` | varchar |  |
| `payment_gateway` | varchar(100) | business key |
| `gateway_transaction_id` | varchar |  |
| `gateway_reference_id` | varchar |  |
| `transaction_type` | varchar(50) |  |
| `is_authorization` | boolean |  |
| `is_capture` | boolean |  |
| `is_sale` | boolean |  |
| `is_refund` | boolean |  |
| `is_void` | boolean |  |
| `transaction_amount` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `currency_id` | varchar |  |
| `amount_reporting_currency` | number(18,2) |  |
| `payment_method_id` | varchar |  |
| `gateway_fee` | number(18,2) |  |
| `network_fee` | number(18,2) |  |
| `total_fees` | number(18,2) |  |
| `net_amount` | number(18,2) |  |
| `payment_method` | varchar(50) |  |
| `card_brand` | varchar(50) |  |
| `card_last_4` | varchar(4) |  |
| `card_exp_month` | number(2,0) |  |
| `card_exp_year` | number(4,0) |  |
| `card_type` | varchar(20) |  |
| `card_funding` | varchar(20) |  |
| `card_country` | varchar(3) |  |
| `wallet_type` | varchar(50) |  |
| `status` | varchar(50) |  |
| `is_success` | boolean |  |
| `is_pending` | boolean |  |
| `is_failed` | boolean |  |
| `is_declined` | boolean |  |
| `failure_code` | varchar(50) |  |
| `failure_message` | varchar(500) |  |
| `decline_reason` | varchar(255) |  |
| `authorization_code` | varchar(50) |  |
| `avs_result_code` | varchar(10) |  |
| `cvv_result_code` | varchar(10) |  |
| `risk_level` | varchar(20) |  |
| `risk_score` | number(5,2) |  |
| `is_3d_secure` | boolean |  |
| `fraud_score` | number(5,2) |  |
| `is_fraudulent` | boolean |  |
| `is_disputed` | boolean |  |
| `dispute_date` | date |  |
| `dispute_reason` | varchar(255) |  |
| `dispute_status` | varchar(50) |  |
| `settlement_date` | date |  |
| `settlement_batch_id` | varchar |  |
| `days_to_settlement` | number(5,0) |  |
| `customer_email` | varchar(255) |  |
| `billing_country` | varchar(100) |  |
| `billing_zip` | varchar(50) |  |
| `ip_address` | varchar(50) |  |
| `ip_country` | varchar(100) |  |
| `is_reconciled` | boolean |  |
| `reconciliation_date` | date |  |
| `bank_reference` | varchar(255) |  |
| `refund_reason` | varchar(255) |  |
| `refund_initiated_by` | varchar(100) |  |
| `original_transaction_id` | varchar |  |
| `is_partial_refund` | boolean |  |
| `is_recurring` | boolean |  |
| `subscription_id` | varchar |  |
| `recurring_cycle` | varchar(50) |  |
| `installment_plan_id` | varchar |  |
| `installment_number` | number(3,0) |  |
| `is_bnpl` | boolean |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_payout

One row per amount a payment gateway paid out to the bank, with the fees it kept.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PAYMENTS.stg_fact_payout` |
| Key | `payout_key`, a hash of the grain |
| Grain | `payout_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_payout_reconciliation` |
| Joins to | `dim_currency` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `payout_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `payout_key`, `payout_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `payout_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `payout_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `payout_id` | varchar | business key |
| `payment_gateway` | varchar(100) |  |
| `settlement_batch_id` | varchar |  |
| `bank_transaction_id` | varchar |  |
| `currency_id` | varchar |  |
| `payout_date` | date |  |
| `gross_amount` | number(18,2) |  |
| `fee_amount` | number(18,2) |  |
| `refund_amount` | number(18,2) |  |
| `net_amount` | number(18,2) |  |
| `payout_status` | varchar(50) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>
