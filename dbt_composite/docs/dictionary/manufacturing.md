# Manufacturing data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_bill_of_material

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `bom_line_key` | varchar | key | Key of the bill of material: a hash, not a number. | must be filled |
| `parent_product_key` | varchar | link | Key of the product this row refers to; -1 when the record has not arrived. |  |
| `component_product_key` | varchar | link | Key of the product this row refers to; -1 when the record has not arrived. |  |
| `quantity_with_scrap` | expression | calculated | Calculated: (c.quantity_per * (1 + coalesce(c.scrap_pct, 0) / 100.0)) |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `bom_id` | varchar | business key | Business identifier of the bill of materials: the recipe or specification of one parent product. | must be filled |
| `line_number` | number(5,0) | business key | Line of the bill: one per component. | must be filled |
| `parent_product_id` | varchar | link source | Product the bill makes (matches product_id in the product feed). |  |
| `component_product_id` | varchar | link source | Product consumed to make it (matches product_id in the product feed). |  |
| `bom_version` | varchar(50) | attribute | Version or revision of the bill. |  |
| `bom_type` | varchar(50) | attribute | Production, Engineering, Planning or Service. |  |
| `quantity_per` | number(18,6) | attribute | Quantity of the component needed for one unit of the parent. | zero or more |
| `unit_of_measure` | varchar(30) | attribute | Unit the quantity is in, for example Each, Kg or Metre. |  |
| `scrap_pct` | number(7,4) | attribute | Expected loss of the component in making the parent, as a percentage, 0 to 100. | zero or more |
| `sourcing_type` | varchar(30) | attribute | Make (built in house), Buy (bought in) or Phantom (a sub-assembly that is not stocked). |  |
| `lead_time_days` | number(9,0) | attribute | Days from ordering or starting the component to having it. | zero or more |
| `effective_from_date` | date | attribute | First date the line applies. | not after effective_to_date |
| `effective_to_date` | date | attribute | Last date the line applies; empty while open-ended. | not before effective_from_date |
| `is_active` | boolean | attribute | True while the line is in use. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_equipment

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `equipment_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `equipment_durable_key` | varchar | durable key | The same for every version of one piece of equipment. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True on the version in force now. |  |
| `effective_from_date` | date | version | Date the version became valid. |  |
| `effective_to_date` | date | version | Day before the version stopped being valid; null while current. |  |
| `md5_hash` | varchar | version | Change-detection hash of the version. |  |
| `location_key` | varchar | link | FK to DIM_LOCATION; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `equipment_id` | varchar | business key | Business identifier; part of the key of the equipment. | must be filled |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `equipment_name` | varchar(255) | attribute | TODO: describe |  |
| `equipment_type` | varchar(100) | attribute | TODO: describe |  |
| `commissioned_date` | date | attribute | TODO: describe |  |
| `is_active` | boolean | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_maintenance_job

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `maintenance_job_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `equipment_key` | varchar | link | FK to DIM_EQUIPMENT; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to DIM_CURRENCY; -1 when unknown. |  |
| `opened_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `completed_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `maintenance_job_id` | varchar | business key | Business identifier; part of the key of the maintenance job. | must be filled |
| `equipment_id` | varchar | link source | Business identifier of the equipment; used to find `equipment_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `job_type` | varchar(50) | attribute | TODO: describe |  |
| `priority` | varchar(50) | attribute | TODO: describe |  |
| `job_status` | varchar(50) | attribute | TODO: describe |  |
| `opened_date` | date | attribute | TODO: describe |  |
| `completed_date` | date | attribute | TODO: describe |  |
| `downtime_hours` | number(9,2) | attribute | TODO: describe |  |
| `labour_hours` | number(9,2) | attribute | TODO: describe |  |
| `parts_cost` | number(18,2) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_quality_inspection

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `inspection_key` | varchar | key | Key of the quality inspection: a hash, not a number. | must be filled |
| `product_key` | varchar | link | Key of the product this row refers to; -1 when the record has not arrived. |  |
| `location_key` | varchar | link | Key of the location this row refers to; -1 when the record has not arrived. |  |
| `vendor_key` | varchar | link | Key of the vendor this row refers to; -1 when the record has not arrived. |  |
| `work_order_key` | varchar | link | Key of the work order this row refers to; -1 when the record has not arrived. |  |
| `inspector_employee_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `inspection_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `defect_rate` | expression | calculated | TODO: describe |  |
| `is_pass` | expression | calculated | TODO: describe |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `inspection_id` | varchar | business key | Business identifier of the inspection. | must be filled |
| `inspection_date` | date | attribute | Date of the inspection. |  |
| `inspection_type` | varchar(50) | attribute | Incoming, In-Process, Final or Audit. |  |
| `product_id` | varchar | link source | Product inspected (matches product_id in the product feed). |  |
| `work_order_id` | varchar | link source | Work order the product came from, when made in house (matches work_order_id in the work order feed). |  |
| `vendor_id` | varchar | link source | Supplier of the goods, for incoming inspections (matches vendor_id in the vendor feed). |  |
| `location_id` | varchar | link source | Site where the inspection took place (matches location_id in the location feed). |  |
| `inspector_employee_id` | varchar | link source | Employee who inspected (matches employee_id in the employee feed). |  |
| `lot_number` | varchar(100) | attribute | Lot or batch inspected. |  |
| `lot_size` | number(18,4) | attribute | Quantity in the lot. | zero or more |
| `sample_size` | number(18,4) | attribute | Quantity inspected. | zero or more |
| `defects_found` | number(18,4) | attribute | Defective units found in the sample. | zero or more |
| `defect_type` | varchar(100) | attribute | What was wrong, for example Dimensional, Cosmetic, Functional or Contamination. |  |
| `defect_severity` | varchar(30) | attribute | Minor, Major or Critical. |  |
| `result` | varchar(50) | attribute | Pass, Fail or Conditional; other values go through the inspection_result code set. |  |
| `disposition` | varchar(50) | attribute | What happened to the lot: Accept, Rework, Scrap or Return to Vendor. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_work_order

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `work_order_key` | varchar | key | Key of the work order: a hash, not a number. | must be filled |
| `product_key` | varchar | link | Key of the product this row refers to; -1 when the record has not arrived. |  |
| `location_key` | varchar | link | Key of the location this row refers to; -1 when the record has not arrived. |  |
| `supervisor_employee_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `planned_start_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `actual_end_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `total_actual_cost` | expression | calculated | TODO: describe |  |
| `cost_variance` | expression | calculated | TODO: describe |  |
| `yield_pct` | expression | calculated | TODO: describe |  |
| `schedule_variance_days` | expression | calculated | TODO: describe |  |
| `is_complete` | expression | calculated | TODO: describe |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `work_order_id` | varchar | business key | Business identifier of the work order: an instruction to make a quantity of a product. | must be filled |
| `work_order_number` | varchar(100) | attribute | Work order number as the planners see it. |  |
| `product_id` | varchar | link source | Product being made (matches product_id in the product feed). |  |
| `bom_id` | varchar | attribute | Bill of materials used (matches bom_id in the bill of materials feed). |  |
| `location_id` | varchar | link source | Plant or site making the product (matches location_id in the location feed). |  |
| `work_center_id` | varchar | attribute | Line, cell or work centre the order runs on. |  |
| `supervisor_employee_id` | varchar | link source | Employee who supervises the order (matches employee_id in the employee feed). |  |
| `order_type` | varchar(50) | attribute | Production, Rework, Maintenance or Prototype. |  |
| `status` | varchar(50) | attribute | Planned, Released, In Progress, Completed, Closed or Cancelled; other values go through the work_order_status code set. |  |
| `priority` | varchar(30) | attribute | Priority the planners gave the order. |  |
| `customer_order_id` | varchar | attribute | Customer order the work order is made for, when made to order. |  |
| `unit_of_measure` | varchar(30) | attribute | Unit the quantities are in. |  |
| `planned_quantity` | number(18,4) | attribute | Quantity the order is meant to make. | zero or more |
| `completed_quantity` | number(18,4) | attribute | Good quantity made so far. | zero or more |
| `scrapped_quantity` | number(18,4) | attribute | Quantity lost as scrap. | zero or more |
| `planned_start_date` | date | attribute | Date the order is planned to start. | not after planned_end_date |
| `planned_end_date` | date | attribute | Date the order is planned to finish. | not before planned_start_date |
| `actual_start_timestamp` | timestamp_ntz | attribute | When work started. | not after actual_end_timestamp |
| `actual_end_timestamp` | timestamp_ntz | attribute | When work finished; empty while open. | not before actual_start_timestamp |
| `labor_hours` | number(18,2) | attribute | Labour hours booked to the order. | zero or more |
| `machine_hours` | number(18,2) | attribute | Machine hours booked to the order. | zero or more |
| `downtime_hours` | number(18,2) | attribute | Hours the order was stopped, for breakdowns, waiting for material or changeovers. | zero or more |
| `material_cost` | number(18,2) | attribute | Cost of the material used. | zero or more |
| `labor_cost` | number(18,2) | attribute | Cost of the labour used. | zero or more |
| `overhead_cost` | number(18,2) | attribute | Overhead absorbed by the order. | zero or more |
| `standard_cost` | number(18,2) | attribute | What the order should have cost at standard. | zero or more |
| `currency_code` | varchar(3) | attribute | Currency of the costs (ISO 4217 code). |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
