# Manufacturing models

Last updated: 2026-12-23 · commit 28d0a157d

7 models. Back to the [index](index.md).

### dim_bill_of_material

Bill of materials line: which components, and how much of each, make one unit of a product, with scrap allowance, sourcing and the dates the line applies. One row per bill line. Built when the sectors var is unset or lists manufacturing. dbt composite model: Type 1 dimension; key bom_line_key is a hash of the business key (bom_id, line_number); feed INTEGRATED_DB.PRODUCTS.stg_dim_bill_of_material.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PRODUCTS.stg_dim_bill_of_material` |
| Key | `bom_line_key`, a hash of the business key |
| Business key | `bom_id`, `line_number` |
| Joins to | `dim_product` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `parent_product_key` | `dim_product` | parent_product_id | version in force at event time; domain `products` |
| `component_product_key` | `dim_product` | component_product_id | version in force at event time; domain `products` |

Derived columns: `quantity_with_scrap`.

Quality rules (warnings, from `meta.dq`): must be filled: `bom_line_key`, `bom_id`, `line_number`; zero or more: `quantity_per`, `scrap_pct`, `lead_time_days`; `effective_from_date` not after `effective_to_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `bom_line_key` | derived | added by the model |
| `parent_product_key` | derived | added by the model |
| `component_product_key` | derived | added by the model |
| `quantity_with_scrap` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `bom_id` | varchar | business key |
| `line_number` | number(5,0) | business key |
| `parent_product_id` | varchar |  |
| `component_product_id` | varchar |  |
| `bom_version` | varchar(50) |  |
| `bom_type` | varchar(50) |  |
| `quantity_per` | number(18,6) |  |
| `unit_of_measure` | varchar(30) |  |
| `scrap_pct` | number(7,4) |  |
| `sourcing_type` | varchar(30) |  |
| `lead_time_days` | number(9,0) |  |
| `effective_from_date` | date |  |
| `effective_to_date` | date |  |
| `is_active` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_equipment

Piece of equipment dimension: one row per version of each piece of equipment, with an unknown member.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.SUPPLY_CHAIN.stg_dim_equipment` |
| Key | `equipment_key`, a hash of the business key |
| Business key | `equipment_id` |
| History table | `ods_equipment` |
| Durable key | `equipment_durable_key`, the same for every version |
| Reports reading it | `dt_equipment_downtime_monthly` |
| Joined from | `fact_maintenance_job` |
| Joins to | `dim_location` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `equipment_key`, `equipment_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `equipment_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `equipment_id` | varchar | business key |
| `location_id` | varchar |  |
| `equipment_name` | varchar(255) |  |
| `equipment_type` | varchar(100) |  |
| `commissioned_date` | date |  |
| `is_active` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_maintenance_job

One row per maintenance job on a piece of equipment.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_maintenance_job` |
| Key | `maintenance_job_key`, a hash of the grain |
| Grain | `maintenance_job_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_equipment_downtime_monthly` |
| Joins to | `dim_currency`, `dim_equipment` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `equipment_key` | `dim_equipment` | equipment_id | version in force at event time; domain `sectors_manufacturing` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `opened_date_key`, `completed_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `maintenance_job_key`, `maintenance_job_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `maintenance_job_key` | derived | added by the model |
| `equipment_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `opened_date_key` | derived | added by the model |
| `completed_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `maintenance_job_id` | varchar | business key |
| `equipment_id` | varchar |  |
| `currency_id` | varchar |  |
| `job_type` | varchar(50) |  |
| `priority` | varchar(50) |  |
| `job_status` | varchar(50) |  |
| `opened_date` | date |  |
| `completed_date` | date |  |
| `downtime_hours` | number(9,2) |  |
| `labour_hours` | number(9,2) |  |
| `parts_cost` | number(18,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_quality_inspection

Quality inspection fact at inspection grain: lot and sample sizes, defects found, severity, result and what was done with the lot. Covers incoming goods, in-process and final checks. Built when the sectors var is unset or lists manufacturing. dbt composite model: Fact; key inspection_key is a hash of the grain (inspection_id); feed INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_quality_inspection.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_quality_inspection` |
| Key | `inspection_key`, a hash of the grain |
| Grain | `inspection_id` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_employee`, `dim_location`, `dim_product`, `dim_vendor`, `fact_work_order` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `vendor_key` | `dim_vendor` | vendor_id | version in force at event time; domain `reference_data` |
| `work_order_key` | `fact_work_order` | work_order_id | a fact, key built from its grain; domain `supply_chain` |
| `inspector_employee_key` | `dim_employee` | inspector_employee_id | version in force at event time; domain `reference_data` |

Derived columns: `inspection_date_key`, `defect_rate`, `is_pass`.

Quality rules (warnings, from `meta.dq`): must be filled: `inspection_key`, `inspection_id`; zero or more: `lot_size`, `sample_size`, `defects_found`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `inspection_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `vendor_key` | derived | added by the model |
| `work_order_key` | derived | added by the model |
| `inspector_employee_key` | derived | added by the model |
| `inspection_date_key` | derived | added by the model |
| `defect_rate` | derived | added by the model |
| `is_pass` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `inspection_id` | varchar | business key |
| `inspection_date` | date |  |
| `inspection_type` | varchar(50) |  |
| `product_id` | varchar |  |
| `work_order_id` | varchar |  |
| `vendor_id` | varchar |  |
| `location_id` | varchar |  |
| `inspector_employee_id` | varchar |  |
| `lot_number` | varchar(100) |  |
| `lot_size` | number(18,4) |  |
| `sample_size` | number(18,4) |  |
| `defects_found` | number(18,4) |  |
| `defect_type` | varchar(100) |  |
| `defect_severity` | varchar(30) |  |
| `result` | varchar(50) |  |
| `disposition` | varchar(50) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_work_order

Work order fact at order grain: what was planned and made, scrap, hours, downtime, cost against standard, and schedule variance. Yield is good quantity over good plus scrapped. Built when the sectors var is unset or lists manufacturing. dbt composite model: Fact; key work_order_key is a hash of the grain (work_order_id); feed INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_work_order.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.SUPPLY_CHAIN.stg_fact_work_order` |
| Key | `work_order_key`, a hash of the grain |
| Grain | `work_order_id` |
| Freshness column | `load_timestamp` |
| Joined from | `fact_quality_inspection` |
| Joins to | `dim_employee`, `dim_location`, `dim_product` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `supervisor_employee_key` | `dim_employee` | supervisor_employee_id | version in force at event time; domain `reference_data` |

Derived columns: `planned_start_date_key`, `actual_end_date_key`, `total_actual_cost`, `cost_variance`, `yield_pct`, `schedule_variance_days`, `is_complete`.

Quality rules (warnings, from `meta.dq`): must be filled: `work_order_key`, `work_order_id`; zero or more: `planned_quantity`, `completed_quantity`, `scrapped_quantity`, `labor_hours`, `machine_hours`, `downtime_hours`, `material_cost`, `labor_cost`, `overhead_cost`, `standard_cost`; `planned_start_date` not after `planned_end_date`; `actual_start_timestamp` not after `actual_end_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `work_order_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `supervisor_employee_key` | derived | added by the model |
| `planned_start_date_key` | derived | added by the model |
| `actual_end_date_key` | derived | added by the model |
| `total_actual_cost` | derived | added by the model |
| `cost_variance` | derived | added by the model |
| `yield_pct` | derived | added by the model |
| `schedule_variance_days` | derived | added by the model |
| `is_complete` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `work_order_id` | varchar | business key |
| `work_order_number` | varchar(100) |  |
| `product_id` | varchar |  |
| `bom_id` | varchar |  |
| `location_id` | varchar |  |
| `work_center_id` | varchar |  |
| `supervisor_employee_id` | varchar |  |
| `order_type` | varchar(50) |  |
| `status` | varchar(50) |  |
| `priority` | varchar(30) |  |
| `customer_order_id` | varchar |  |
| `unit_of_measure` | varchar(30) |  |
| `planned_quantity` | number(18,4) |  |
| `completed_quantity` | number(18,4) |  |
| `scrapped_quantity` | number(18,4) |  |
| `planned_start_date` | date |  |
| `planned_end_date` | date |  |
| `actual_start_timestamp` | timestamp_ntz |  |
| `actual_end_timestamp` | timestamp_ntz |  |
| `labor_hours` | number(18,2) |  |
| `machine_hours` | number(18,2) |  |
| `downtime_hours` | number(18,2) |  |
| `material_cost` | number(18,2) |  |
| `labor_cost` | number(18,2) |  |
| `overhead_cost` | number(18,2) |  |
| `standard_cost` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### ods_equipment

History of the piece of equipment: every version of each record, kept by the SCD2 materialisation.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_equipment` |

### stg_equipment

Cleaned feed of the piece of equipment, with the key and change hash the history table needs.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.SUPPLY_CHAIN.stg_dim_equipment` |
| Business key | `equipment_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `equipment_id` | varchar | business key |
| `location_id` | varchar |  |
| `equipment_name` | varchar(255) |  |
| `equipment_type` | varchar(100) |  |
| `commissioned_date` | date |  |
| `is_active` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>
