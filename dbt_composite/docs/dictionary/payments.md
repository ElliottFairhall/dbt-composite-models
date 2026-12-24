# Payments data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## fact_payment

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `payment_key` | varchar | key | Surrogate key for payment event Text hash in the composite models; -1 when unknown. | must be filled |
| `order_line_key` | varchar | link | Optional FK to FACT_ORDER when payment is line-specific Text hash in the composite models; -1 when unknown. |  |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `location_key` | varchar | link | FK to REFERENCE_DATA.DIM_LOCATION Text hash in the composite models; -1 when unknown. |  |
| `channel_key` | varchar | link | FK to REFERENCE_DATA.DIM_CHANNEL Text hash in the composite models; -1 when unknown. |  |
| `date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `time_key` | integer | time key | FK to REFERENCE_DATA.DIM_TIME |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `order_id` | varchar | business key | Business order identifier | must be filled |
| `transaction_reference` | varchar(100) | attribute | Gateway transaction reference |  |
| `order_line_number` | number(5,0) | link source | Business identifier of the order; used to find `order_line_key`. |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `date_key` | number(8,0) | attribute | FK to REFERENCE_DATA.DIM_DATE |  |
| `time_key` | number(6,0) | attribute | FK to REFERENCE_DATA.DIM_TIME |  |
| `channel_id` | varchar | link source | Business identifier of the channel; used to find `channel_key`. |  |
| `payment_method_code` | varchar(30) | attribute | Payment method code (Cash, Credit, Gift Card, etc.) |  |
| `payment_status` | varchar(20) | attribute | Status (Authorized, Captured, Settled, Voided, Refunded) |  |
| `payment_amount` | number(12,2) | attribute | Amount paid |  |
| `tip_amount` | number(10,2) | attribute | Tip portion |  |
| `fee_amount` | number(10,2) | attribute | Processing fees charged |  |
| `currency_code` | varchar(3) | attribute | ISO 4217 currency code |  |
| `payment_processor` | varchar(50) | attribute | Processor or gateway name |  |
| `is_refund` | boolean | attribute | True when record represents a refund |  |
| `refund_reference` | varchar(100) | attribute | Original payment reference when refund |  |
| `payment_timestamp` | timestamp_ntz | business key | Timestamp payment event occurred | must be filled; not in the future |
| `is_successful` | boolean | attribute | True if payment was successful |  |
| `error_message` | varchar(255) | attribute | Error message if failed |  |
| `processing_fee_amount` | number(10,2) | attribute | Cost of processing the payment |  |
| `net_payment_amount` | number(12,2) | attribute | Payment amount minus processing fees |  |
| `source_system` | varchar(50) | load metadata | Source system name |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Record last update timestamp |  |

## fact_payment_dispute

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `dispute_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `payment_transaction_key` | varchar | link | FK to PAYMENTS.FACT_PAYMENT_TRANSACTION Text hash in the composite models; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `payment_gateway` | varchar | link source | Business identifier of the payment transaction; used to find `payment_transaction_key`. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `dispute_id` | varchar | business key | Gateway Dispute/Chargeback ID | must be filled |
| `payment_transaction_id` | varchar | link source | Business identifier of the payment transaction; used to find `payment_transaction_key`. |  |
| `dispute_date_key` | number(38,0) | attribute | FK to REFERENCE_DATA.DIM_DATE (Dispute Date) |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `dispute_reason_code` | varchar(100) | attribute | Reason code (e.g., 10.4) |  |
| `dispute_reason_description` | varchar(500) | attribute | Description of dispute reason |  |
| `dispute_status` | varchar(50) | attribute | Status (Open, Won, Lost, Under Review) |  |
| `dispute_stage` | varchar(50) | attribute | Stage (Inquiry, Chargeback, Pre-Arbitration) |  |
| `dispute_amount` | number(18,2) | attribute | Amount disputed |  |
| `fee_amount` | number(18,2) | attribute | Chargeback fee |  |
| `net_loss_amount` | number(18,2) | attribute | Total loss if lost (Amount + Fee) |  |
| `evidence_submitted_date` | date | attribute | Date evidence was submitted |  |
| `evidence_due_date` | date | attribute | Deadline for evidence |  |
| `resolution_date` | date | attribute | Date dispute was resolved |  |
| `win_probability` | number(5,2) | attribute | Estimated probability of winning (0-100) |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source system (payment processor) |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_payment_transaction

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `payment_transaction_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY Text hash in the composite models; -1 when unknown. |  |
| `payment_method_key` | varchar | link | FK to REFERENCE_DATA.DIM_PAYMENT_METHOD Text hash in the composite models; -1 when unknown. |  |
| `transaction_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `transaction_time_key` | integer | time key | FK to REFERENCE_DATA.DIM_TIME |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `transaction_id` | varchar | business key | Payment gateway transaction ID | must be filled |
| `parent_transaction_id` | varchar | attribute | Parent transaction ID (for refunds/captures) |  |
| `transaction_timestamp` | timestamp_ntz | attribute | Transaction timestamp | not in the future |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `order_id` | varchar | attribute | Associated order ID (links to FACT_ORDER) |  |
| `payment_gateway` | varchar(100) | business key | Payment processor or gateway | must be filled |
| `gateway_transaction_id` | varchar | attribute | Gateway-specific transaction ID |  |
| `gateway_reference_id` | varchar | attribute | Gateway reference/merchant ID |  |
| `transaction_type` | varchar(50) | attribute | Transaction type (Authorisation, Sale, Capture, Refund, Void) |  |
| `is_authorization` | boolean | attribute | True if authorisation (hold) |  |
| `is_capture` | boolean | attribute | True if capture (settlement) |  |
| `is_sale` | boolean | attribute | True if direct sale (auth + capture) |  |
| `is_refund` | boolean | attribute | True if refund |  |
| `is_void` | boolean | attribute | True if void/cancellation |  |
| `transaction_amount` | number(18,2) | attribute | Transaction amount |  |
| `currency_code` | varchar(3) | attribute | ISO 4217 currency code |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `amount_reporting_currency` | number(18,2) | attribute | Amount in USD (converted) |  |
| `payment_method_id` | varchar | link source | Business identifier of the payment method; used to find `payment_method_key`. |  |
| `gateway_fee` | number(18,2) | attribute | Payment gateway fee |  |
| `network_fee` | number(18,2) | attribute | Card network fee (Visa, Mastercard) |  |
| `total_fees` | number(18,2) | attribute | Total fees |  |
| `net_amount` | number(18,2) | attribute | Net amount after fees |  |
| `payment_method` | varchar(50) | attribute | Payment method type (Credit Card, Debit Card, PayPal, Apple Pay, Google Pay, Bank Transfer, Gift Card, Cryptocurrency) |  |
| `card_brand` | varchar(50) | attribute | Card brand (Visa, Mastercard, Amex, Discover) |  |
| `card_last_4` | varchar(4) | attribute | Last 4 digits of card |  |
| `card_exp_month` | number(2,0) | attribute | Card expiration month |  |
| `card_exp_year` | number(4,0) | attribute | Card expiration year |  |
| `card_type` | varchar(20) | attribute | Card type (Credit, Debit, Prepaid) |  |
| `card_funding` | varchar(20) | attribute | Card funding type (Credit, Debit) |  |
| `card_country` | varchar(3) | attribute | Card issuing country (ISO 3166-1 alpha-3) |  |
| `wallet_type` | varchar(50) | attribute | Digital wallet type (Apple Pay, Google Pay, Samsung Pay) |  |
| `status` | varchar(50) | attribute | Transaction status (Success, Pending, Failed, Declined, Voided, Refunded) |  |
| `is_success` | boolean | attribute | True if transaction successful |  |
| `is_pending` | boolean | attribute | True if transaction pending |  |
| `is_failed` | boolean | attribute | True if transaction failed |  |
| `is_declined` | boolean | attribute | True if declined by processor |  |
| `failure_code` | varchar(50) | attribute | Failure/decline code |  |
| `failure_message` | varchar(500) | attribute | Failure/decline message |  |
| `decline_reason` | varchar(255) | attribute | Reason for decline (Insufficient Funds, Invalid Card, Do Not Honor) |  |
| `authorization_code` | varchar(50) | attribute | Authorisation code from gateway |  |
| `avs_result_code` | varchar(10) | attribute | Address Verification System result |  |
| `cvv_result_code` | varchar(10) | attribute | CVV verification result |  |
| `risk_level` | varchar(20) | attribute | Risk level (Low, Medium, High) |  |
| `risk_score` | number(5,2) | attribute | Risk score (0-100) |  |
| `is_3d_secure` | boolean | attribute | True if 3D Secure authenticated |  |
| `fraud_score` | number(5,2) | attribute | Fraud score from gateway |  |
| `is_fraudulent` | boolean | attribute | True if marked as fraudulent |  |
| `is_disputed` | boolean | attribute | True if transaction disputed (chargeback) |  |
| `dispute_date` | date | attribute | Dispute/chargeback date |  |
| `dispute_reason` | varchar(255) | attribute | Dispute reason |  |
| `dispute_status` | varchar(50) | attribute | Dispute status (Won, Lost, Pending) |  |
| `settlement_date` | date | attribute | Settlement/payout date |  |
| `settlement_batch_id` | varchar | attribute | Settlement batch ID |  |
| `days_to_settlement` | number(5,0) | attribute | Days from transaction to settlement |  |
| `customer_email` | varchar(255) | attribute | Customer email |  |
| `billing_country` | varchar(100) | attribute | Billing country |  |
| `billing_zip` | varchar(50) | attribute | Billing ZIP/postal code |  |
| `ip_address` | varchar(50) | attribute | Customer IP address |  |
| `ip_country` | varchar(100) | attribute | IP country (for fraud detection) |  |
| `is_reconciled` | boolean | attribute | True if reconciled with bank statement |  |
| `reconciliation_date` | date | attribute | Reconciliation date |  |
| `bank_reference` | varchar(255) | attribute | Bank reference number |  |
| `refund_reason` | varchar(255) | attribute | Refund reason |  |
| `refund_initiated_by` | varchar(100) | attribute | Who initiated refund (Customer, Merchant, Gateway) |  |
| `original_transaction_id` | varchar | attribute | Original transaction ID being refunded |  |
| `is_partial_refund` | boolean | attribute | True if partial refund |  |
| `is_recurring` | boolean | attribute | True if recurring/subscription payment |  |
| `subscription_id` | varchar | attribute | Subscription ID |  |
| `recurring_cycle` | varchar(50) | attribute | Recurring cycle (Monthly, Annual) |  |
| `installment_plan_id` | varchar | attribute | BNPL Installment Plan ID |  |
| `installment_number` | number(3,0) | attribute | Installment number (e.g., 1 of 4) |  |
| `is_bnpl` | boolean | attribute | True if Buy Now Pay Later transaction |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `source_system` | varchar(50) | load metadata | Source payment system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_payout

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `payout_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY; -1 when unknown. |  |
| `payout_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `payout_id` | varchar | business key | Business identifier; part of the key of the payout. | must be filled |
| `payment_gateway` | varchar(100) | attribute | TODO: describe |  |
| `settlement_batch_id` | varchar | attribute | TODO: describe |  |
| `bank_transaction_id` | varchar | attribute | TODO: describe |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `payout_date` | date | attribute | TODO: describe |  |
| `gross_amount` | number(18,2) | attribute | TODO: describe |  |
| `fee_amount` | number(18,2) | attribute | TODO: describe |  |
| `refund_amount` | number(18,2) | attribute | TODO: describe |  |
| `net_amount` | number(18,2) | attribute | TODO: describe |  |
| `payout_status` | varchar(50) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
