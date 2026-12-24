# Payments source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## fact_payment

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `payment_key` | varchar | derived | md5 of the grain (order_id, payment_timestamp); empty parts allowed. | PAYMENT_KEY | was a number; now a text hash |
| `order_line_key` | varchar | derived | Hash of feed order_id, order_line_number matches `fact_order.order_line_key`; -1 when it has not arrived. | ORDER_LINE_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `channel_key` | varchar | derived | Hash of feed channel_id matches `dim_channel.channel_key`; -1 when it has not arrived. | CHANNEL_KEY | was a number; now a text hash |
| `date_key` | integer | derived | YYYYMMDD of feed payment_timestamp. | DATE_KEY | type was number(8,0) |
| `time_key` | integer | derived | HHMMSS of feed payment_timestamp. | TIME_KEY | type was number(6,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_payment.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_payment.is_deleted | Passed through from the latest row. |  | new |
| `order_id` | varchar | stg_fact_payment.order_id | Passed through from the latest row. | ORDER_ID | type was varchar(50) |
| `transaction_reference` | varchar(100) | stg_fact_payment.transaction_reference | Passed through from the latest row. | TRANSACTION_REFERENCE | same |
| `order_line_number` | number(5,0) | stg_fact_payment.order_line_number | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_payment.customer_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_payment.location_id | Passed through from the latest row. |  | new |
| `date_key` | number(8,0) | stg_fact_payment.date_key | Passed through from the latest row. | DATE_KEY | same |
| `time_key` | number(6,0) | stg_fact_payment.time_key | Passed through from the latest row. | TIME_KEY | same |
| `channel_id` | varchar | stg_fact_payment.channel_id | Passed through from the latest row. |  | new |
| `payment_method_code` | varchar(30) | stg_fact_payment.payment_method_code | Passed through from the latest row. | PAYMENT_METHOD_CODE | same |
| `payment_status` | varchar(20) | stg_fact_payment.payment_status | Passed through from the latest row. | PAYMENT_STATUS | same |
| `payment_amount` | number(12,2) | stg_fact_payment.payment_amount | Passed through from the latest row. | PAYMENT_AMOUNT | same |
| `tip_amount` | number(10,2) | stg_fact_payment.tip_amount | Passed through from the latest row. | TIP_AMOUNT | same |
| `fee_amount` | number(10,2) | stg_fact_payment.fee_amount | Passed through from the latest row. | FEE_AMOUNT | same |
| `currency_code` | varchar(3) | stg_fact_payment.currency_code | Passed through from the latest row. | CURRENCY_CODE | same |
| `payment_processor` | varchar(50) | stg_fact_payment.payment_processor | Passed through from the latest row. | PAYMENT_PROCESSOR | same |
| `is_refund` | boolean | stg_fact_payment.is_refund | Passed through from the latest row. | IS_REFUND | same |
| `refund_reference` | varchar(100) | stg_fact_payment.refund_reference | Passed through from the latest row. | REFUND_REFERENCE | same |
| `payment_timestamp` | timestamp_ntz | stg_fact_payment.payment_timestamp | Passed through from the latest row. | PAYMENT_TIMESTAMP | same |
| `is_successful` | boolean | stg_fact_payment.is_successful | Passed through from the latest row. | IS_SUCCESSFUL | same |
| `error_message` | varchar(255) | stg_fact_payment.error_message | Passed through from the latest row. | ERROR_MESSAGE | same |
| `processing_fee_amount` | number(10,2) | stg_fact_payment.processing_fee_amount | Passed through from the latest row. | PROCESSING_FEE_AMOUNT | same |
| `net_payment_amount` | number(12,2) | stg_fact_payment.net_payment_amount | Passed through from the latest row. | NET_PAYMENT_AMOUNT | same |
| `source_system` | varchar(50) | stg_fact_payment.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_payment.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
| `record_created_timestamp` | timestamp_ntz | stg_fact_payment.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_payment.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |

## fact_payment_dispute

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `dispute_key` | varchar | derived | md5 of the grain (dispute_id); empty parts allowed. | DISPUTE_KEY | was a number; now a text hash |
| `payment_transaction_key` | varchar | derived | Hash of feed payment_transaction_id, payment_gateway matches `fact_payment_transaction.payment_transaction_key`; -1 when it has not arrived. | PAYMENT_TRANSACTION_KEY | was a number; now a text hash |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. | CURRENCY_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `payment_gateway` | varchar | stg_fact_payment_dispute.payment_gateway | Passed through from the latest row. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_payment_dispute.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_payment_dispute.is_deleted | Passed through from the latest row. |  | new |
| `dispute_id` | varchar | stg_fact_payment_dispute.dispute_id | Passed through from the latest row. | DISPUTE_ID | type was varchar(255) |
| `payment_transaction_id` | varchar | stg_fact_payment_dispute.payment_transaction_id | Passed through from the latest row. |  | new |
| `dispute_date_key` | number(38,0) | stg_fact_payment_dispute.dispute_date_key | Passed through from the latest row. | DISPUTE_DATE_KEY | same |
| `currency_id` | varchar | stg_fact_payment_dispute.currency_id | Passed through from the latest row. |  | new |
| `dispute_reason_code` | varchar(100) | stg_fact_payment_dispute.dispute_reason_code | Passed through from the latest row. | DISPUTE_REASON_CODE | same |
| `dispute_reason_description` | varchar(500) | stg_fact_payment_dispute.dispute_reason_description | Passed through from the latest row. | DISPUTE_REASON_DESCRIPTION | same |
| `dispute_status` | varchar(50) | stg_fact_payment_dispute.dispute_status | Passed through from the latest row. | DISPUTE_STATUS | same |
| `dispute_stage` | varchar(50) | stg_fact_payment_dispute.dispute_stage | Passed through from the latest row. | DISPUTE_STAGE | same |
| `dispute_amount` | number(18,2) | stg_fact_payment_dispute.dispute_amount | Passed through from the latest row. | DISPUTE_AMOUNT | same |
| `fee_amount` | number(18,2) | stg_fact_payment_dispute.fee_amount | Passed through from the latest row. | FEE_AMOUNT | same |
| `net_loss_amount` | number(18,2) | stg_fact_payment_dispute.net_loss_amount | Passed through from the latest row. | NET_LOSS_AMOUNT | same |
| `evidence_submitted_date` | date | stg_fact_payment_dispute.evidence_submitted_date | Passed through from the latest row. | EVIDENCE_SUBMITTED_DATE | same |
| `evidence_due_date` | date | stg_fact_payment_dispute.evidence_due_date | Passed through from the latest row. | EVIDENCE_DUE_DATE | same |
| `resolution_date` | date | stg_fact_payment_dispute.resolution_date | Passed through from the latest row. | RESOLUTION_DATE | same |
| `win_probability` | number(5,2) | stg_fact_payment_dispute.win_probability | Passed through from the latest row. | WIN_PROBABILITY | same |
| `record_created_timestamp` | timestamp_ntz | stg_fact_payment_dispute.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_payment_dispute.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_payment_dispute.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_payment_dispute.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_payment_transaction

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `payment_transaction_key` | varchar | derived | md5 of the grain (transaction_id, payment_gateway); empty parts allowed. | PAYMENT_TRANSACTION_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. | CURRENCY_KEY | was a number; now a text hash |
| `payment_method_key` | varchar | derived | Hash of feed payment_method_id matches `dim_payment_method.payment_method_key`; -1 when it has not arrived. | PAYMENT_METHOD_KEY | was a number; now a text hash |
| `transaction_date_key` | integer | derived | YYYYMMDD of feed transaction_timestamp. | TRANSACTION_DATE_KEY | type was number(8,0) |
| `transaction_time_key` | integer | derived | HHMMSS of feed transaction_timestamp. | TRANSACTION_TIME_KEY | type was number(6,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_payment_transaction.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_payment_transaction.is_deleted | Passed through from the latest row. |  | new |
| `transaction_id` | varchar | stg_fact_payment_transaction.transaction_id | Passed through from the latest row. | TRANSACTION_ID | type was varchar(255) |
| `parent_transaction_id` | varchar | stg_fact_payment_transaction.parent_transaction_id | Passed through from the latest row. | PARENT_TRANSACTION_ID | type was varchar(255) |
| `transaction_timestamp` | timestamp_ntz | stg_fact_payment_transaction.transaction_timestamp | Passed through from the latest row. | TRANSACTION_TIMESTAMP | same |
| `customer_id` | varchar | stg_fact_payment_transaction.customer_id | Passed through from the latest row. |  | new |
| `order_id` | varchar | stg_fact_payment_transaction.order_id | Passed through from the latest row. | ORDER_ID | type was varchar(255) |
| `payment_gateway` | varchar(100) | stg_fact_payment_transaction.payment_gateway | Passed through from the latest row. | PAYMENT_GATEWAY | same |
| `gateway_transaction_id` | varchar | stg_fact_payment_transaction.gateway_transaction_id | Passed through from the latest row. | GATEWAY_TRANSACTION_ID | type was varchar(255) |
| `gateway_reference_id` | varchar | stg_fact_payment_transaction.gateway_reference_id | Passed through from the latest row. | GATEWAY_REFERENCE_ID | type was varchar(255) |
| `transaction_type` | varchar(50) | stg_fact_payment_transaction.transaction_type | Passed through from the latest row. | TRANSACTION_TYPE | same |
| `is_authorization` | boolean | stg_fact_payment_transaction.is_authorization | Passed through from the latest row. | IS_AUTHORIZATION | same |
| `is_capture` | boolean | stg_fact_payment_transaction.is_capture | Passed through from the latest row. | IS_CAPTURE | same |
| `is_sale` | boolean | stg_fact_payment_transaction.is_sale | Passed through from the latest row. | IS_SALE | same |
| `is_refund` | boolean | stg_fact_payment_transaction.is_refund | Passed through from the latest row. | IS_REFUND | same |
| `is_void` | boolean | stg_fact_payment_transaction.is_void | Passed through from the latest row. | IS_VOID | same |
| `transaction_amount` | number(18,2) | stg_fact_payment_transaction.transaction_amount | Passed through from the latest row. | TRANSACTION_AMOUNT | same |
| `currency_code` | varchar(3) | stg_fact_payment_transaction.currency_code | Passed through from the latest row. | CURRENCY_CODE | same |
| `currency_id` | varchar | stg_fact_payment_transaction.currency_id | Passed through from the latest row. |  | new |
| `amount_reporting_currency` | number(18,2) | stg_fact_payment_transaction.amount_reporting_currency | Passed through from the latest row. |  | new |
| `payment_method_id` | varchar | stg_fact_payment_transaction.payment_method_id | Passed through from the latest row. |  | new |
| `gateway_fee` | number(18,2) | stg_fact_payment_transaction.gateway_fee | Passed through from the latest row. | GATEWAY_FEE | same |
| `network_fee` | number(18,2) | stg_fact_payment_transaction.network_fee | Passed through from the latest row. | NETWORK_FEE | same |
| `total_fees` | number(18,2) | stg_fact_payment_transaction.total_fees | Passed through from the latest row. | TOTAL_FEES | same |
| `net_amount` | number(18,2) | stg_fact_payment_transaction.net_amount | Passed through from the latest row. | NET_AMOUNT | same |
| `payment_method` | varchar(50) | stg_fact_payment_transaction.payment_method | Passed through from the latest row. | PAYMENT_METHOD | same |
| `card_brand` | varchar(50) | stg_fact_payment_transaction.card_brand | Passed through from the latest row. | CARD_BRAND | same |
| `card_last_4` | varchar(4) | stg_fact_payment_transaction.card_last_4 | Passed through from the latest row. | CARD_LAST_4 | same |
| `card_exp_month` | number(2,0) | stg_fact_payment_transaction.card_exp_month | Passed through from the latest row. | CARD_EXP_MONTH | same |
| `card_exp_year` | number(4,0) | stg_fact_payment_transaction.card_exp_year | Passed through from the latest row. | CARD_EXP_YEAR | same |
| `card_type` | varchar(20) | stg_fact_payment_transaction.card_type | Passed through from the latest row. | CARD_TYPE | same |
| `card_funding` | varchar(20) | stg_fact_payment_transaction.card_funding | Passed through from the latest row. | CARD_FUNDING | same |
| `card_country` | varchar(3) | stg_fact_payment_transaction.card_country | Passed through from the latest row. | CARD_COUNTRY | same |
| `wallet_type` | varchar(50) | stg_fact_payment_transaction.wallet_type | Passed through from the latest row. | WALLET_TYPE | same |
| `status` | varchar(50) | stg_fact_payment_transaction.status | Passed through from the latest row. | STATUS | same |
| `is_success` | boolean | stg_fact_payment_transaction.is_success | Passed through from the latest row. | IS_SUCCESS | same |
| `is_pending` | boolean | stg_fact_payment_transaction.is_pending | Passed through from the latest row. | IS_PENDING | same |
| `is_failed` | boolean | stg_fact_payment_transaction.is_failed | Passed through from the latest row. | IS_FAILED | same |
| `is_declined` | boolean | stg_fact_payment_transaction.is_declined | Passed through from the latest row. | IS_DECLINED | same |
| `failure_code` | varchar(50) | stg_fact_payment_transaction.failure_code | Passed through from the latest row. | FAILURE_CODE | same |
| `failure_message` | varchar(500) | stg_fact_payment_transaction.failure_message | Passed through from the latest row. | FAILURE_MESSAGE | same |
| `decline_reason` | varchar(255) | stg_fact_payment_transaction.decline_reason | Passed through from the latest row. | DECLINE_REASON | same |
| `authorization_code` | varchar(50) | stg_fact_payment_transaction.authorization_code | Passed through from the latest row. | AUTHORIZATION_CODE | same |
| `avs_result_code` | varchar(10) | stg_fact_payment_transaction.avs_result_code | Passed through from the latest row. | AVS_RESULT_CODE | same |
| `cvv_result_code` | varchar(10) | stg_fact_payment_transaction.cvv_result_code | Passed through from the latest row. | CVV_RESULT_CODE | same |
| `risk_level` | varchar(20) | stg_fact_payment_transaction.risk_level | Passed through from the latest row. | RISK_LEVEL | same |
| `risk_score` | number(5,2) | stg_fact_payment_transaction.risk_score | Passed through from the latest row. | RISK_SCORE | same |
| `is_3d_secure` | boolean | stg_fact_payment_transaction.is_3d_secure | Passed through from the latest row. | IS_3D_SECURE | same |
| `fraud_score` | number(5,2) | stg_fact_payment_transaction.fraud_score | Passed through from the latest row. | FRAUD_SCORE | same |
| `is_fraudulent` | boolean | stg_fact_payment_transaction.is_fraudulent | Passed through from the latest row. | IS_FRAUDULENT | same |
| `is_disputed` | boolean | stg_fact_payment_transaction.is_disputed | Passed through from the latest row. | IS_DISPUTED | same |
| `dispute_date` | date | stg_fact_payment_transaction.dispute_date | Passed through from the latest row. | DISPUTE_DATE | same |
| `dispute_reason` | varchar(255) | stg_fact_payment_transaction.dispute_reason | Passed through from the latest row. | DISPUTE_REASON | same |
| `dispute_status` | varchar(50) | stg_fact_payment_transaction.dispute_status | Passed through from the latest row. | DISPUTE_STATUS | same |
| `settlement_date` | date | stg_fact_payment_transaction.settlement_date | Passed through from the latest row. | SETTLEMENT_DATE | same |
| `settlement_batch_id` | varchar | stg_fact_payment_transaction.settlement_batch_id | Passed through from the latest row. | SETTLEMENT_BATCH_ID | type was varchar(255) |
| `days_to_settlement` | number(5,0) | stg_fact_payment_transaction.days_to_settlement | Passed through from the latest row. | DAYS_TO_SETTLEMENT | same |
| `customer_email` | varchar(255) | stg_fact_payment_transaction.customer_email | Passed through from the latest row. | CUSTOMER_EMAIL | same |
| `billing_country` | varchar(100) | stg_fact_payment_transaction.billing_country | Passed through from the latest row. | BILLING_COUNTRY | same |
| `billing_zip` | varchar(50) | stg_fact_payment_transaction.billing_zip | Passed through from the latest row. | BILLING_ZIP | same |
| `ip_address` | varchar(50) | stg_fact_payment_transaction.ip_address | Passed through from the latest row. | IP_ADDRESS | same |
| `ip_country` | varchar(100) | stg_fact_payment_transaction.ip_country | Passed through from the latest row. | IP_COUNTRY | same |
| `is_reconciled` | boolean | stg_fact_payment_transaction.is_reconciled | Passed through from the latest row. | IS_RECONCILED | same |
| `reconciliation_date` | date | stg_fact_payment_transaction.reconciliation_date | Passed through from the latest row. | RECONCILIATION_DATE | same |
| `bank_reference` | varchar(255) | stg_fact_payment_transaction.bank_reference | Passed through from the latest row. | BANK_REFERENCE | same |
| `refund_reason` | varchar(255) | stg_fact_payment_transaction.refund_reason | Passed through from the latest row. | REFUND_REASON | same |
| `refund_initiated_by` | varchar(100) | stg_fact_payment_transaction.refund_initiated_by | Passed through from the latest row. | REFUND_INITIATED_BY | same |
| `original_transaction_id` | varchar | stg_fact_payment_transaction.original_transaction_id | Passed through from the latest row. | ORIGINAL_TRANSACTION_ID | type was varchar(255) |
| `is_partial_refund` | boolean | stg_fact_payment_transaction.is_partial_refund | Passed through from the latest row. | IS_PARTIAL_REFUND | same |
| `is_recurring` | boolean | stg_fact_payment_transaction.is_recurring | Passed through from the latest row. | IS_RECURRING | same |
| `subscription_id` | varchar | stg_fact_payment_transaction.subscription_id | Passed through from the latest row. | SUBSCRIPTION_ID | type was varchar(255) |
| `recurring_cycle` | varchar(50) | stg_fact_payment_transaction.recurring_cycle | Passed through from the latest row. | RECURRING_CYCLE | same |
| `installment_plan_id` | varchar | stg_fact_payment_transaction.installment_plan_id | Passed through from the latest row. | INSTALLMENT_PLAN_ID | type was varchar(255) |
| `installment_number` | number(3,0) | stg_fact_payment_transaction.installment_number | Passed through from the latest row. | INSTALLMENT_NUMBER | same |
| `is_bnpl` | boolean | stg_fact_payment_transaction.is_bnpl | Passed through from the latest row. | IS_BNPL | same |
| `loaded_timestamp` | timestamp_ntz | stg_fact_payment_transaction.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_payment_transaction.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_payment_transaction.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_payout

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `payout_key` | varchar | derived | md5 of the grain (payout_id); empty parts allowed. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `payout_date_key` | integer | derived | YYYYMMDD of feed payout_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_payout.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_payout.is_deleted | Passed through from the latest row. |  | new |
| `payout_id` | varchar | stg_fact_payout.payout_id | Passed through from the latest row. |  | new |
| `payment_gateway` | varchar(100) | stg_fact_payout.payment_gateway | Passed through from the latest row. |  | new |
| `settlement_batch_id` | varchar | stg_fact_payout.settlement_batch_id | Passed through from the latest row. |  | new |
| `bank_transaction_id` | varchar | stg_fact_payout.bank_transaction_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_payout.currency_id | Passed through from the latest row. |  | new |
| `payout_date` | date | stg_fact_payout.payout_date | Passed through from the latest row. |  | new |
| `gross_amount` | number(18,2) | stg_fact_payout.gross_amount | Passed through from the latest row. |  | new |
| `fee_amount` | number(18,2) | stg_fact_payout.fee_amount | Passed through from the latest row. |  | new |
| `refund_amount` | number(18,2) | stg_fact_payout.refund_amount | Passed through from the latest row. |  | new |
| `net_amount` | number(18,2) | stg_fact_payout.net_amount | Passed through from the latest row. |  | new |
| `payout_status` | varchar(50) | stg_fact_payout.payout_status | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_payout.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_payout.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_payout.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_payout.batch_id | Passed through from the latest row. |  | staging only |
