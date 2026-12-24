# Manufacturing source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_bill_of_material

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `bom_line_key` | varchar | derived | md5 of the business key (bom_id, line_number); -1 when any part is null. |  | new |
| `parent_product_key` | varchar | derived | Hash of feed parent_product_id finds the `dim_product` current version; -1 when it has not arrived. |  | new |
| `component_product_key` | varchar | derived | Hash of feed component_product_id finds the `dim_product` current version; -1 when it has not arrived. |  | new |
| `quantity_with_scrap` | expression | derived | (c.quantity_per * (1 + coalesce(c.scrap_pct, 0) / 100.0)) |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_bill_of_material.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_bill_of_material.is_deleted | Passed through from the latest row. |  | new |
| `bom_id` | varchar | stg_dim_bill_of_material.bom_id | Passed through from the latest row. |  | new |
| `line_number` | number(5,0) | stg_dim_bill_of_material.line_number | Passed through from the latest row. |  | new |
| `parent_product_id` | varchar | stg_dim_bill_of_material.parent_product_id | Passed through from the latest row. |  | new |
| `component_product_id` | varchar | stg_dim_bill_of_material.component_product_id | Passed through from the latest row. |  | new |
| `bom_version` | varchar(50) | stg_dim_bill_of_material.bom_version | Passed through from the latest row. |  | new |
| `bom_type` | varchar(50) | stg_dim_bill_of_material.bom_type | Passed through from the latest row. |  | new |
| `quantity_per` | number(18,6) | stg_dim_bill_of_material.quantity_per | Passed through from the latest row. |  | new |
| `unit_of_measure` | varchar(30) | stg_dim_bill_of_material.unit_of_measure | Passed through from the latest row. |  | new |
| `scrap_pct` | number(7,4) | stg_dim_bill_of_material.scrap_pct | Passed through from the latest row. |  | new |
| `sourcing_type` | varchar(30) | stg_dim_bill_of_material.sourcing_type | Passed through from the latest row. |  | new |
| `lead_time_days` | number(9,0) | stg_dim_bill_of_material.lead_time_days | Passed through from the latest row. |  | new |
| `effective_from_date` | date | stg_dim_bill_of_material.effective_from_date | Passed through from the latest row. |  | new |
| `effective_to_date` | date | stg_dim_bill_of_material.effective_to_date | Passed through from the latest row. |  | new |
| `is_active` | boolean | stg_dim_bill_of_material.is_active | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_bill_of_material.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_bill_of_material.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_dim_bill_of_material.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_dim_bill_of_material.batch_id | Passed through from the latest row. |  | staging only |

## dim_equipment

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `equipment_key` | varchar | derived | md5 of the version's row key and its valid_from. |  | new |
| `equipment_durable_key` | varchar | derived | md5 of the business key (equipment_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. |  | new |
| `effective_from_date` | date | derived | Date of valid_from. |  | new |
| `effective_to_date` | date | derived | Day before valid_to; null while current. |  | new |
| `md5_hash` | varchar | derived | The history table's hash_diff. |  | new |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` current version; -1 when it has not arrived. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_equipment.load_timestamp | Passed through from the version's history row. |  | staging only |
| `is_deleted` | boolean | stg_dim_equipment.is_deleted | Passed through from the version's history row. |  | new |
| `equipment_id` | varchar | stg_dim_equipment.equipment_id | Passed through from the version's history row. |  | new |
| `location_id` | varchar | stg_dim_equipment.location_id | Passed through from the version's history row. |  | new |
| `equipment_name` | varchar(255) | stg_dim_equipment.equipment_name | Passed through from the version's history row. |  | new |
| `equipment_type` | varchar(100) | stg_dim_equipment.equipment_type | Passed through from the version's history row. |  | new |
| `commissioned_date` | date | stg_dim_equipment.commissioned_date | Passed through from the version's history row. |  | new |
| `is_active` | boolean | stg_dim_equipment.is_active | Passed through from the version's history row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_equipment.record_created_timestamp | Passed through from the version's history row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_equipment.record_updated_timestamp | Passed through from the version's history row. |  | staging only |
| `source_system` | varchar(50) | stg_dim_equipment.source_system | Passed through from the version's history row. |  | staging only |
| `batch_id` | varchar | stg_dim_equipment.batch_id | Passed through from the version's history row. |  | staging only |

## fact_maintenance_job

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `maintenance_job_key` | varchar | derived | md5 of the grain (maintenance_job_id); empty parts allowed. |  | new |
| `equipment_key` | varchar | derived | Hash of feed equipment_id finds the `dim_equipment` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `opened_date_key` | integer | derived | YYYYMMDD of feed opened_date. |  | new |
| `completed_date_key` | integer | derived | YYYYMMDD of feed completed_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_maintenance_job.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_maintenance_job.is_deleted | Passed through from the latest row. |  | new |
| `maintenance_job_id` | varchar | stg_fact_maintenance_job.maintenance_job_id | Passed through from the latest row. |  | new |
| `equipment_id` | varchar | stg_fact_maintenance_job.equipment_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_maintenance_job.currency_id | Passed through from the latest row. |  | new |
| `job_type` | varchar(50) | stg_fact_maintenance_job.job_type | Passed through from the latest row. |  | new |
| `priority` | varchar(50) | stg_fact_maintenance_job.priority | Passed through from the latest row. |  | new |
| `job_status` | varchar(50) | stg_fact_maintenance_job.job_status | Passed through from the latest row. |  | new |
| `opened_date` | date | stg_fact_maintenance_job.opened_date | Passed through from the latest row. |  | new |
| `completed_date` | date | stg_fact_maintenance_job.completed_date | Passed through from the latest row. |  | new |
| `downtime_hours` | number(9,2) | stg_fact_maintenance_job.downtime_hours | Passed through from the latest row. |  | new |
| `labour_hours` | number(9,2) | stg_fact_maintenance_job.labour_hours | Passed through from the latest row. |  | new |
| `parts_cost` | number(18,2) | stg_fact_maintenance_job.parts_cost | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_maintenance_job.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_maintenance_job.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_maintenance_job.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_maintenance_job.batch_id | Passed through from the latest row. |  | staging only |

## fact_quality_inspection

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `inspection_key` | varchar | derived | md5 of the grain (inspection_id); empty parts allowed. |  | new |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. |  | new |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. |  | new |
| `vendor_key` | varchar | derived | Hash of feed vendor_id finds the `dim_vendor` version in force at the event time; -1 when it has not arrived. |  | new |
| `work_order_key` | varchar | derived | Hash of feed work_order_id matches `fact_work_order.work_order_key`; -1 when it has not arrived. |  | new |
| `inspector_employee_key` | varchar | derived | Hash of feed inspector_employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `inspection_date_key` | integer | derived | YYYYMMDD of feed inspection_date. |  | new |
| `defect_rate` | expression | derived | See the model SQL. |  | new |
| `is_pass` | expression | derived | See the model SQL. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_quality_inspection.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_quality_inspection.is_deleted | Passed through from the latest row. |  | new |
| `inspection_id` | varchar | stg_fact_quality_inspection.inspection_id | Passed through from the latest row. |  | new |
| `inspection_date` | date | stg_fact_quality_inspection.inspection_date | Passed through from the latest row. |  | new |
| `inspection_type` | varchar(50) | stg_fact_quality_inspection.inspection_type | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_quality_inspection.product_id | Passed through from the latest row. |  | new |
| `work_order_id` | varchar | stg_fact_quality_inspection.work_order_id | Passed through from the latest row. |  | new |
| `vendor_id` | varchar | stg_fact_quality_inspection.vendor_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_quality_inspection.location_id | Passed through from the latest row. |  | new |
| `inspector_employee_id` | varchar | stg_fact_quality_inspection.inspector_employee_id | Passed through from the latest row. |  | new |
| `lot_number` | varchar(100) | stg_fact_quality_inspection.lot_number | Passed through from the latest row. |  | new |
| `lot_size` | number(18,4) | stg_fact_quality_inspection.lot_size | Passed through from the latest row. |  | new |
| `sample_size` | number(18,4) | stg_fact_quality_inspection.sample_size | Passed through from the latest row. |  | new |
| `defects_found` | number(18,4) | stg_fact_quality_inspection.defects_found | Passed through from the latest row. |  | new |
| `defect_type` | varchar(100) | stg_fact_quality_inspection.defect_type | Passed through from the latest row. |  | new |
| `defect_severity` | varchar(30) | stg_fact_quality_inspection.defect_severity | Passed through from the latest row. |  | new |
| `result` | varchar(50) | stg_fact_quality_inspection.result | Passed through from the latest row. |  | new |
| `disposition` | varchar(50) | stg_fact_quality_inspection.disposition | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_quality_inspection.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_quality_inspection.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_quality_inspection.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_quality_inspection.batch_id | Passed through from the latest row. |  | staging only |

## fact_work_order

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `work_order_key` | varchar | derived | md5 of the grain (work_order_id); empty parts allowed. |  | new |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. |  | new |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. |  | new |
| `supervisor_employee_key` | varchar | derived | Hash of feed supervisor_employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `planned_start_date_key` | integer | derived | YYYYMMDD of feed planned_start_date. |  | new |
| `actual_end_date_key` | integer | derived | YYYYMMDD of feed actual_end_timestamp. |  | new |
| `total_actual_cost` | expression | derived | See the model SQL. |  | new |
| `cost_variance` | expression | derived | See the model SQL. |  | new |
| `yield_pct` | expression | derived | See the model SQL. |  | new |
| `schedule_variance_days` | expression | derived | See the model SQL. |  | new |
| `is_complete` | expression | derived | See the model SQL. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_work_order.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_work_order.is_deleted | Passed through from the latest row. |  | new |
| `work_order_id` | varchar | stg_fact_work_order.work_order_id | Passed through from the latest row. |  | new |
| `work_order_number` | varchar(100) | stg_fact_work_order.work_order_number | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_work_order.product_id | Passed through from the latest row. |  | new |
| `bom_id` | varchar | stg_fact_work_order.bom_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_work_order.location_id | Passed through from the latest row. |  | new |
| `work_center_id` | varchar | stg_fact_work_order.work_center_id | Passed through from the latest row. |  | new |
| `supervisor_employee_id` | varchar | stg_fact_work_order.supervisor_employee_id | Passed through from the latest row. |  | new |
| `order_type` | varchar(50) | stg_fact_work_order.order_type | Passed through from the latest row. |  | new |
| `status` | varchar(50) | stg_fact_work_order.status | Passed through from the latest row. |  | new |
| `priority` | varchar(30) | stg_fact_work_order.priority | Passed through from the latest row. |  | new |
| `customer_order_id` | varchar | stg_fact_work_order.customer_order_id | Passed through from the latest row. |  | new |
| `unit_of_measure` | varchar(30) | stg_fact_work_order.unit_of_measure | Passed through from the latest row. |  | new |
| `planned_quantity` | number(18,4) | stg_fact_work_order.planned_quantity | Passed through from the latest row. |  | new |
| `completed_quantity` | number(18,4) | stg_fact_work_order.completed_quantity | Passed through from the latest row. |  | new |
| `scrapped_quantity` | number(18,4) | stg_fact_work_order.scrapped_quantity | Passed through from the latest row. |  | new |
| `planned_start_date` | date | stg_fact_work_order.planned_start_date | Passed through from the latest row. |  | new |
| `planned_end_date` | date | stg_fact_work_order.planned_end_date | Passed through from the latest row. |  | new |
| `actual_start_timestamp` | timestamp_ntz | stg_fact_work_order.actual_start_timestamp | Passed through from the latest row. |  | new |
| `actual_end_timestamp` | timestamp_ntz | stg_fact_work_order.actual_end_timestamp | Passed through from the latest row. |  | new |
| `labor_hours` | number(18,2) | stg_fact_work_order.labor_hours | Passed through from the latest row. |  | new |
| `machine_hours` | number(18,2) | stg_fact_work_order.machine_hours | Passed through from the latest row. |  | new |
| `downtime_hours` | number(18,2) | stg_fact_work_order.downtime_hours | Passed through from the latest row. |  | new |
| `material_cost` | number(18,2) | stg_fact_work_order.material_cost | Passed through from the latest row. |  | new |
| `labor_cost` | number(18,2) | stg_fact_work_order.labor_cost | Passed through from the latest row. |  | new |
| `overhead_cost` | number(18,2) | stg_fact_work_order.overhead_cost | Passed through from the latest row. |  | new |
| `standard_cost` | number(18,2) | stg_fact_work_order.standard_cost | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_fact_work_order.currency_code | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_work_order.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_work_order.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_work_order.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_work_order.batch_id | Passed through from the latest row. |  | staging only |
