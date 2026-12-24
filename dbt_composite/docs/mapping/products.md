# Products source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## dim_budget

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `budget_key` | varchar | derived | md5 of the business key (budget_name, start_date); -1 when any part is null. | BUDGET_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_budget.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_dim_budget.is_deleted | Passed through from the latest row. |  | new |
| `budget_name` | varchar(100) | stg_dim_budget.budget_name | Passed through from the latest row. | BUDGET_NAME | same |
| `start_date` | date | stg_dim_budget.start_date | Passed through from the latest row. | START_DATE | same |
| `end_date` | date | stg_dim_budget.end_date | Passed through from the latest row. | END_DATE | same |
| `status` | varchar(20) | stg_dim_budget.status | Passed through from the latest row. | STATUS | same |
| `created_by` | varchar(100) | stg_dim_budget.created_by | Passed through from the latest row. | CREATED_BY | same |
| `created_timestamp` | timestamp_ntz | stg_dim_budget.created_timestamp | Passed through from the latest row. | CREATED_TIMESTAMP | same |
| `loaded_timestamp` | timestamp_ntz | stg_dim_budget.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `batch_id` | varchar | stg_dim_budget.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## dim_product

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `product_key` | varchar | derived | md5 of the version's row key and its valid_from. | PRODUCT_KEY | was a number; now a text hash |
| `product_durable_key` | varchar | derived | md5 of the business key (product_id). |  | new |
| `effective_from` | timestamp_ntz | derived | valid_from; the first version is opened back to 1900-01-01. |  | new |
| `effective_to` | timestamp_ntz | derived | valid_to. |  | new |
| `is_current` | boolean | derived | True for the open version. | IS_CURRENT | same |
| `effective_from_date` | date | derived | Date of valid_from. | EFFECTIVE_FROM_DATE | same |
| `effective_to_date` | date | derived | Day before valid_to; null while current. | EFFECTIVE_TO_DATE | same |
| `md5_hash` | varchar | derived | The history table's hash_diff. | MD5_HASH | type was varchar(32) |
| `parent_product_key` | varchar | derived | Hash of feed parent_product_id gives the parent's durable key. | PARENT_PRODUCT_KEY | was a number; now a text hash |
| `load_timestamp` | timestamp_ntz | stg_dim_product.load_timestamp | Passed through from the version's history row. | LOAD_TIMESTAMP | same |
| `is_deleted` | boolean | stg_dim_product.is_deleted | Passed through from the version's history row. |  | new |
| `product_id` | varchar | stg_dim_product.product_id | Passed through from the version's history row. | PRODUCT_ID | type was varchar(50) |
| `product_name` | varchar(255) | stg_dim_product.product_name | Passed through from the version's history row. | PRODUCT_NAME | same |
| `product_description` | string | stg_dim_product.product_description | Passed through from the version's history row. | PRODUCT_DESCRIPTION | same |
| `product_type` | varchar(50) | stg_dim_product.product_type | Passed through from the version's history row. | PRODUCT_TYPE | same |
| `category_level_1` | varchar(255) | stg_dim_product.category_level_1 | Passed through from the version's history row. |  | new |
| `category_level_2` | varchar(255) | stg_dim_product.category_level_2 | Passed through from the version's history row. |  | new |
| `category_level_3` | varchar(255) | stg_dim_product.category_level_3 | Passed through from the version's history row. |  | new |
| `brand` | varchar(255) | stg_dim_product.brand | Passed through from the version's history row. |  | new |
| `item_type` | varchar(50) | stg_dim_product.item_type | Passed through from the version's history row. |  | new |
| `unit_of_measure` | varchar(20) | stg_dim_product.unit_of_measure | Passed through from the version's history row. |  | new |
| `standard_cost` | number(18,4) | stg_dim_product.standard_cost | Passed through from the version's history row. |  | new |
| `base_price` | number(10,2) | stg_dim_product.base_price | Passed through from the version's history row. | BASE_PRICE | same |
| `cost_of_goods` | number(10,2) | stg_dim_product.cost_of_goods | Passed through from the version's history row. | COST_OF_GOODS | same |
| `profit_margin_pct` | number(5,2) | stg_dim_product.profit_margin_pct | Passed through from the version's history row. | PROFIT_MARGIN_PCT | same |
| `price_tier` | varchar(20) | stg_dim_product.price_tier | Passed through from the version's history row. | PRICE_TIER | same |
| `is_active` | boolean | stg_dim_product.is_active | Passed through from the version's history row. | IS_ACTIVE | same |
| `is_seasonal` | boolean | stg_dim_product.is_seasonal | Passed through from the version's history row. | IS_SEASONAL | same |
| `seasonal_start_month` | number(2,0) | stg_dim_product.seasonal_start_month | Passed through from the version's history row. | SEASONAL_START_MONTH | same |
| `seasonal_end_month` | number(2,0) | stg_dim_product.seasonal_end_month | Passed through from the version's history row. | SEASONAL_END_MONTH | same |
| `discontinued_date` | date | stg_dim_product.discontinued_date | Passed through from the version's history row. | DISCONTINUED_DATE | same |
| `popularity_rank` | number(6,0) | stg_dim_product.popularity_rank | Passed through from the version's history row. | POPULARITY_RANK | same |
| `is_signature_item` | boolean | stg_dim_product.is_signature_item | Passed through from the version's history row. | IS_SIGNATURE_ITEM | same |
| `is_new_item` | boolean | stg_dim_product.is_new_item | Passed through from the version's history row. | IS_NEW_ITEM | same |
| `launch_date` | date | stg_dim_product.launch_date | Passed through from the version's history row. | LAUNCH_DATE | same |
| `ecommerce_sku` | varchar(255) | stg_dim_product.ecommerce_sku | Passed through from the version's history row. | ECOMMERCE_SKU | same |
| `barcode_upc` | varchar(50) | stg_dim_product.barcode_upc | Passed through from the version's history row. | BARCODE_UPC | same |
| `barcode_type` | varchar(20) | stg_dim_product.barcode_type | Passed through from the version's history row. | BARCODE_TYPE | same |
| `weight_lbs` | number(10,4) | stg_dim_product.weight_lbs | Passed through from the version's history row. | WEIGHT_LBS | same |
| `weight_grams` | number(10,2) | stg_dim_product.weight_grams | Passed through from the version's history row. | WEIGHT_GRAMS | same |
| `package_length_inches` | number(8,2) | stg_dim_product.package_length_inches | Passed through from the version's history row. | PACKAGE_LENGTH_INCHES | same |
| `package_width_inches` | number(8,2) | stg_dim_product.package_width_inches | Passed through from the version's history row. | PACKAGE_WIDTH_INCHES | same |
| `package_height_inches` | number(8,2) | stg_dim_product.package_height_inches | Passed through from the version's history row. | PACKAGE_HEIGHT_INCHES | same |
| `requires_shipping` | boolean | stg_dim_product.requires_shipping | Passed through from the version's history row. | REQUIRES_SHIPPING | same |
| `seo_title` | varchar(255) | stg_dim_product.seo_title | Passed through from the version's history row. | SEO_TITLE | same |
| `seo_description` | varchar | stg_dim_product.seo_description | Passed through from the version's history row. | SEO_DESCRIPTION | same |
| `seo_url_handle` | varchar(500) | stg_dim_product.seo_url_handle | Passed through from the version's history row. | SEO_URL_HANDLE | same |
| `inventory_policy` | varchar(50) | stg_dim_product.inventory_policy | Passed through from the version's history row. | INVENTORY_POLICY | same |
| `inventory_tracked` | boolean | stg_dim_product.inventory_tracked | Passed through from the version's history row. | INVENTORY_TRACKED | same |
| `inventory_quantity` | number(18,0) | stg_dim_product.inventory_quantity | Passed through from the version's history row. | INVENTORY_QUANTITY | same |
| `low_stock_threshold` | number(18,0) | stg_dim_product.low_stock_threshold | Passed through from the version's history row. | LOW_STOCK_THRESHOLD | same |
| `is_taxable` | boolean | stg_dim_product.is_taxable | Passed through from the version's history row. | IS_TAXABLE | same |
| `tax_code` | varchar(50) | stg_dim_product.tax_code | Passed through from the version's history row. | TAX_CODE | same |
| `hsn_code` | varchar(50) | stg_dim_product.hsn_code | Passed through from the version's history row. | HSN_CODE | same |
| `country_of_origin` | varchar(3) | stg_dim_product.country_of_origin | Passed through from the version's history row. | COUNTRY_OF_ORIGIN | same |
| `product_image_url` | varchar | stg_dim_product.product_image_url | Passed through from the version's history row. | PRODUCT_IMAGE_URL | same |
| `product_image_urls` | variant | stg_dim_product.product_image_urls | Passed through from the version's history row. | PRODUCT_IMAGE_URLS | same |
| `product_video_url` | varchar | stg_dim_product.product_video_url | Passed through from the version's history row. | PRODUCT_VIDEO_URL | same |
| `product_tags` | variant | stg_dim_product.product_tags | Passed through from the version's history row. | PRODUCT_TAGS | same |
| `has_variants` | boolean | stg_dim_product.has_variants | Passed through from the version's history row. | HAS_VARIANTS | same |
| `variant_option_1_name` | varchar(100) | stg_dim_product.variant_option_1_name | Passed through from the version's history row. | VARIANT_OPTION_1_NAME | same |
| `variant_option_1_value` | varchar(255) | stg_dim_product.variant_option_1_value | Passed through from the version's history row. | VARIANT_OPTION_1_VALUE | same |
| `variant_option_2_name` | varchar(100) | stg_dim_product.variant_option_2_name | Passed through from the version's history row. | VARIANT_OPTION_2_NAME | same |
| `variant_option_2_value` | varchar(255) | stg_dim_product.variant_option_2_value | Passed through from the version's history row. | VARIANT_OPTION_2_VALUE | same |
| `variant_option_3_name` | varchar(100) | stg_dim_product.variant_option_3_name | Passed through from the version's history row. | VARIANT_OPTION_3_NAME | same |
| `variant_option_3_value` | varchar(255) | stg_dim_product.variant_option_3_value | Passed through from the version's history row. | VARIANT_OPTION_3_VALUE | same |
| `parent_product_id` | varchar | stg_dim_product.parent_product_id | Passed through from the version's history row. |  | new |
| `is_available_online` | boolean | stg_dim_product.is_available_online | Passed through from the version's history row. | IS_AVAILABLE_ONLINE | same |
| `is_available_in_store` | boolean | stg_dim_product.is_available_in_store | Passed through from the version's history row. | IS_AVAILABLE_IN_STORE | same |
| `online_only` | boolean | stg_dim_product.online_only | Passed through from the version's history row. | ONLINE_ONLY | same |
| `in_store_only` | boolean | stg_dim_product.in_store_only | Passed through from the version's history row. | IN_STORE_ONLY | same |
| `online_price` | number(10,2) | stg_dim_product.online_price | Passed through from the version's history row. | ONLINE_PRICE | same |
| `compare_at_price` | number(10,2) | stg_dim_product.compare_at_price | Passed through from the version's history row. | COMPARE_AT_PRICE | same |
| `total_units_sold_online` | number(18,0) | stg_dim_product.total_units_sold_online | Passed through from the version's history row. | TOTAL_UNITS_SOLD_ONLINE | same |
| `total_revenue_online` | number(18,2) | stg_dim_product.total_revenue_online | Passed through from the version's history row. | TOTAL_REVENUE_ONLINE | same |
| `online_conversion_rate_pct` | number(5,2) | stg_dim_product.online_conversion_rate_pct | Passed through from the version's history row. | ONLINE_CONVERSION_RATE_PCT | same |
| `record_created_timestamp` | timestamp_ntz | stg_dim_product.record_created_timestamp | Passed through from the version's history row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_dim_product.record_updated_timestamp | Passed through from the version's history row. | RECORD_UPDATED_TIMESTAMP | same |
| `attributes` | variant | stg_dim_product.attributes | Passed through from the version's history row. |  | new |
| `batch_id` | varchar | stg_dim_product.batch_id | Passed through from the version's history row. | BATCH_ID | type was number(38,0) |

## fact_budget_daily

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `budget_daily_key` | varchar | derived | md5 of the grain (budget_name, budget_start_date, location_id, date_key, category); empty parts allowed. | BUDGET_DAILY_KEY | was a number; now a text hash |
| `budget_key` | varchar | derived | Hash of feed budget_name, budget_start_date matches `dim_budget.budget_key`; -1 when it has not arrived. | BUDGET_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` current version; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_budget_daily.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_budget_daily.is_deleted | Passed through from the latest row. |  | new |
| `budget_name` | varchar | stg_fact_budget_daily.budget_name | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_budget_daily.location_id | Passed through from the latest row. |  | new |
| `date_key` | number(8,0) | stg_fact_budget_daily.date_key | Passed through from the latest row. | DATE_KEY | same |
| `category` | varchar(50) | stg_fact_budget_daily.category | Passed through from the latest row. | CATEGORY | same |
| `target_revenue` | number(12,2) | stg_fact_budget_daily.target_revenue | Passed through from the latest row. | TARGET_REVENUE | same |
| `target_cost` | number(12,2) | stg_fact_budget_daily.target_cost | Passed through from the latest row. | TARGET_COST | same |
| `target_margin` | number(12,2) | stg_fact_budget_daily.target_margin | Passed through from the latest row. | TARGET_MARGIN | same |
| `loaded_timestamp` | timestamp_ntz | stg_fact_budget_daily.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `batch_id` | varchar | stg_fact_budget_daily.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
| `budget_start_date` | date | stg_fact_budget_daily.budget_start_date | Passed through from the latest row. |  | new |

## fact_inventory

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `inventory_key` | varchar | derived | md5 of the grain (product_id, location_id, date_key); empty parts allowed. | INVENTORY_KEY | was a number; now a text hash |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. | PRODUCT_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `date_key` | integer | derived | YYYYMMDD of feed snapshot_date. | DATE_KEY | type was number(8,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_inventory.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_inventory.is_deleted | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_inventory.product_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_inventory.location_id | Passed through from the latest row. |  | new |
| `date_key` | number(8,0) | stg_fact_inventory.date_key | Passed through from the latest row. | DATE_KEY | same |
| `snapshot_date` | date | stg_fact_inventory.snapshot_date | Passed through from the latest row. | SNAPSHOT_DATE | same |
| `beginning_inventory_qty` | number(12,2) | stg_fact_inventory.beginning_inventory_qty | Passed through from the latest row. | BEGINNING_INVENTORY_QTY | same |
| `received_qty` | number(12,2) | stg_fact_inventory.received_qty | Passed through from the latest row. | RECEIVED_QTY | same |
| `sold_qty` | number(12,2) | stg_fact_inventory.sold_qty | Passed through from the latest row. | SOLD_QTY | same |
| `waste_qty` | number(12,2) | stg_fact_inventory.waste_qty | Passed through from the latest row. | WASTE_QTY | same |
| `transferred_out_qty` | number(12,2) | stg_fact_inventory.transferred_out_qty | Passed through from the latest row. | TRANSFERRED_OUT_QTY | same |
| `transferred_in_qty` | number(12,2) | stg_fact_inventory.transferred_in_qty | Passed through from the latest row. | TRANSFERRED_IN_QTY | same |
| `ending_inventory_qty` | number(12,2) | stg_fact_inventory.ending_inventory_qty | Passed through from the latest row. | ENDING_INVENTORY_QTY | same |
| `unit_cost` | number(10,2) | stg_fact_inventory.unit_cost | Passed through from the latest row. | UNIT_COST | same |
| `beginning_inventory_value` | number(15,2) | stg_fact_inventory.beginning_inventory_value | Passed through from the latest row. | BEGINNING_INVENTORY_VALUE | same |
| `ending_inventory_value` | number(15,2) | stg_fact_inventory.ending_inventory_value | Passed through from the latest row. | ENDING_INVENTORY_VALUE | same |
| `reorder_point` | number(12,2) | stg_fact_inventory.reorder_point | Passed through from the latest row. | REORDER_POINT | same |
| `reorder_quantity` | number(12,2) | stg_fact_inventory.reorder_quantity | Passed through from the latest row. | REORDER_QUANTITY | same |
| `is_below_reorder_point` | boolean | stg_fact_inventory.is_below_reorder_point | Passed through from the latest row. | IS_BELOW_REORDER_POINT | same |
| `days_of_supply` | number(5,1) | stg_fact_inventory.days_of_supply | Passed through from the latest row. | DAYS_OF_SUPPLY | same |
| `stock_status` | varchar(20) | stg_fact_inventory.stock_status | Passed through from the latest row. | STOCK_STATUS | same |
| `is_out_of_stock` | boolean | stg_fact_inventory.is_out_of_stock | Passed through from the latest row. | IS_OUT_OF_STOCK | same |
| `loaded_timestamp` | timestamp_ntz | stg_fact_inventory.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_inventory.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_inventory.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_price

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `price_key` | varchar | derived | md5 of the grain (price_id); empty parts allowed. |  | new |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `valid_from_date_key` | integer | derived | YYYYMMDD of feed valid_from_date. |  | new |
| `valid_to_date_key` | integer | derived | YYYYMMDD of feed valid_to_date. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_price.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_price.is_deleted | Passed through from the latest row. |  | new |
| `price_id` | varchar | stg_fact_price.price_id | Passed through from the latest row. |  | new |
| `price_list_id` | varchar | stg_fact_price.price_list_id | Passed through from the latest row. |  | new |
| `price_list_name` | varchar(255) | stg_fact_price.price_list_name | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_price.product_id | Passed through from the latest row. |  | new |
| `currency_id` | varchar | stg_fact_price.currency_id | Passed through from the latest row. |  | new |
| `minimum_quantity` | number(18,4) | stg_fact_price.minimum_quantity | Passed through from the latest row. |  | new |
| `unit_price` | number(18,2) | stg_fact_price.unit_price | Passed through from the latest row. |  | new |
| `valid_from_date` | date | stg_fact_price.valid_from_date | Passed through from the latest row. |  | new |
| `valid_to_date` | date | stg_fact_price.valid_to_date | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_price.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_price.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(50) | stg_fact_price.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_price.batch_id | Passed through from the latest row. |  | staging only |
