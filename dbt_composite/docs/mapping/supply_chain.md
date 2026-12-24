# Supply chain source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## fact_demand_forecast

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `demand_forecast_key` | varchar | derived | md5 of the grain (demand_forecast_id); empty parts allowed. |  | new |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. |  | new |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. |  | new |
| `period_start_date_key` | integer | derived | YYYYMMDD of feed period_start_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_demand_forecast.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_demand_forecast.is_deleted | Passed through from the latest row. |  | new |
| `demand_forecast_id` | varchar | stg_fact_demand_forecast.demand_forecast_id | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_demand_forecast.product_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_demand_forecast.location_id | Passed through from the latest row. |  | new |
| `period_start_date` | date | stg_fact_demand_forecast.period_start_date | Passed through from the latest row. |  | new |
| `created_date` | date | stg_fact_demand_forecast.created_date | Passed through from the latest row. |  | new |
| `forecast_version` | varchar(50) | stg_fact_demand_forecast.forecast_version | Passed through from the latest row. |  | new |
| `forecast_quantity` | number(18,4) | stg_fact_demand_forecast.forecast_quantity | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_demand_forecast.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_demand_forecast.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_demand_forecast.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_demand_forecast.batch_id | Passed through from the latest row. |  | staging only |

## fact_inventory_balance_monthly

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `inventory_balance_key` |  | model SQL | See the model SQL. |  | new |
| `month_start_date_key` |  | model SQL | See the model SQL. |  | new |
| `opening_quantity` |  | model SQL | See the model SQL. |  | new |
| `opening_value` |  | model SQL | See the model SQL. |  | new |
| `average_unit_cost` |  | model SQL | See the model SQL. |  | new |
| `stock_turn_in_month` |  | model SQL | See the model SQL. |  | new |

## fact_inventory_transaction

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `inventory_transaction_key` | varchar | derived | md5 of the grain (transaction_id, line_number); empty parts allowed. |  | new |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. |  | new |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `vendor_key` | varchar | derived | Hash of feed vendor_id finds the `dim_vendor` version in force at the event time; -1 when it has not arrived. |  | new |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. |  | new |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `gl_account_key` | varchar | derived | Hash of feed gl_account_id finds the `dim_gl_account` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_code finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `transaction_date_key` | integer | derived | YYYYMMDD of feed transaction_timestamp. |  | new |
| `transaction_time_key` | integer | derived | HHMMSS of feed transaction_timestamp. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_inventory_transaction.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_inventory_transaction.is_deleted | Passed through from the latest row. |  | new |
| `transaction_id` | varchar | stg_fact_inventory_transaction.transaction_id | Passed through from the latest row. |  | new |
| `line_number` | number(5,0) | stg_fact_inventory_transaction.line_number | Passed through from the latest row. |  | new |
| `transaction_timestamp` | timestamp_ntz | stg_fact_inventory_transaction.transaction_timestamp | Passed through from the latest row. |  | new |
| `posting_date` | date | stg_fact_inventory_transaction.posting_date | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_inventory_transaction.product_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_inventory_transaction.location_id | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_fact_inventory_transaction.legal_entity_id | Passed through from the latest row. |  | new |
| `transaction_type` | varchar(50) | stg_fact_inventory_transaction.transaction_type | Passed through from the latest row. |  | new |
| `quantity` | number(18,4) | stg_fact_inventory_transaction.quantity | Passed through from the latest row. |  | new |
| `unit_of_measure` | varchar(20) | stg_fact_inventory_transaction.unit_of_measure | Passed through from the latest row. |  | new |
| `unit_cost` | number(18,6) | stg_fact_inventory_transaction.unit_cost | Passed through from the latest row. |  | new |
| `extended_cost` | number(18,2) | stg_fact_inventory_transaction.extended_cost | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_fact_inventory_transaction.currency_code | Passed through from the latest row. |  | new |
| `costing_method` | varchar(50) | stg_fact_inventory_transaction.costing_method | Passed through from the latest row. |  | new |
| `lot_number` | varchar(100) | stg_fact_inventory_transaction.lot_number | Passed through from the latest row. |  | new |
| `serial_number` | varchar(100) | stg_fact_inventory_transaction.serial_number | Passed through from the latest row. |  | new |
| `expiry_date` | date | stg_fact_inventory_transaction.expiry_date | Passed through from the latest row. |  | new |
| `bin_location` | varchar(100) | stg_fact_inventory_transaction.bin_location | Passed through from the latest row. |  | new |
| `reason_code` | varchar(100) | stg_fact_inventory_transaction.reason_code | Passed through from the latest row. |  | new |
| `reference_document_type` | varchar(50) | stg_fact_inventory_transaction.reference_document_type | Passed through from the latest row. |  | new |
| `reference_document_id` | varchar | stg_fact_inventory_transaction.reference_document_id | Passed through from the latest row. |  | new |
| `reference_line_number` | number(5,0) | stg_fact_inventory_transaction.reference_line_number | Passed through from the latest row. |  | new |
| `vendor_id` | varchar | stg_fact_inventory_transaction.vendor_id | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_inventory_transaction.customer_id | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_inventory_transaction.employee_id | Passed through from the latest row. |  | new |
| `gl_account_id` | varchar | stg_fact_inventory_transaction.gl_account_id | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_inventory_transaction.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_inventory_transaction.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_inventory_transaction.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_inventory_transaction.batch_id | Passed through from the latest row. |  | staging only |

## fact_procure_to_pay_cycle

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `procure_to_pay_key` |  | model SQL | See the model SQL. |  | new |
| `paid_amount` |  | model SQL | See the model SQL. |  | new |
| `days_order_to_receipt` |  | model SQL | See the model SQL. |  | new |
| `days_receipt_to_bill` |  | model SQL | See the model SQL. |  | new |
| `days_bill_to_payment` |  | model SQL | See the model SQL. |  | new |
| `days_order_to_payment` |  | model SQL | See the model SQL. |  | new |
| `is_billed_before_receipt` |  | model SQL | See the model SQL. |  | new |

## fact_purchase_order

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `purchase_order_key` | varchar | derived | md5 of the grain (purchase_order_id, purchase_order_line_number); empty parts allowed. | PURCHASE_ORDER_KEY | was a number; now a text hash |
| `vendor_key` | varchar | derived | Hash of feed vendor_id finds the `dim_vendor` version in force at the event time; -1 when it has not arrived. | VENDOR_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. | PRODUCT_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_purchase_order.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_purchase_order.is_deleted | Passed through from the latest row. |  | new |
| `purchase_order_id` | varchar | stg_fact_purchase_order.purchase_order_id | Passed through from the latest row. | PURCHASE_ORDER_ID | type was varchar(50) |
| `purchase_order_line_number` | number(6,0) | stg_fact_purchase_order.purchase_order_line_number | Passed through from the latest row. | PURCHASE_ORDER_LINE_NUMBER | same |
| `vendor_id` | varchar | stg_fact_purchase_order.vendor_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_purchase_order.location_id | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_purchase_order.product_id | Passed through from the latest row. |  | new |
| `order_date_key` | number(8,0) | stg_fact_purchase_order.order_date_key | Passed through from the latest row. | ORDER_DATE_KEY | same |
| `expected_delivery_date` | date | stg_fact_purchase_order.expected_delivery_date | Passed through from the latest row. | EXPECTED_DELIVERY_DATE | same |
| `actual_delivery_date` | date | stg_fact_purchase_order.actual_delivery_date | Passed through from the latest row. | ACTUAL_DELIVERY_DATE | same |
| `order_quantity` | number(12,2) | stg_fact_purchase_order.order_quantity | Passed through from the latest row. | ORDER_QUANTITY | same |
| `unit_cost` | number(12,4) | stg_fact_purchase_order.unit_cost | Passed through from the latest row. | UNIT_COST | same |
| `currency_code` | varchar(3) | stg_fact_purchase_order.currency_code | Passed through from the latest row. | CURRENCY_CODE | same |
| `total_cost` | number(15,2) | stg_fact_purchase_order.total_cost | Passed through from the latest row. | TOTAL_COST | same |
| `status` | varchar(20) | stg_fact_purchase_order.status | Passed through from the latest row. | STATUS | same |
| `days_late` | number(5,0) | stg_fact_purchase_order.days_late | Passed through from the latest row. | DAYS_LATE | same |
| `on_time_delivery_flag` | boolean | stg_fact_purchase_order.on_time_delivery_flag | Passed through from the latest row. | ON_TIME_DELIVERY_FLAG | same |
| `lead_time_days` | number(5,0) | stg_fact_purchase_order.lead_time_days | Passed through from the latest row. | LEAD_TIME_DAYS | same |
| `damaged_quantity` | number(12,2) | stg_fact_purchase_order.damaged_quantity | Passed through from the latest row. | DAMAGED_QUANTITY | same |
| `return_quantity` | number(12,2) | stg_fact_purchase_order.return_quantity | Passed through from the latest row. | RETURN_QUANTITY | same |
| `landed_cost_amount` | number(15,2) | stg_fact_purchase_order.landed_cost_amount | Passed through from the latest row. | LANDED_COST_AMOUNT | same |
| `vendor_performance_score` | number(5,2) | stg_fact_purchase_order.vendor_performance_score | Passed through from the latest row. | VENDOR_PERFORMANCE_SCORE | same |
| `created_by` | varchar(100) | stg_fact_purchase_order.created_by | Passed through from the latest row. | CREATED_BY | same |
| `updated_by` | varchar(100) | stg_fact_purchase_order.updated_by | Passed through from the latest row. | UPDATED_BY | same |
| `record_created_timestamp` | timestamp_ntz | stg_fact_purchase_order.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_purchase_order.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_purchase_order.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_purchase_order.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_purchase_order_match

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `purchase_order_match_key` |  | model SQL | See the model SQL. |  | new |
| `quantity_variance` |  | model SQL | See the model SQL. |  | new |
| `price_variance_amount` |  | model SQL | See the model SQL. |  | new |
| `match_status` |  | model SQL | See the model SQL. |  | new |

## fact_receiving

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `receiving_key` | varchar | derived | md5 of the grain (purchase_order_id, receipt_number, purchase_order_line_number); empty parts allowed. | RECEIVING_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` current version; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` current version; -1 when it has not arrived. | PRODUCT_KEY | was a number; now a text hash |
| `inspected_by_employee_key` | varchar | derived | Hash of feed inspected_by_employee_id finds the `dim_employee` current version; -1 when it has not arrived. | INSPECTED_BY_EMPLOYEE_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_receiving.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_receiving.is_deleted | Passed through from the latest row. |  | new |
| `purchase_order_id` | varchar | stg_fact_receiving.purchase_order_id | Passed through from the latest row. | PURCHASE_ORDER_ID | type was varchar(50) |
| `receipt_number` | varchar(50) | stg_fact_receiving.receipt_number | Passed through from the latest row. | RECEIPT_NUMBER | same |
| `purchase_order_line_number` | number(6,0) | stg_fact_receiving.purchase_order_line_number | Passed through from the latest row. | PURCHASE_ORDER_LINE_NUMBER | same |
| `receiving_date_key` | number(8,0) | stg_fact_receiving.receiving_date_key | Passed through from the latest row. | RECEIVING_DATE_KEY | same |
| `location_id` | varchar | stg_fact_receiving.location_id | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_receiving.product_id | Passed through from the latest row. |  | new |
| `received_quantity` | number(12,2) | stg_fact_receiving.received_quantity | Passed through from the latest row. | RECEIVED_QUANTITY | same |
| `received_unit_cost` | number(12,4) | stg_fact_receiving.received_unit_cost | Passed through from the latest row. | RECEIVED_UNIT_COST | same |
| `total_received_cost` | number(15,2) | stg_fact_receiving.total_received_cost | Passed through from the latest row. | TOTAL_RECEIVED_COST | same |
| `quantity_rejected` | number(12,2) | stg_fact_receiving.quantity_rejected | Passed through from the latest row. | QUANTITY_REJECTED | same |
| `rejection_reason` | varchar(255) | stg_fact_receiving.rejection_reason | Passed through from the latest row. | REJECTION_REASON | same |
| `temperature_on_receipt_f` | number(5,1) | stg_fact_receiving.temperature_on_receipt_f | Passed through from the latest row. | TEMPERATURE_ON_RECEIPT_F | same |
| `inspected_by_employee_id` | varchar | stg_fact_receiving.inspected_by_employee_id | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_receiving.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_receiving.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_receiving.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_receiving.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_vendor_performance_monthly

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `performance_key` | varchar | derived | md5 of the grain (vendor_id, month_start_date); empty parts allowed. | PERFORMANCE_KEY | was a number; now a text hash |
| `vendor_key` | varchar | derived | Hash of feed vendor_id finds the `dim_vendor` version in force at the event time; -1 when it has not arrived. | VENDOR_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_vendor_performance_monthly.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_vendor_performance_monthly.is_deleted | Passed through from the latest row. |  | new |
| `vendor_id` | varchar | stg_fact_vendor_performance_monthly.vendor_id | Passed through from the latest row. |  | new |
| `month_start_date` | date | stg_fact_vendor_performance_monthly.month_start_date | Passed through from the latest row. | MONTH_START_DATE | same |
| `total_orders` | number(10,0) | stg_fact_vendor_performance_monthly.total_orders | Passed through from the latest row. | TOTAL_ORDERS | same |
| `on_time_orders` | number(10,0) | stg_fact_vendor_performance_monthly.on_time_orders | Passed through from the latest row. | ON_TIME_ORDERS | same |
| `on_time_pct` | number(5,2) | stg_fact_vendor_performance_monthly.on_time_pct | Passed through from the latest row. | ON_TIME_PCT | same |
| `quality_score` | number(5,2) | stg_fact_vendor_performance_monthly.quality_score | Passed through from the latest row. | QUALITY_SCORE | same |
| `risk_level` | varchar(20) | stg_fact_vendor_performance_monthly.risk_level | Passed through from the latest row. | RISK_LEVEL | same |
| `loaded_timestamp` | timestamp_ntz | stg_fact_vendor_performance_monthly.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `batch_id` | varchar | stg_fact_vendor_performance_monthly.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
