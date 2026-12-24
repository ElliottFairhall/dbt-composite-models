# Products models

Last updated: 2026-12-23 · commit 28d0a157d

7 models. Back to the [index](index.md).

### dim_budget

Dimension table for defining budget scenarios and periods. dbt composite model: Type 1 dimension; key budget_key is a hash of the business key (budget_name, start_date); feed INTEGRATED_DB.PRODUCTS.stg_dim_budget.

| | |
| --- | --- |
| Kind | Type 1 dimension (one current row per record, overwritten when the record changes) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PRODUCTS.stg_dim_budget` |
| Key | `budget_key`, a hash of the business key |
| Business key | `budget_name`, `start_date` |
| Joined from | `fact_budget_daily` |

Quality rules (warnings, from `meta.dq`): must be filled: `budget_key`, `budget_name`, `start_date`; `start_date` not after `end_date`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `budget_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `budget_name` | varchar(100) | business key |
| `start_date` | date | business key |
| `end_date` | date |  |
| `status` | varchar(20) |  |
| `created_by` | varchar(100) |  |
| `created_timestamp` | timestamp_ntz |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |

</details>

### dim_product

Product/menu item dimension (SCD2) including hierarchy, pricing, nutrition, and availability. ENHANCED: Unified product catalog with e-commerce attributes for omnichannel management. Supports product variants, SEO, shipping, online/in-store availability, and cross-channel inventory. SCD2 tracks price changes, availability status, and attribute updates. dbt composite model: Type 2 dimension; key product_key is a hash of the business key (product_id); feed INTEGRATED_DB.PRODUCTS.stg_dim_product.

| | |
| --- | --- |
| Kind | Type 2 dimension (one row per version, so facts find the version in force at event time) |
| Materialisation | table |
| Feed | `INTEGRATED_DB.PRODUCTS.stg_dim_product` |
| Key | `product_key`, a hash of the business key |
| Business key | `product_id` |
| History table | `ods_product` |
| Durable key | `product_durable_key`, the same for every version |
| Reports reading it | `dt_demand_forecast_monthly`, `dt_inventory_health_daily`, `dt_inventory_status`, `dt_price_list_current` |
| Joined from | `dim_bill_of_material`, `dim_opportunity`, `fact_abandoned_cart`, `fact_ar_invoice`, `fact_demand_forecast`, `fact_inventory`, `fact_inventory_transaction`, `fact_order`, `fact_price`, `fact_purchase_order`, `fact_quality_inspection`, `fact_quote`, `fact_receiving`, `fact_revenue_schedule`, `fact_shipment`, `fact_support_ticket`, `fact_web_event`, `fact_work_order` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `parent_product_key` | `dim_product` (durable key) | parent_product_id | parent or manager |

Quality rules (warnings, from `meta.dq`): must be filled: `product_key`, `product_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `product_key` | derived | added by the model |
| `parent_product_key` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `product_id` | varchar | business key |
| `product_name` | varchar(255) |  |
| `product_description` | string |  |
| `product_type` | varchar(50) |  |
| `category_level_1` | varchar(255) |  |
| `category_level_2` | varchar(255) |  |
| `category_level_3` | varchar(255) |  |
| `brand` | varchar(255) |  |
| `item_type` | varchar(50) |  |
| `unit_of_measure` | varchar(20) |  |
| `standard_cost` | number(18,4) |  |
| `base_price` | number(10,2) |  |
| `cost_of_goods` | number(10,2) |  |
| `profit_margin_pct` | number(5,2) |  |
| `price_tier` | varchar(20) |  |
| `is_active` | boolean |  |
| `is_seasonal` | boolean |  |
| `seasonal_start_month` | number(2,0) |  |
| `seasonal_end_month` | number(2,0) |  |
| `discontinued_date` | date |  |
| `popularity_rank` | number(6,0) |  |
| `is_signature_item` | boolean |  |
| `is_new_item` | boolean |  |
| `launch_date` | date |  |
| `ecommerce_sku` | varchar(255) |  |
| `barcode_upc` | varchar(50) |  |
| `barcode_type` | varchar(20) |  |
| `weight_lbs` | number(10,4) |  |
| `weight_grams` | number(10,2) |  |
| `package_length_inches` | number(8,2) |  |
| `package_width_inches` | number(8,2) |  |
| `package_height_inches` | number(8,2) |  |
| `requires_shipping` | boolean |  |
| `seo_title` | varchar(255) |  |
| `seo_description` | varchar |  |
| `seo_url_handle` | varchar(500) |  |
| `inventory_policy` | varchar(50) |  |
| `inventory_tracked` | boolean |  |
| `inventory_quantity` | number(18,0) |  |
| `low_stock_threshold` | number(18,0) |  |
| `is_taxable` | boolean |  |
| `tax_code` | varchar(50) |  |
| `hsn_code` | varchar(50) |  |
| `country_of_origin` | varchar(3) |  |
| `product_image_url` | varchar |  |
| `product_image_urls` | variant |  |
| `product_video_url` | varchar |  |
| `product_tags` | variant |  |
| `has_variants` | boolean |  |
| `variant_option_1_name` | varchar(100) |  |
| `variant_option_1_value` | varchar(255) |  |
| `variant_option_2_name` | varchar(100) |  |
| `variant_option_2_value` | varchar(255) |  |
| `variant_option_3_name` | varchar(100) |  |
| `variant_option_3_value` | varchar(255) |  |
| `parent_product_id` | varchar |  |
| `is_available_online` | boolean |  |
| `is_available_in_store` | boolean |  |
| `online_only` | boolean |  |
| `in_store_only` | boolean |  |
| `online_price` | number(10,2) |  |
| `compare_at_price` | number(10,2) |  |
| `total_units_sold_online` | number(18,0) |  |
| `total_revenue_online` | number(18,2) |  |
| `online_conversion_rate_pct` | number(5,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `attributes` | variant |  |
| `batch_id` | varchar |  |

</details>

### fact_budget_daily

Fact table for daily budget targets by location and category. dbt composite model: Fact; key budget_daily_key is a hash of the grain (budget_name, budget_start_date, location_id, date_key, category); feed INTEGRATED_DB.PRODUCTS.stg_fact_budget_daily.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PRODUCTS.stg_fact_budget_daily` |
| Key | `budget_daily_key`, a hash of the grain |
| Grain | `budget_name`, `budget_start_date`, `location_id`, `date_key`, `category` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_budget_vs_actual` |
| Joins to | `dim_budget`, `dim_location` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `budget_key` | `dim_budget` | budget_name, budget_start_date | domain `products` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `budget_daily_key`, `budget_name`, `budget_start_date`, `location_id`, `date_key`, `category`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `budget_daily_key` | derived | added by the model |
| `budget_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `budget_name` | varchar | business key |
| `location_id` | varchar | business key |
| `date_key` | number(8,0) | business key |
| `category` | varchar(50) | business key |
| `target_revenue` | number(12,2) |  |
| `target_cost` | number(12,2) |  |
| `target_margin` | number(12,2) |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `batch_id` | varchar |  |
| `budget_start_date` | date | business key |

</details>

### fact_inventory

Daily snapshot fact recording stock levels movements and status per product location. dbt composite model: Fact; key inventory_key is a hash of the grain (product_id, location_id, date_key); feed INTEGRATED_DB.PRODUCTS.stg_fact_inventory.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PRODUCTS.stg_fact_inventory` |
| Key | `inventory_key`, a hash of the grain |
| Grain | `product_id`, `location_id`, `date_key` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_inventory_health`, `dt_inventory_health_daily`, `dt_inventory_status`, `dt_inventory_turnover_weekly`, `dt_inventory_vs_orders`, `view_supply_chain_risk`, `vw_stg_inventory` |
| Joins to | `dim_location`, `dim_product` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |

Derived columns: `date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `inventory_key`, `product_id`, `location_id`, `date_key`; zero or more: `reorder_quantity`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `inventory_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `product_id` | varchar | business key |
| `location_id` | varchar | business key |
| `date_key` | number(8,0) | business key |
| `snapshot_date` | date |  |
| `beginning_inventory_qty` | number(12,2) |  |
| `received_qty` | number(12,2) |  |
| `sold_qty` | number(12,2) |  |
| `waste_qty` | number(12,2) |  |
| `transferred_out_qty` | number(12,2) |  |
| `transferred_in_qty` | number(12,2) |  |
| `ending_inventory_qty` | number(12,2) |  |
| `unit_cost` | number(10,2) |  |
| `beginning_inventory_value` | number(15,2) |  |
| `ending_inventory_value` | number(15,2) |  |
| `reorder_point` | number(12,2) |  |
| `reorder_quantity` | number(12,2) |  |
| `is_below_reorder_point` | boolean |  |
| `days_of_supply` | number(5,1) |  |
| `stock_status` | varchar(20) |  |
| `is_out_of_stock` | boolean |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_price

One row per price of a product on a price list, with the dates it applies.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.PRODUCTS.stg_fact_price` |
| Key | `price_key`, a hash of the grain |
| Grain | `price_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_price_list_current` |
| Joins to | `dim_currency`, `dim_product` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |

Derived columns: `valid_from_date_key`, `valid_to_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `price_key`, `price_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `price_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `valid_from_date_key` | derived | added by the model |
| `valid_to_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `price_id` | varchar | business key |
| `price_list_id` | varchar |  |
| `price_list_name` | varchar(255) |  |
| `product_id` | varchar |  |
| `currency_id` | varchar |  |
| `minimum_quantity` | number(18,4) |  |
| `unit_price` | number(18,2) |  |
| `valid_from_date` | date |  |
| `valid_to_date` | date |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### ods_product

History of the product: every version of each record, kept by the SCD2 materialisation and never rebuilt. dbt composite model: history table; reads stg_product.

| | |
| --- | --- |
| Kind | History table (every version of each record, kept by the SCD2 materialisation; never rebuilt) |
| Materialisation | scd2 |
| Reads | `stg_product` |

### stg_product

Staging view of product: the feed with its column names and types fixed, before history is kept.

| | |
| --- | --- |
| Kind | Staging view (the feed with its column names and types fixed, before history is kept) |
| Materialisation | view |
| Feed | `INTEGRATED_DB.PRODUCTS.stg_dim_product` |
| Business key | `product_id` |
| Left out of history | `load_timestamp`, `record_created_timestamp`, `batch_id` |

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `product_id` | varchar | business key |
| `product_name` | varchar(255) |  |
| `product_description` | string |  |
| `product_type` | varchar(50) |  |
| `category_level_1` | varchar(255) |  |
| `category_level_2` | varchar(255) |  |
| `category_level_3` | varchar(255) |  |
| `brand` | varchar(255) |  |
| `item_type` | varchar(50) |  |
| `unit_of_measure` | varchar(20) |  |
| `standard_cost` | number(18,4) |  |
| `base_price` | number(10,2) |  |
| `cost_of_goods` | number(10,2) |  |
| `profit_margin_pct` | number(5,2) |  |
| `price_tier` | varchar(20) |  |
| `is_active` | boolean |  |
| `is_seasonal` | boolean |  |
| `seasonal_start_month` | number(2,0) |  |
| `seasonal_end_month` | number(2,0) |  |
| `discontinued_date` | date |  |
| `popularity_rank` | number(6,0) |  |
| `is_signature_item` | boolean |  |
| `is_new_item` | boolean |  |
| `launch_date` | date |  |
| `ecommerce_sku` | varchar(255) |  |
| `barcode_upc` | varchar(50) |  |
| `barcode_type` | varchar(20) |  |
| `weight_lbs` | number(10,4) |  |
| `weight_grams` | number(10,2) |  |
| `package_length_inches` | number(8,2) |  |
| `package_width_inches` | number(8,2) |  |
| `package_height_inches` | number(8,2) |  |
| `requires_shipping` | boolean |  |
| `seo_title` | varchar(255) |  |
| `seo_description` | varchar |  |
| `seo_url_handle` | varchar(500) |  |
| `inventory_policy` | varchar(50) |  |
| `inventory_tracked` | boolean |  |
| `inventory_quantity` | number(18,0) |  |
| `low_stock_threshold` | number(18,0) |  |
| `is_taxable` | boolean |  |
| `tax_code` | varchar(50) |  |
| `hsn_code` | varchar(50) |  |
| `country_of_origin` | varchar(3) |  |
| `product_image_url` | varchar |  |
| `product_image_urls` | variant |  |
| `product_video_url` | varchar |  |
| `product_tags` | variant |  |
| `has_variants` | boolean |  |
| `variant_option_1_name` | varchar(100) |  |
| `variant_option_1_value` | varchar(255) |  |
| `variant_option_2_name` | varchar(100) |  |
| `variant_option_2_value` | varchar(255) |  |
| `variant_option_3_name` | varchar(100) |  |
| `variant_option_3_value` | varchar(255) |  |
| `parent_product_id` | varchar |  |
| `is_available_online` | boolean |  |
| `is_available_in_store` | boolean |  |
| `online_only` | boolean |  |
| `in_store_only` | boolean |  |
| `online_price` | number(10,2) |  |
| `compare_at_price` | number(10,2) |  |
| `total_units_sold_online` | number(18,0) |  |
| `total_revenue_online` | number(18,2) |  |
| `online_conversion_rate_pct` | number(5,2) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `attributes` | variant |  |
| `batch_id` | varchar |  |

</details>
