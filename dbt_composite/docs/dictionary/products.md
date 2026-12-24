# Products data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## dim_budget

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `budget_key` | varchar | key | Surrogate primary key for budget scenario Text hash in the composite models; -1 when unknown. | must be filled |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `budget_name` | varchar(100) | business key | Name of the budget scenario (e.g., 2024 Base, 2024 Stretch) | must be filled |
| `start_date` | date | business key | Budget period start date | must be filled; not after end_date |
| `end_date` | date | attribute | Budget period end date | not before start_date |
| `status` | varchar(20) | attribute | Budget status (Draft, Approved, Active, Archived) |  |
| `created_by` | varchar(100) | attribute | User who created the budget |  |
| `created_timestamp` | timestamp_ntz | attribute | Creation timestamp |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## dim_product

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `product_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `product_durable_key` | varchar | durable key | The same for every version of one product. |  |
| `effective_from` | timestamp_ntz | version | Start of the version's validity. The first version is opened back to 1900-01-01 so earlier events find it. |  |
| `effective_to` | timestamp_ntz | version | End of the version's validity; 9999-12-31 on the unknown member. |  |
| `is_current` | boolean | version | True if current version |  |
| `effective_from_date` | date | version | SCD2 start date |  |
| `effective_to_date` | date | version | SCD2 end date (NULL = current) |  |
| `md5_hash` | varchar | version | Hashdiff for SCD2 tracked attributes (price, status, availability, description) |  |
| `parent_product_key` | varchar | link | FK to parent product if this is a variant Text hash in the composite models; -1 when unknown. |  |
| `load_timestamp` | timestamp_ntz | load metadata | Source load timestamp of this version (set by dbt) |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `product_id` | varchar | business key | SKU/Product business identifier | must be filled |
| `product_name` | varchar(255) | attribute | Product display name |  |
| `product_description` | string | attribute | Detailed product description |  |
| `product_type` | varchar(50) | attribute | Type (Food, Beverage, Alcohol, Merchandise, Combo) |  |
| `category_level_1` | varchar(255) | attribute | Top level of the product hierarchy, for example a department or division. |  |
| `category_level_2` | varchar(255) | attribute | Second level of the product hierarchy, for example a category. |  |
| `category_level_3` | varchar(255) | attribute | Third level of the product hierarchy, for example a subcategory. |  |
| `brand` | varchar(255) | attribute | Brand the product is sold under. |  |
| `item_type` | varchar(50) | attribute | Stock (held in inventory), Non-stock (bought for use, not held) or Service. |  |
| `unit_of_measure` | varchar(20) | attribute | Unit quantities are counted in, for example EA, KG, L or HR. |  |
| `standard_cost` | number(18,4) | attribute | Standard cost of one unit, in the reporting currency of the costing. |  |
| `base_price` | number(10,2) | attribute | Current base price |  |
| `cost_of_goods` | number(10,2) | attribute | COGS per unit |  |
| `profit_margin_pct` | number(5,2) | attribute | Profit margin percentage |  |
| `price_tier` | varchar(20) | attribute | Price positioning |  |
| `is_active` | boolean | attribute | Currently available |  |
| `is_seasonal` | boolean | attribute | Seasonal item flag |  |
| `seasonal_start_month` | number(2,0) | attribute | Seasonal start month (1-12) |  |
| `seasonal_end_month` | number(2,0) | attribute | Seasonal end month (1-12) |  |
| `discontinued_date` | date | attribute | Discontinuation date |  |
| `popularity_rank` | number(6,0) | attribute | Popularity rank (lower is more popular) |  |
| `is_signature_item` | boolean | attribute | Signature/featured item flag |  |
| `is_new_item` | boolean | attribute | New menu item flag |  |
| `launch_date` | date | attribute | Menu launch date |  |
| `ecommerce_sku` | varchar(255) | attribute | E-commerce SKU (may differ from in-store PRODUCT_ID) |  |
| `barcode_upc` | varchar(50) | attribute | UPC/EAN barcode |  |
| `barcode_type` | varchar(20) | attribute | Barcode type (UPC, EAN, ISBN, etc.) |  |
| `weight_lbs` | number(10,4) | attribute | Product weight in pounds |  |
| `weight_grams` | number(10,2) | attribute | Product weight in grams |  |
| `package_length_inches` | number(8,2) | attribute | Package length in inches |  |
| `package_width_inches` | number(8,2) | attribute | Package width in inches |  |
| `package_height_inches` | number(8,2) | attribute | Package height in inches |  |
| `requires_shipping` | boolean | attribute | True if product requires shipping (false for digital products) |  |
| `seo_title` | varchar(255) | attribute | SEO-optimized title for search engines |  |
| `seo_description` | varchar | attribute | SEO-optimized meta description |  |
| `seo_url_handle` | varchar(500) | attribute | URL-friendly product handle/slug |  |
| `inventory_policy` | varchar(50) | attribute | Inventory policy (Continue selling when out of stock, Deny) |  |
| `inventory_tracked` | boolean | attribute | True if inventory is tracked for this product |  |
| `inventory_quantity` | number(18,0) | attribute | Current inventory quantity (point-in-time snapshot) |  |
| `low_stock_threshold` | number(18,0) | attribute | Alert threshold for low stock |  |
| `is_taxable` | boolean | attribute | True if product is subject to sales tax |  |
| `tax_code` | varchar(50) | attribute | Tax code for compliance systems |  |
| `hsn_code` | varchar(50) | attribute | Harmonized System Nomenclature code for international shipping |  |
| `country_of_origin` | varchar(3) | attribute | ISO 3166-1 alpha-3 country code for origin |  |
| `product_image_url` | varchar | attribute | Primary product image URL |  |
| `product_image_urls` | variant | attribute | JSON array of all product image URLs |  |
| `product_video_url` | varchar | attribute | Product video URL |  |
| `product_tags` | variant | attribute | JSON array of product tags for filtering/search |  |
| `has_variants` | boolean | attribute | True if product has multiple variants (size, colour, etc.) |  |
| `variant_option_1_name` | varchar(100) | attribute | First variant option name (e.g., Size, Colour) |  |
| `variant_option_1_value` | varchar(255) | attribute | First variant option value |  |
| `variant_option_2_name` | varchar(100) | attribute | Second variant option name |  |
| `variant_option_2_value` | varchar(255) | attribute | Second variant option value |  |
| `variant_option_3_name` | varchar(100) | attribute | Third variant option name |  |
| `variant_option_3_value` | varchar(255) | attribute | Third variant option value |  |
| `parent_product_id` | varchar | attribute | Business identifier of the product this one is a variant of; empty for a top-level product. |  |
| `is_available_online` | boolean | attribute | True if product is available for online purchase |  |
| `is_available_in_store` | boolean | attribute | True if product is available for in-store purchase |  |
| `online_only` | boolean | attribute | True if product is only sold online |  |
| `in_store_only` | boolean | attribute | True if product is only sold in-store |  |
| `online_price` | number(10,2) | attribute | Online selling price |  |
| `compare_at_price` | number(10,2) | attribute | Original price (before discount) for display |  |
| `total_units_sold_online` | number(18,0) | attribute | Lifetime units sold online |  |
| `total_revenue_online` | number(18,2) | attribute | Lifetime revenue from online sales |  |
| `online_conversion_rate_pct` | number(5,2) | attribute | Online conversion rate (orders/views) |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Last update timestamp |  |
| `attributes` | variant | attribute | Client-specific fields with no standard column, as a JSON object of name and value pairs. Read them with attributes:field_name; promote a field to its own column once reports use it. |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_budget_daily

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `budget_daily_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `budget_key` | varchar | link | FK to F_AND_B.DIM_BUDGET Text hash in the composite models; -1 when unknown. |  |
| `location_key` | varchar | link | FK to REFERENCE_DATA.DIM_LOCATION Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `budget_name` | varchar | business key | Business identifier; part of the key of the budget daily. | must be filled |
| `location_id` | varchar | business key | Business identifier; part of the key of the budget daily. | must be filled |
| `date_key` | number(8,0) | business key | FK to REFERENCE_DATA.DIM_DATE | must be filled |
| `category` | varchar(50) | business key | Budget category (e.g., Food Sales, Beverage Sales, Labour Cost) | must be filled |
| `target_revenue` | number(12,2) | attribute | Target revenue amount |  |
| `target_cost` | number(12,2) | attribute | Target cost amount |  |
| `target_margin` | number(12,2) | attribute | Target margin amount |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
| `budget_start_date` | date | business key | Business identifier; part of the key of the budget daily. | must be filled |

## fact_inventory

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `inventory_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `product_key` | varchar | link | FK to PRODUCTS.DIM_PRODUCT Text hash in the composite models; -1 when unknown. |  |
| `location_key` | varchar | link | FK to REFERENCE_DATA.DIM_LOCATION Text hash in the composite models; -1 when unknown. |  |
| `date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE | must be filled |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `product_id` | varchar | business key | Business identifier; part of the key of the inventory. | must be filled |
| `location_id` | varchar | business key | Business identifier; part of the key of the inventory. | must be filled |
| `date_key` | number(8,0) | business key | FK to REFERENCE_DATA.DIM_DATE | must be filled |
| `snapshot_date` | date | attribute | Inventory snapshot date |  |
| `beginning_inventory_qty` | number(12,2) | attribute | Quantity at start of day |  |
| `received_qty` | number(12,2) | attribute | Quantity received during day |  |
| `sold_qty` | number(12,2) | attribute | Quantity sold during day |  |
| `waste_qty` | number(12,2) | attribute | Quantity wasted/spoiled |  |
| `transferred_out_qty` | number(12,2) | attribute | Quantity transferred out |  |
| `transferred_in_qty` | number(12,2) | attribute | Quantity transferred in |  |
| `ending_inventory_qty` | number(12,2) | attribute | Quantity at end of day |  |
| `unit_cost` | number(10,2) | attribute | Cost per unit |  |
| `beginning_inventory_value` | number(15,2) | attribute | Beginning inventory value |  |
| `ending_inventory_value` | number(15,2) | attribute | Ending inventory value |  |
| `reorder_point` | number(12,2) | attribute | Reorder threshold quantity |  |
| `reorder_quantity` | number(12,2) | attribute | Standard reorder quantity | zero or more |
| `is_below_reorder_point` | boolean | attribute | True if below reorder point |  |
| `days_of_supply` | number(5,1) | attribute | Estimated days of supply |  |
| `stock_status` | varchar(20) | attribute | Stock status (In Stock, Low Stock, Out of Stock, Overstock) |  |
| `is_out_of_stock` | boolean | attribute | True if quantity is zero |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `source_system` | varchar(50) | load metadata | Source inventory system |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_price

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `price_key` | varchar | key | Surrogate primary key; -1 when unknown. | must be filled |
| `product_key` | varchar | link | FK to PRODUCTS.DIM_PRODUCT; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY; -1 when unknown. |  |
| `valid_from_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `valid_to_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record has not arrived; the row is read again until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `price_id` | varchar | business key | Business identifier; part of the key of the price. | must be filled |
| `price_list_id` | varchar | attribute | TODO: describe |  |
| `price_list_name` | varchar(255) | attribute | TODO: describe |  |
| `product_id` | varchar | link source | Business identifier of the product; used to find `product_key`. |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `minimum_quantity` | number(18,4) | attribute | TODO: describe |  |
| `unit_price` | number(18,2) | attribute | TODO: describe |  |
| `valid_from_date` | date | attribute | TODO: describe |  |
| `valid_to_date` | date | attribute | Last day the price applies; empty while it is still in force. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(50) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
