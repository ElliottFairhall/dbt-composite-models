# Food service source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_location_restaurant

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `location_restaurant_key` | varchar | derived | md5 of the business key (location_id); -1 when any part is null. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_location_restaurant.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_location_restaurant.is_deleted | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_dim_location_restaurant.location_id | Passed through from the latest row. |  | new |
| `service_style` | varchar(50) | stg_dim_location_restaurant.service_style | Passed through from the latest row. |  | new |
| `seating_capacity` | number(6,0) | stg_dim_location_restaurant.seating_capacity | Passed through from the latest row. |  | new |
| `has_outdoor_seating` | boolean | stg_dim_location_restaurant.has_outdoor_seating | Passed through from the latest row. |  | new |
| `has_drive_through` | boolean | stg_dim_location_restaurant.has_drive_through | Passed through from the latest row. |  | new |
| `has_delivery` | boolean | stg_dim_location_restaurant.has_delivery | Passed through from the latest row. |  | new |
| `has_takeout` | boolean | stg_dim_location_restaurant.has_takeout | Passed through from the latest row. |  | new |
| `has_catering` | boolean | stg_dim_location_restaurant.has_catering | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_location_restaurant.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_location_restaurant.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_dim_location_restaurant.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_dim_location_restaurant.batch_id | Passed through from the latest row. |  | staging only |

## dim_product_food

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `product_food_key` | varchar | derived | md5 of the business key (product_id); -1 when any part is null. |  | new |
| `load_timestamp` | timestamp_ntz | stg_dim_product_food.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_product_food.is_deleted | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_dim_product_food.product_id | Passed through from the latest row. |  | new |
| `menu` | varchar(100) | stg_dim_product_food.menu | Passed through from the latest row. |  | new |
| `menu_category` | varchar(100) | stg_dim_product_food.menu_category | Passed through from the latest row. |  | new |
| `menu_subcategory` | varchar(100) | stg_dim_product_food.menu_subcategory | Passed through from the latest row. |  | new |
| `cuisine_type` | varchar(100) | stg_dim_product_food.cuisine_type | Passed through from the latest row. |  | new |
| `preparation_time_minutes` | number(5,0) | stg_dim_product_food.preparation_time_minutes | Passed through from the latest row. |  | new |
| `serving_size` | varchar(100) | stg_dim_product_food.serving_size | Passed through from the latest row. |  | new |
| `portion_weight_grams` | number(9,2) | stg_dim_product_food.portion_weight_grams | Passed through from the latest row. |  | new |
| `calories` | number(9,2) | stg_dim_product_food.calories | Passed through from the latest row. |  | new |
| `protein_grams` | number(9,2) | stg_dim_product_food.protein_grams | Passed through from the latest row. |  | new |
| `carbs_grams` | number(9,2) | stg_dim_product_food.carbs_grams | Passed through from the latest row. |  | new |
| `fat_grams` | number(9,2) | stg_dim_product_food.fat_grams | Passed through from the latest row. |  | new |
| `sugar_grams` | number(9,2) | stg_dim_product_food.sugar_grams | Passed through from the latest row. |  | new |
| `sodium_mg` | number(9,2) | stg_dim_product_food.sodium_mg | Passed through from the latest row. |  | new |
| `is_vegetarian` | boolean | stg_dim_product_food.is_vegetarian | Passed through from the latest row. |  | new |
| `is_vegan` | boolean | stg_dim_product_food.is_vegan | Passed through from the latest row. |  | new |
| `is_gluten_free` | boolean | stg_dim_product_food.is_gluten_free | Passed through from the latest row. |  | new |
| `is_dairy_free` | boolean | stg_dim_product_food.is_dairy_free | Passed through from the latest row. |  | new |
| `is_nut_free` | boolean | stg_dim_product_food.is_nut_free | Passed through from the latest row. |  | new |
| `allergen_info` | varchar | stg_dim_product_food.allergen_info | Passed through from the latest row. |  | new |
| `dietary_labels` | varchar | stg_dim_product_food.dietary_labels | Passed through from the latest row. |  | new |
| `available_dayparts` | varchar(255) | stg_dim_product_food.available_dayparts | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_dim_product_food.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_product_food.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_dim_product_food.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_dim_product_food.batch_id | Passed through from the latest row. |  | staging only |

## fact_food_safety_check

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `food_safety_check_key` | varchar | derived | md5 of the grain (safety_check_id); empty parts allowed. |  | new |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. |  | new |
| `employee_key` | varchar | derived | Hash of feed employee_id finds the `dim_employee` version in force at the event time; -1 when it has not arrived. |  | new |
| `checked_at_key` | integer | derived | YYYYMMDD of feed checked_at. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_food_safety_check.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_food_safety_check.is_deleted | Passed through from the latest row. |  | new |
| `safety_check_id` | varchar | stg_fact_food_safety_check.safety_check_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_food_safety_check.location_id | Passed through from the latest row. |  | new |
| `employee_id` | varchar | stg_fact_food_safety_check.employee_id | Passed through from the latest row. |  | new |
| `checked_at` | timestamp_ntz | stg_fact_food_safety_check.checked_at | Passed through from the latest row. |  | new |
| `check_type` | varchar(100) | stg_fact_food_safety_check.check_type | Passed through from the latest row. |  | new |
| `reading_value` | number(18,4) | stg_fact_food_safety_check.reading_value | Passed through from the latest row. |  | new |
| `is_passed` | boolean | stg_fact_food_safety_check.is_passed | Passed through from the latest row. |  | new |
| `corrective_action` | varchar(2000) | stg_fact_food_safety_check.corrective_action | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_food_safety_check.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_food_safety_check.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_food_safety_check.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_food_safety_check.batch_id | Passed through from the latest row. |  | staging only |

## fact_order_table_service

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `table_service_order_key` | varchar | derived | md5 of the grain (order_id); empty parts allowed. |  | new |
| `server_employee_key` | varchar | derived | Hash of feed server_id finds the `dim_employee` current version; -1 when it has not arrived. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_order_table_service.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_order_table_service.is_deleted | Passed through from the latest row. |  | new |
| `order_id` | varchar | stg_fact_order_table_service.order_id | Passed through from the latest row. |  | new |
| `server_id` | varchar | stg_fact_order_table_service.server_id | Passed through from the latest row. |  | new |
| `table_number` | varchar(50) | stg_fact_order_table_service.table_number | Passed through from the latest row. |  | new |
| `guest_count` | number(5,0) | stg_fact_order_table_service.guest_count | Passed through from the latest row. |  | new |
| `prep_time_minutes` | number(9,2) | stg_fact_order_table_service.prep_time_minutes | Passed through from the latest row. |  | new |
| `wait_time_minutes` | number(9,2) | stg_fact_order_table_service.wait_time_minutes | Passed through from the latest row. |  | new |
| `table_turnover_minutes` | number(9,2) | stg_fact_order_table_service.table_turnover_minutes | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_order_table_service.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_order_table_service.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_order_table_service.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_order_table_service.batch_id | Passed through from the latest row. |  | staging only |

## fact_table_reservation

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `table_reservation_key` | varchar | derived | md5 of the grain (reservation_id); empty parts allowed. |  | new |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. |  | new |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. |  | new |
| `reserved_at_key` | integer | derived | YYYYMMDD of feed reserved_at. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_table_reservation.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_table_reservation.is_deleted | Passed through from the latest row. |  | new |
| `reservation_id` | varchar | stg_fact_table_reservation.reservation_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_table_reservation.location_id | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_table_reservation.customer_id | Passed through from the latest row. |  | new |
| `reserved_at` | timestamp_ntz | stg_fact_table_reservation.reserved_at | Passed through from the latest row. |  | new |
| `party_size` | number(5,0) | stg_fact_table_reservation.party_size | Passed through from the latest row. |  | new |
| `reservation_status` | varchar(50) | stg_fact_table_reservation.reservation_status | Passed through from the latest row. |  | new |
| `booking_channel` | varchar(50) | stg_fact_table_reservation.booking_channel | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_table_reservation.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_table_reservation.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_table_reservation.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_table_reservation.batch_id | Passed through from the latest row. |  | staging only |
