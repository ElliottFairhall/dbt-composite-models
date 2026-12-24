# Food service data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_location_restaurant

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `location_restaurant_key` | varchar | key | Key of the location restaurant: a hash, not a number. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `location_id` | varchar | business key | Site the restaurant detail belongs to (matches location_id in the location feed). | must be filled |
| `service_style` | varchar(50) | attribute | Quick Service, Fast Casual, Casual Dining, Fine Dining, Cafe or Bar. |  |
| `seating_capacity` | number(6,0) | attribute | Number of seats. | zero or more |
| `has_outdoor_seating` | boolean | attribute | True when there is outdoor seating. |  |
| `has_drive_through` | boolean | attribute | True when there is a drive-through. |  |
| `has_delivery` | boolean | attribute | True when the site delivers. |  |
| `has_takeout` | boolean | attribute | True when the site sells takeaway. |  |
| `has_catering` | boolean | attribute | True when the site takes catering orders. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## dim_product_food

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `product_food_key` | varchar | key | Key of the product food: a hash, not a number. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `product_id` | varchar | business key | Product the food detail belongs to (matches product_id in the product feed). | must be filled |
| `menu` | varchar(100) | attribute | Menu the item is on, for example Breakfast, Main or Kids. |  |
| `menu_category` | varchar(100) | attribute | Menu section, for example Burgers, Salads or Drinks. |  |
| `menu_subcategory` | varchar(100) | attribute | Finer menu grouping. |  |
| `cuisine_type` | varchar(100) | attribute | Cuisine, for example Italian or Mexican. |  |
| `preparation_time_minutes` | number(5,0) | attribute | Minutes to prepare one serving. | zero or more |
| `serving_size` | varchar(100) | attribute | Serving as described on the menu. |  |
| `portion_weight_grams` | number(9,2) | attribute | Weight of one portion in grams. |  |
| `calories` | number(9,2) | attribute | Energy per serving in kilocalories. | zero or more |
| `protein_grams` | number(9,2) | attribute | Protein per serving in grams. | zero or more |
| `carbs_grams` | number(9,2) | attribute | Carbohydrate per serving in grams. | zero or more |
| `fat_grams` | number(9,2) | attribute | Fat per serving in grams. | zero or more |
| `sugar_grams` | number(9,2) | attribute | Sugar per serving in grams. | zero or more |
| `sodium_mg` | number(9,2) | attribute | Sodium per serving in milligrams. | zero or more |
| `is_vegetarian` | boolean | attribute | True when suitable for vegetarians. |  |
| `is_vegan` | boolean | attribute | True when suitable for vegans. |  |
| `is_gluten_free` | boolean | attribute | True when free of gluten. |  |
| `is_dairy_free` | boolean | attribute | True when free of dairy. |  |
| `is_nut_free` | boolean | attribute | True when free of nuts. |  |
| `allergen_info` | varchar | attribute | Allergens the item contains, as listed for customers. |  |
| `dietary_labels` | varchar | attribute | Other dietary labels, for example Halal, Kosher or Low Carb. |  |
| `available_dayparts` | varchar(255) | attribute | Dayparts the item is sold in, for example Breakfast, Lunch. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_food_safety_check

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `food_safety_check_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `location_key` | varchar | link | FK to DIM_LOCATION; -1 when unknown. |  |
| `employee_key` | varchar | link | FK to DIM_EMPLOYEE; -1 when unknown. |  |
| `checked_at_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `safety_check_id` | varchar | business key | Business identifier; part of the key of the food safety check. | must be filled |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `employee_id` | varchar | link source | Business identifier of the employee; used to find `employee_key`. |  |
| `checked_at` | timestamp_ntz | attribute | TODO: describe |  |
| `check_type` | varchar(100) | attribute | TODO: describe |  |
| `reading_value` | number(18,4) | attribute | TODO: describe |  |
| `is_passed` | boolean | attribute | TODO: describe |  |
| `corrective_action` | varchar(2000) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_order_table_service

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `table_service_order_key` | varchar | key | Key of the order food service: a hash, not a number. | must be filled |
| `server_employee_key` | varchar | link | Key of the employee this row refers to; -1 when the record has not arrived. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `order_id` | varchar | business key | Order the table service detail belongs to (matches order_id in the order feeds). | must be filled |
| `server_id` | varchar | link source | Employee who served the table (matches employee_id in the employee feed). |  |
| `table_number` | varchar(50) | attribute | Table the order was served at; empty for counter and takeaway orders. |  |
| `guest_count` | number(5,0) | attribute | Covers: guests served on the order. | zero or more |
| `prep_time_minutes` | number(9,2) | attribute | Minutes from the order reaching the kitchen to the food being ready. | zero or more |
| `wait_time_minutes` | number(9,2) | attribute | Minutes the guest waited from ordering to being served. | zero or more |
| `table_turnover_minutes` | number(9,2) | attribute | Minutes the table was occupied, from seating to leaving. | zero or more |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |

## fact_table_reservation

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `table_reservation_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `location_key` | varchar | link | FK to DIM_LOCATION; -1 when unknown. |  |
| `customer_key` | varchar | link | FK to DIM_CUSTOMER; -1 when unknown. |  |
| `reserved_at_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `reservation_id` | varchar | business key | Business identifier; part of the key of the table reservation. | must be filled |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `reserved_at` | timestamp_ntz | attribute | TODO: describe |  |
| `party_size` | number(5,0) | attribute | TODO: describe |  |
| `reservation_status` | varchar(50) | attribute | TODO: describe |  |
| `booking_channel` | varchar(50) | attribute | TODO: describe |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
