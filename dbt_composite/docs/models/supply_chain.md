# Supply chain models

Last updated: 2026-12-23 · commit 879f6d199

8 models. Back to the [index](index.md).

### fact_demand_forecast

One row per forecast of demand for a product at a site in a period.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_demand_forecast` |
| Key | `demand_forecast_key`, a hash of the grain |
| Grain | `demand_forecast_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_demand_forecast_monthly` |
| Joins to | `dim_location`, `dim_product` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |

Derived columns: `period_start_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `demand_forecast_key`, `demand_forecast_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `demand_forecast_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `period_start_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `demand_forecast_id` | varchar | business key |
| `product_id` | varchar |  |
| `location_id` | varchar |  |
| `period_start_date` | date |  |
| `created_date` | date |  |
| `forecast_version` | varchar(50) |  |
| `forecast_quantity` | number(18,4) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_inventory_balance_monthly

Stock balance by product, site, legal entity and month from the first movement to the current month, months without movement carrying the balance: opening and closing quantity and value, movements in and out, adjustments, cost of sales, shrinkage and stock turn. dbt composite model: table built by its own SQL; key inventory_balance_key is a hash of the grain (product_key, location_key, legal_entity_key, month_start_date); reads fact_inventory_transaction, dim_date.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `inventory_balance_key`, `month_start_date`; zero or more: `movement_count`.

### fact_inventory_transaction

Stock ledger: every movement of stock in or out of a site (receipts, issues, sales, returns, transfers, adjustments, write-offs, production) with quantity and value, signed in for positive and out for negative. Feeds inventory valuation, shrinkage and stock turn. dbt composite model: Fact; key inventory_transaction_key is a hash of the grain (transaction_id, line_number); feed INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_inventory_transaction.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_inventory_transaction` |
| Key | `inventory_transaction_key`, a hash of the grain |
| Grain | `transaction_id`, `line_number` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_currency`, `dim_customer`, `dim_employee`, `dim_gl_account`, `dim_legal_entity`, `dim_location`, `dim_product`, `dim_vendor` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `vendor_key` | `dim_vendor` | vendor_id | version in force at event time; domain `reference_data` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |
| `gl_account_key` | `dim_gl_account` | gl_account_id | version in force at event time; domain `finance` |
| `currency_key` | `dim_currency` | currency_code | version in force at event time; domain `reference_data` |

Derived columns: `transaction_date_key`, `transaction_time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `inventory_transaction_key`, `transaction_id`, `line_number`; not in the future: `transaction_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `inventory_transaction_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `vendor_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `gl_account_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `transaction_date_key` | derived | added by the model |
| `transaction_time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `transaction_id` | varchar | business key |
| `line_number` | number(5,0) | business key |
| `transaction_timestamp` | timestamp_ntz |  |
| `posting_date` | date |  |
| `product_id` | varchar |  |
| `location_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `transaction_type` | varchar(50) |  |
| `quantity` | number(18,4) |  |
| `unit_of_measure` | varchar(20) |  |
| `unit_cost` | number(18,6) |  |
| `extended_cost` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `costing_method` | varchar(50) |  |
| `lot_number` | varchar(100) |  |
| `serial_number` | varchar(100) |  |
| `expiry_date` | date |  |
| `bin_location` | varchar(100) |  |
| `reason_code` | varchar(100) |  |
| `reference_document_type` | varchar(50) |  |
| `reference_document_id` | varchar |  |
| `reference_line_number` | number(5,0) |  |
| `vendor_id` | varchar |  |
| `customer_id` | varchar |  |
| `employee_id` | varchar |  |
| `gl_account_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_procure_to_pay_cycle

Procure-to-pay cycle by purchase order: order, first receipt, first bill and first payment dates and the days between them. Needs the finance domain. dbt composite model: table built by its own SQL; key procure_to_pay_key is a hash of the grain (purchase_order_id); reads fact_purchase_order, fact_receiving, fact_ap_bill, fact_ap_payment.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `procure_to_pay_key`, `purchase_order_id`.

### fact_purchase_order

Purchase order fact table tracking procurement orders and quantities across vendors and locations. dbt composite model: Fact; key purchase_order_key is a hash of the grain (purchase_order_id, purchase_order_line_number); feed INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_purchase_order.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_purchase_order` |
| Key | `purchase_order_key`, a hash of the grain |
| Grain | `purchase_order_id`, `purchase_order_line_number` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_inventory_vs_orders`, `dt_po_tracking`, `dt_purchase_order_summary`, `dt_receiving_quality_summary`, `dt_vendor_performance`, `view_supply_chain_risk`, `vw_stg_purchase_orders` |
| Joins to | `dim_location`, `dim_product`, `dim_vendor` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `vendor_key` | `dim_vendor` | vendor_id | version in force at event time; domain `reference_data` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |

Quality rules (warnings, from `meta.dq`): must be filled: `purchase_order_key`, `purchase_order_id`, `purchase_order_line_number`; zero or more: `order_quantity`, `lead_time_days`, `damaged_quantity`, `return_quantity`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `purchase_order_key` | derived | added by the model |
| `vendor_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `purchase_order_id` | varchar | business key |
| `purchase_order_line_number` | number(6,0) | business key |
| `vendor_id` | varchar |  |
| `location_id` | varchar |  |
| `product_id` | varchar |  |
| `order_date_key` | number(8,0) |  |
| `expected_delivery_date` | date |  |
| `actual_delivery_date` | date |  |
| `order_quantity` | number(12,2) |  |
| `unit_cost` | number(12,4) |  |
| `currency_code` | varchar(3) |  |
| `total_cost` | number(15,2) |  |
| `status` | varchar(20) |  |
| `days_late` | number(5,0) |  |
| `on_time_delivery_flag` | boolean |  |
| `lead_time_days` | number(5,0) |  |
| `damaged_quantity` | number(12,2) |  |
| `return_quantity` | number(12,2) |  |
| `landed_cost_amount` | number(15,2) |  |
| `vendor_performance_score` | number(5,2) |  |
| `created_by` | varchar(100) |  |
| `updated_by` | varchar(100) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_purchase_order_match

Three-way match by purchase order line: ordered, received (net of rejections) and billed quantities and costs, the quantity and price variances, and a match status (Open, Received not billed, Billed not received, Quantity variance, Price variance, Partly billed, Matched). Needs the finance domain. dbt composite model: table built by its own SQL; key purchase_order_match_key is a hash of the grain (purchase_order_id, purchase_order_line_number); reads fact_purchase_order, fact_receiving, fact_ap_bill.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `purchase_order_match_key`, `purchase_order_id`; zero or more: `receipt_count`, `bill_count`, `rejected_quantity`.

### fact_receiving

Receiving fact capturing inbound inventory, rejected quantities, and inspection data. dbt composite model: Fact; key receiving_key is a hash of the grain (purchase_order_id, receipt_number, purchase_order_line_number); feed INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_receiving.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_receiving` |
| Key | `receiving_key`, a hash of the grain |
| Grain | `purchase_order_id`, `receipt_number`, `purchase_order_line_number` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_inventory_vs_orders`, `dt_po_tracking`, `dt_receiving_quality_summary` |
| Joins to | `dim_employee`, `dim_location`, `dim_product` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |
| `inspected_by_employee_key` | `dim_employee` | inspected_by_employee_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `receiving_key`, `purchase_order_id`, `receipt_number`; zero or more: `received_quantity`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `receiving_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `inspected_by_employee_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `purchase_order_id` | varchar | business key |
| `receipt_number` | varchar(50) | business key |
| `purchase_order_line_number` | number(6,0) | business key |
| `receiving_date_key` | number(8,0) |  |
| `location_id` | varchar |  |
| `product_id` | varchar |  |
| `received_quantity` | number(12,2) |  |
| `received_unit_cost` | number(12,4) |  |
| `total_received_cost` | number(15,2) |  |
| `quantity_rejected` | number(12,2) |  |
| `rejection_reason` | varchar(255) |  |
| `temperature_on_receipt_f` | number(5,1) |  |
| `inspected_by_employee_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_vendor_performance_monthly

Monthly aggregated vendor performance metrics. dbt composite model: Fact; key performance_key is a hash of the grain (vendor_id, month_start_date); feed INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_vendor_performance_monthly.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_vendor_performance_monthly` |
| Key | `performance_key`, a hash of the grain |
| Grain | `vendor_id`, `month_start_date` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_vendor_scorecard`, `dt_vendor_scorecard_monthly` |
| Joins to | `dim_vendor` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `vendor_key` | `dim_vendor` | vendor_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `performance_key`, `vendor_id`, `month_start_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `performance_key` | derived | added by the model |
| `vendor_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `vendor_id` | varchar | business key |
| `month_start_date` | date | business key |
| `total_orders` | number(10,0) |  |
| `on_time_orders` | number(10,0) |  |
| `on_time_pct` | number(5,2) |  |
| `quality_score` | number(5,2) |  |
| `risk_level` | varchar(20) |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>
