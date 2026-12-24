# Supply chain data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## fact_demand_forecast

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `demand_forecast_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `product_key` | varchar | link | FK to DIM_PRODUCT; -1 when unknown. |  |
| `location_key` | varchar | link | FK to DIM_LOCATION; -1 when unknown. |  |
| `period_start_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `demand_forecast_id` | varchar | business key | Business identifier; part of the key of the demand forecast. | must be filled |
| `product_id` | varchar | link source | Business identifier of the product; used to find `product_key`. |  |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `period_start_date` | date | attribute | TODO: describe |  |
| `created_date` | date | attribute | TODO: describe |  |
| `forecast_version` | varchar(50) | attribute | TODO: describe |  |
| `forecast_quantity` | number(18,4) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_inventory_balance_monthly

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `inventory_balance_key` |  | derived | Key of the row: one per product, location, legal entity and month. | must be filled |
| `month_start_date_key` |  | derived | TODO: describe |  |
| `opening_quantity` |  | derived | TODO: describe |  |
| `opening_value` |  | derived | TODO: describe |  |
| `average_unit_cost` |  | derived | TODO: describe |  |
| `stock_turn_in_month` |  | derived | TODO: describe |  |

## fact_inventory_transaction

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `inventory_transaction_key` | varchar | key | Key of the inventory transaction: a hash, not a number. | must be filled |
| `product_key` | varchar | link | Key of the product this row refers to; -1 when the record has not arrived. |  |
| `location_key` | varchar | link | Key of the location this row refers to; -1 when the record has not arrived. |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `vendor_key` | varchar | link | Key of the vendor this row refers to; -1 when the record has not arrived. |  |
| `customer_key` | varchar | link | Key of the customer this row refers to; -1 when the record has not arrived. |  |
| `employee_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `gl_account_key` | varchar | link | Key of the gl account this row refers to; -1 when the record has not arrived. |  |
| `currency_key` | varchar | link | Key of the currency this row refers to; -1 when the record has not arrived. |  |
| `transaction_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `transaction_time_key` | integer | time key | Joins to dim_time.time_key. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `transaction_id` | varchar | business key | Business identifier of the stock movement document. | must be filled |
| `line_number` | number(5,0) | business key | Line of the document. | must be filled |
| `transaction_timestamp` | timestamp_ntz | attribute | When the stock moved. | not in the future |
| `posting_date` | date | attribute | Date the movement was posted to the stock ledger. |  |
| `product_id` | varchar | link source | Item that moved (product, material, ingredient or part). |  |
| `location_id` | varchar | link source | Site or warehouse where the stock moved. |  |
| `legal_entity_id` | varchar | link source | Entity that owns the stock. |  |
| `transaction_type` | varchar(50) | attribute | Receipt, Issue, Sale, Customer Return, Supplier Return, Transfer In, Transfer Out, Adjustment, Write-off, Production Output, Production Consumption or Count. |  |
| `quantity` | number(18,4) | attribute | Quantity moved, signed: positive into stock, negative out of stock. |  |
| `unit_of_measure` | varchar(20) | attribute | Unit the quantity is in. |  |
| `unit_cost` | number(18,6) | attribute | Cost per unit at which the movement was valued. |  |
| `extended_cost` | number(18,2) | attribute | Value of the movement, signed like the quantity: quantity times unit cost. |  |
| `currency_code` | varchar(3) | link source | Currency of the cost: the entity's functional currency. |  |
| `costing_method` | varchar(50) | attribute | FIFO, Weighted Average, Standard or Specific. |  |
| `lot_number` | varchar(100) | attribute | Lot or batch, for traceability. |  |
| `serial_number` | varchar(100) | attribute | Serial number, for serialised items. |  |
| `expiry_date` | date | attribute | Expiry date of the lot, if any. |  |
| `bin_location` | varchar(100) | attribute | Bin or shelf within the site. |  |
| `reason_code` | varchar(100) | attribute | Why an adjustment or write-off was made: damage, expiry, theft, count difference. |  |
| `reference_document_type` | varchar(50) | attribute | Document that caused the movement: Purchase Order, Sales Order, Transfer Order, Work Order or Count. |  |
| `reference_document_id` | varchar | attribute | Identifier of that document. |  |
| `reference_line_number` | number(5,0) | attribute | Line of that document. |  |
| `vendor_id` | varchar | link source | Supplier, for receipts and supplier returns. |  |
| `customer_id` | varchar | link source | Customer, for sales and customer returns. |  |
| `employee_id` | varchar | link source | Employee who recorded the movement. |  |
| `gl_account_id` | varchar | link source | Account number of the inventory or expense account the movement posted to. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_procure_to_pay_cycle

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `procure_to_pay_key` |  | derived | Key of the row: one per purchase order. | must be filled |
| `paid_amount` |  | derived | TODO: describe |  |
| `days_order_to_receipt` |  | derived | TODO: describe |  |
| `days_receipt_to_bill` |  | derived | TODO: describe |  |
| `days_bill_to_payment` |  | derived | TODO: describe |  |
| `days_order_to_payment` |  | derived | TODO: describe |  |
| `is_billed_before_receipt` |  | derived | TODO: describe |  |

## fact_purchase_order

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `purchase_order_key` | varchar | key | Surrogate key for purchase order line Text hash in the composite models; -1 when unknown. | must be filled |
| `vendor_key` | varchar | link | FK to REFERENCE_DATA.DIM_VENDOR Text hash in the composite models; -1 when unknown. |  |
| `location_key` | varchar | link | FK to REFERENCE_DATA.DIM_LOCATION Text hash in the composite models; -1 when unknown. |  |
| `product_key` | varchar | link | FK to PRODUCTS.DIM_PRODUCT Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `purchase_order_id` | varchar | business key | Business purchase order identifier | must be filled |
| `purchase_order_line_number` | number(6,0) | business key | Line number within purchase order | must be filled |
| `vendor_id` | varchar | link source | Business identifier of the vendor; used to find `vendor_key`. |  |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `product_id` | varchar | link source | Business identifier of the product; used to find `product_key`. |  |
| `order_date_key` | number(8,0) | attribute | Order date surrogate key |  |
| `expected_delivery_date` | date | attribute | Expected delivery date |  |
| `actual_delivery_date` | date | attribute | Actual delivery date if known |  |
| `order_quantity` | number(12,2) | attribute | Quantity ordered | zero or more |
| `unit_cost` | number(12,4) | attribute | Unit cost in purchase currency |  |
| `currency_code` | varchar(3) | attribute | ISO 4217 currency code |  |
| `total_cost` | number(15,2) | attribute | Extended line cost (quantity * unit cost) |  |
| `status` | varchar(20) | attribute | Status (Open, Partially Received, Closed, Cancelled) |  |
| `days_late` | number(5,0) | attribute | Actual delivery date minus expected delivery date |  |
| `on_time_delivery_flag` | boolean | attribute | True if days late is less than or equal to zero |  |
| `lead_time_days` | number(5,0) | attribute | Days from order placement to delivery | zero or more |
| `damaged_quantity` | number(12,2) | attribute | Quantity received damaged | zero or more |
| `return_quantity` | number(12,2) | attribute | Quantity returned to vendor | zero or more |
| `landed_cost_amount` | number(15,2) | attribute | Total cost including shipping, customs, and fees |  |
| `vendor_performance_score` | number(5,2) | attribute | Snapshot of vendor score at time of order |  |
| `created_by` | varchar(100) | attribute | Creating user/process |  |
| `updated_by` | varchar(100) | attribute | Updating user/process |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Record update timestamp |  |
| `source_system` | varchar(50) | load metadata | Source procurement system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_purchase_order_match

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `purchase_order_match_key` |  | derived | Key of the row: one per purchase order line. | must be filled |
| `quantity_variance` |  | derived | TODO: describe |  |
| `price_variance_amount` |  | derived | TODO: describe |  |
| `match_status` |  | derived | TODO: describe |  |

## fact_receiving

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `receiving_key` | varchar | key | Surrogate key for receiving event Text hash in the composite models; -1 when unknown. | must be filled |
| `location_key` | varchar | link | Receiving location surrogate key Text hash in the composite models; -1 when unknown. |  |
| `product_key` | varchar | link | Product surrogate key Text hash in the composite models; -1 when unknown. |  |
| `inspected_by_employee_key` | varchar | link | FK to DIM_EMPLOYEE for inspector Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `purchase_order_id` | varchar | business key | Business purchase order identifier | must be filled |
| `receipt_number` | varchar(50) | business key | Receiving document identifier | must be filled |
| `purchase_order_line_number` | number(6,0) | business key | Purchase order line number |  |
| `receiving_date_key` | number(8,0) | attribute | Date surrogate key from DIM_DATE |  |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `product_id` | varchar | link source | Business identifier of the product; used to find `product_key`. |  |
| `received_quantity` | number(12,2) | attribute | Quantity received | zero or more |
| `received_unit_cost` | number(12,4) | attribute | Unit cost recognised at receipt |  |
| `total_received_cost` | number(15,2) | attribute | Total cost recognised at receipt |  |
| `quantity_rejected` | number(12,2) | attribute | Quantity rejected |  |
| `rejection_reason` | varchar(255) | attribute | Reason for rejection |  |
| `temperature_on_receipt_f` | number(5,1) | attribute | Temperature on receipt if applicable |  |
| `inspected_by_employee_id` | varchar | link source | Business identifier of the employee; used to find `inspected_by_employee_key`. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Record last update timestamp |  |
| `source_system` | varchar(50) | load metadata | Receiving system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_vendor_performance_monthly

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `performance_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `vendor_key` | varchar | link | FK to REFERENCE_DATA.DIM_VENDOR Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `vendor_id` | varchar | business key | Business identifier; part of the key of the vendor performance monthly. | must be filled |
| `month_start_date` | date | business key | First day of the month | must be filled |
| `total_orders` | number(10,0) | attribute | Total orders placed in month |  |
| `on_time_orders` | number(10,0) | attribute | Number of orders delivered on time |  |
| `on_time_pct` | number(5,2) | attribute | Percentage of orders on time |  |
| `quality_score` | number(5,2) | attribute | Quality score (0-100) based on defects/returns |  |
| `risk_level` | varchar(20) | attribute | Risk level (Low, Medium, High) |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
