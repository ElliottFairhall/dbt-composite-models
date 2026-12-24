# Food service models

Last updated: 2026-12-23 · commit 28d0a157d

5 models. Back to the [index](index.md).

### dim_location_restaurant

Restaurant detail of a site: service style, seats, drive-through, delivery, takeaway and opening hours. One row per site; location_restaurant_key equals dim_location.location_durable_key. Built when the sectors var is unset or lists food_service. dbt composite model: Type 1 dimension; key location_restaurant_key is a hash of the business key (location_id); feed INTEGRATED_DB.REFERENCE_DATA.stg_dim_location_restaurant.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.REFERENCE_DATA.stg_dim_location_restaurant` |
| Key | `location_restaurant_key`, a hash of the business key |
| Business key | `location_id` |

Quality rules (warnings, from `meta.dq`): must be filled: `location_restaurant_key`, `location_id`; zero or more: `seating_capacity`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `location_restaurant_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `location_id` | varchar | business key |
| `service_style` | varchar(50) |  |
| `seating_capacity` | number(6,0) |  |
| `has_outdoor_seating` | boolean |  |
| `has_drive_through` | boolean |  |
| `has_delivery` | boolean |  |
| `has_takeout` | boolean |  |
| `has_catering` | boolean |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### dim_product_food

Food service detail of a product: menu, nutrition, allergens, dietary labels and seasonality. One row per product; product_food_key equals dim_product.product_durable_key. Built when the sectors var is unset or lists food_service. dbt composite model: Type 1 dimension; key product_food_key is a hash of the business key (product_id); feed INTEGRATED_DB.PRODUCTS.stg_dim_product_food.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PRODUCTS.stg_dim_product_food` |
| Key | `product_food_key`, a hash of the business key |
| Business key | `product_id` |

Quality rules (warnings, from `meta.dq`): must be filled: `product_food_key`, `product_id`; zero or more: `preparation_time_minutes`, `calories`, `protein_grams`, `carbs_grams`, `fat_grams`, `sugar_grams`, `sodium_mg`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `product_food_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `product_id` | varchar | business key |
| `menu` | varchar(100) |  |
| `menu_category` | varchar(100) |  |
| `menu_subcategory` | varchar(100) |  |
| `cuisine_type` | varchar(100) |  |
| `preparation_time_minutes` | number(5,0) |  |
| `serving_size` | varchar(100) |  |
| `portion_weight_grams` | number(9,2) |  |
| `calories` | number(9,2) |  |
| `protein_grams` | number(9,2) |  |
| `carbs_grams` | number(9,2) |  |
| `fat_grams` | number(9,2) |  |
| `sugar_grams` | number(9,2) |  |
| `sodium_mg` | number(9,2) |  |
| `is_vegetarian` | boolean |  |
| `is_vegan` | boolean |  |
| `is_gluten_free` | boolean |  |
| `is_dairy_free` | boolean |  |
| `is_nut_free` | boolean |  |
| `allergen_info` | varchar |  |
| `dietary_labels` | varchar |  |
| `available_dayparts` | varchar(255) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_food_safety_check

One row per temperature, cleaning or hygiene check at a site.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ORDERS.stg_fact_food_safety_check` |
| Key | `food_safety_check_key`, a hash of the grain |
| Grain | `safety_check_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_food_safety_monthly` |
| Joins to | `dim_employee`, `dim_location` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `employee_key` | `dim_employee` | employee_id | version in force at event time; domain `reference_data` |

Derived columns: `checked_at_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `food_safety_check_key`, `safety_check_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `food_safety_check_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `employee_key` | derived | added by the model |
| `checked_at_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `safety_check_id` | varchar | business key |
| `location_id` | varchar |  |
| `employee_id` | varchar |  |
| `checked_at` | timestamp_ntz |  |
| `check_type` | varchar(100) |  |
| `reading_value` | number(18,4) |  |
| `is_passed` | boolean |  |
| `corrective_action` | varchar(2000) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_order_table_service

Table service detail of an order: server, table, covers, kitchen and wait times and table turnover. One row per order; join order_id to the order lines. Built when the sectors var is unset or lists food_service. dbt composite model: Fact; key table_service_order_key is a hash of the grain (order_id); feed INTEGRATED_DB.ORDERS.stg_fact_order_table_service.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ORDERS.stg_fact_order_table_service` |
| Key | `table_service_order_key`, a hash of the grain |
| Grain | `order_id` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_employee` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `server_employee_key` | `dim_employee` | server_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `table_service_order_key`, `order_id`; zero or more: `guest_count`, `prep_time_minutes`, `wait_time_minutes`, `table_turnover_minutes`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `table_service_order_key` | derived | added by the model |
| `server_employee_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `order_id` | varchar | business key |
| `server_id` | varchar |  |
| `table_number` | varchar(50) |  |
| `guest_count` | number(5,0) |  |
| `prep_time_minutes` | number(9,2) |  |
| `wait_time_minutes` | number(9,2) |  |
| `table_turnover_minutes` | number(9,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>

### fact_table_reservation

One row per booking of a table.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ORDERS.stg_fact_table_reservation` |
| Key | `table_reservation_key`, a hash of the grain |
| Grain | `reservation_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_reservations_monthly` |
| Joins to | `dim_customer`, `dim_location` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |

Derived columns: `reserved_at_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `table_reservation_key`, `reservation_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `table_reservation_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `reserved_at_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `reservation_id` | varchar | business key |
| `location_id` | varchar |  |
| `customer_id` | varchar |  |
| `reserved_at` | timestamp_ntz |  |
| `party_size` | number(5,0) |  |
| `reservation_status` | varchar(50) |  |
| `booking_channel` | varchar(50) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>
