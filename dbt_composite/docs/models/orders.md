# Orders models

Last updated: 2026-12-23 · commit 879f6d199

7 models. Back to the [index](index.md).

### bridge_order_promotion

Bridge table linking fact order lines to promotions and discounts applied. dbt composite model: Fact; key order_promotion_key is a hash of the grain (order_id, order_line_number, promotion_id); feed INTEGRATED_DB.ORDERS.stg_bridge_order_promotion.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ORDERS.stg_bridge_order_promotion` |
| Key | `order_promotion_key`, a hash of the grain |
| Grain | `order_id`, `order_line_number`, `promotion_id` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_customer_marketing_360`, `dt_promotion_performance`, `vw_stg_orders` |
| Joins to | `dim_promotion`, `fact_order` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `order_line_key` | `fact_order` | order_id, order_line_number | a fact, key built from its grain; domain `orders` |
| `promotion_key` | `dim_promotion` | promotion_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `order_promotion_key`, `order_id`, `order_line_number`, `promotion_id`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `order_promotion_key` | derived | added by the model |
| `order_line_key` | derived | added by the model |
| `promotion_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `order_id` | varchar(100) | business key |
| `order_line_number` | number(38,0) | business key |
| `promotion_id` | varchar(50) | business key |
| `discount_amount` | number(12,2) |  |
| `discount_percent` | number(5,2) |  |
| `loyalty_points_applied` | number(10,0) |  |
| `applied_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | number(38,0) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |

</details>

### fact_abandoned_cart

Abandoned cart fact at line item grain. Tracks cart abandonment for recovery campaigns and conversion optimisation. Links to PRODUCTS.DIM_PRODUCT and REFERENCE_DATA.DIM_CUSTOMER. Tracks recovery efforts (email, SMS) and outcomes. Enables cart abandonment rate analysis, recovery ROI, and checkout funnel optimisation. dbt composite model: Fact; key abandoned_cart_key is a hash of the grain (cart_id, cart_line_number); feed INTEGRATED_DB.ORDERS.stg_fact_abandoned_cart.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ORDERS.stg_fact_abandoned_cart` |
| Key | `abandoned_cart_key`, a hash of the grain |
| Grain | `cart_id`, `cart_line_number` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_ecommerce_sales_daily` |
| Joins to | `dim_campaign`, `dim_currency`, `dim_customer`, `dim_product` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |
| `currency_key` | `dim_currency` | currency_id | version in force at event time; domain `reference_data` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |

Derived columns: `abandoned_date_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `abandoned_cart_key`, `cart_id`, `cart_line_number`; zero or more: `quantity`, `cart_age_hours`, `previous_cart_abandonment_count`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `abandoned_cart_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `abandoned_date_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `cart_id` | varchar | business key |
| `cart_line_number` | number(5,0) | business key |
| `abandoned_timestamp` | timestamp_ntz |  |
| `created_timestamp` | timestamp_ntz |  |
| `customer_id` | varchar |  |
| `product_id` | varchar |  |
| `product_name` | varchar(500) |  |
| `product_sku` | varchar(255) |  |
| `variant_title` | varchar(255) |  |
| `quantity` | number(18,2) |  |
| `unit_price` | number(10,2) |  |
| `line_total` | number(18,2) |  |
| `cart_subtotal` | number(18,2) |  |
| `cart_tax` | number(18,2) |  |
| `cart_shipping` | number(18,2) |  |
| `cart_discount` | number(18,2) |  |
| `cart_total` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `currency_id` | varchar |  |
| `customer_email` | varchar(255) |  |
| `customer_phone` | varchar(100) |  |
| `is_anonymous` | boolean |  |
| `cart_age_hours` | number(10,2) |  |
| `last_update_hours_ago` | number(10,2) |  |
| `recovery_email_sent` | boolean |  |
| `recovery_email_sent_date` | date |  |
| `recovery_email_opened` | boolean |  |
| `recovery_email_clicked` | boolean |  |
| `sms_recovery_sent` | boolean |  |
| `is_recovered` | boolean |  |
| `recovered_date` | date |  |
| `recovered_order_id` | varchar |  |
| `days_to_recovery` | number(10,0) |  |
| `abandonment_stage` | varchar(50) |  |
| `checkout_step_reached` | number(2,0) |  |
| `discount_code_attempted` | varchar(255) |  |
| `discount_code_valid` | boolean |  |
| `device_type` | varchar(50) |  |
| `browser` | varchar(100) |  |
| `landing_page_url` | varchar |  |
| `utm_source` | varchar(255) |  |
| `utm_medium` | varchar(255) |  |
| `utm_campaign` | varchar(255) |  |
| `campaign_id` | varchar |  |
| `referring_site` | varchar(500) |  |
| `is_first_time_visitor` | boolean |  |
| `previous_cart_abandonment_count` | number(5,0) |  |
| `shipping_country` | varchar(100) |  |
| `shipping_city` | varchar(100) |  |
| `shipping_method` | varchar(100) |  |
| `lost_revenue_opportunity` | number(18,2) |  |
| `recovered_revenue` | number(18,2) |  |
| `is_high_value` | boolean |  |
| `is_repeat_abandoner` | boolean |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_customer_lifecycle_monthly

Customer lifecycle by month from orders: active, new, retained, reactivated and churned customers. A customer is the order's customer_id. dbt composite model: table built by its own SQL; key customer_lifecycle_key is a hash of the grain (month_start_date); reads fact_order.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `customer_lifecycle_key`, `month_start_date`; zero or more: `active_customers`, `new_customers`, `retained_customers`, `reactivated_customers`, `churned_customers`; `new_customers` not after `active_customers`; `retained_customers` not after `active_customers`.

### fact_order

Transaction fact at line-item grain for pricing, costs, loyalty, and fulfilment. dbt composite model: Fact; key order_line_key is a hash of the grain (order_id, order_line_number); feed INTEGRATED_DB.ORDERS.stg_fact_order.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ORDERS.stg_fact_order` |
| Key | `order_line_key`, a hash of the grain |
| Grain | `order_id`, `order_line_number` |
| Freshness column | `load_timestamp` |
| Reports reading it | `dt_channel_spend_revenue`, `dt_customer_marketing_360`, `dt_daily_location_sales`, `dt_ecommerce_sales_daily`, `dt_fulfillment_performance`, `dt_location_capacity_utilization`, `dt_marketing_roi_daily`, `dt_member_engagement`, `dt_product_daypart_performance`, `dt_product_performance_daily`, `dt_promotion_performance`, `dt_store_performance_weekly`, `vw_daypart_scorecard`, `vw_order_attribution`, `vw_stg_orders` |
| Joined from | `bridge_order_promotion`, `fact_order_return`, `fact_payment`, `fact_shipment` |
| Joins to | `dim_campaign`, `dim_currency`, `dim_customer`, `dim_legal_entity`, `dim_location`, `dim_membership`, `dim_product` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_code | version in force at event time; domain `reference_data` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `campaign_key` | `dim_campaign` | campaign_id | version in force at event time; domain `reference_data` |
| `fulfillment_location_key` | `dim_location` | fulfillment_location_id | version in force at event time; domain `reference_data` |
| `membership_key` | `dim_membership` | membership_id | version in force at event time; domain `customers` |

Derived columns: `date_key`, `time_key`.

Quality rules (warnings, from `meta.dq`): must be filled: `order_line_key`, `order_id`, `order_line_number`; zero or more: `quantity`, `order_to_fulfillment_seconds`; not in the future: `order_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `order_line_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `campaign_key` | derived | added by the model |
| `fulfillment_location_key` | derived | added by the model |
| `membership_key` | derived | added by the model |
| `date_key` | derived | added by the model |
| `time_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `order_id` | varchar | business key |
| `order_line_number` | number(5,0) | business key |
| `customer_id` | varchar |  |
| `product_id` | varchar |  |
| `location_id` | varchar |  |
| `currency_code` | varchar(3) |  |
| `legal_entity_id` | varchar |  |
| `date_key` | number(8,0) |  |
| `time_key` | number(6,0) |  |
| `membership_id` | varchar |  |
| `order_date` | date |  |
| `order_timestamp` | timestamp_ntz |  |
| `order_type` | varchar(50) |  |
| `order_channel` | varchar(50) |  |
| `order_status` | varchar(20) |  |
| `quantity` | number(18,2) |  |
| `unit_price` | number(10,2) |  |
| `line_discount_amount` | number(10,2) |  |
| `line_tax_amount` | number(10,2) |  |
| `line_total_amount` | number(12,2) |  |
| `unit_cost` | number(10,2) |  |
| `line_cost_amount` | number(12,2) |  |
| `line_profit_amount` | number(12,2) |  |
| `line_profit_margin_pct` | number(5,2) |  |
| `has_modifications` | boolean |  |
| `modification_details` | variant |  |
| `special_instructions` | string |  |
| `order_subtotal` | number(12,2) |  |
| `order_tax_amount` | number(10,2) |  |
| `order_tip_amount` | number(10,2) |  |
| `order_delivery_fee` | number(8,2) |  |
| `order_service_fee` | number(8,2) |  |
| `order_total_amount` | number(12,2) |  |
| `payment_method` | varchar(50) |  |
| `payment_status` | varchar(20) |  |
| `loyalty_points_earned` | number(10,0) |  |
| `loyalty_points_redeemed` | number(10,0) |  |
| `promotion_code` | varchar(50) |  |
| `discount_type` | varchar(50) |  |
| `ready_timestamp` | timestamp_ntz |  |
| `pickup_timestamp` | timestamp_ntz |  |
| `is_returned` | boolean |  |
| `return_reason` | varchar(255) |  |
| `refund_amount` | number(10,2) |  |
| `gross_revenue` | number(12,2) |  |
| `net_revenue` | number(12,2) |  |
| `contribution_margin` | number(12,2) |  |
| `contribution_margin_pct` | number(5,2) |  |
| `order_to_fulfillment_seconds` | number(10,0) |  |
| `customer_segment_at_order` | varchar(50) |  |
| `order_number` | varchar(100) |  |
| `product_sku` | varchar(100) |  |
| `product_variant_name` | varchar(255) |  |
| `quantity_fulfilled` | number(18,2) |  |
| `quantity_canceled` | number(18,2) |  |
| `restocked_quantity` | number(18,2) |  |
| `order_discount_amount` | number(12,2) |  |
| `is_gift_card` | boolean |  |
| `requires_shipping` | boolean |  |
| `fulfillment_status` | varchar(50) |  |
| `fulfilled_timestamp` | timestamp_ntz |  |
| `fulfillment_location_id` | varchar |  |
| `carrier_name` | varchar(100) |  |
| `tracking_number` | varchar(255) |  |
| `is_cancelled` | boolean |  |
| `cancelled_timestamp` | timestamp_ntz |  |
| `cancel_reason` | varchar(255) |  |
| `refund_date` | date |  |
| `is_first_order` | boolean |  |
| `is_guest_checkout` | boolean |  |
| `order_source_name` | varchar(100) |  |
| `referring_site` | varchar(500) |  |
| `landing_page_url` | varchar(2000) |  |
| `utm_source` | varchar(255) |  |
| `utm_medium` | varchar(255) |  |
| `utm_campaign` | varchar(255) |  |
| `campaign_id` | varchar |  |
| `tags` | varchar |  |
| `risk_level` | varchar(50) |  |
| `loaded_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |

</details>

### fact_order_return

Order return fact capturing reasons, refund amounts, and operational follow-up. dbt composite model: Fact; key order_return_key is a hash of the grain (order_id, order_line_number, return_reason_code); feed INTEGRATED_DB.ORDERS.stg_fact_order_return.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ORDERS.stg_fact_order_return` |
| Key | `order_return_key`, a hash of the grain |
| Grain | `order_id`, `order_line_number`, `return_reason_code` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_customer`, `dim_location`, `fact_order` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `order_line_key` | `fact_order` | order_id, order_line_number | a fact, key built from its grain; domain `orders` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |

Quality rules (warnings, from `meta.dq`): must be filled: `order_return_key`, `order_id`, `order_line_number`, `return_reason_code`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `order_return_key` | derived | added by the model |
| `order_line_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `order_id` | varchar | business key |
| `order_line_number` | number(5,0) | business key |
| `customer_id` | varchar |  |
| `location_id` | varchar |  |
| `date_key` | number(8,0) |  |
| `time_key` | number(6,0) |  |
| `return_reason_code` | varchar(50) | business key |
| `return_reason_description` | string |  |
| `return_type` | varchar(20) |  |
| `return_amount` | number(12,2) |  |
| `restock_fee_amount` | number(10,2) |  |
| `is_loss_prevention` | boolean |  |
| `return_status` | varchar(20) |  |
| `source_system` | varchar(50) |  |
| `batch_id` | varchar |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |

</details>

### fact_order_to_cash_cycle

Order-to-cash cycle by order: order, first shipment, last delivery, first invoice and receipt dates, the days between them and whether the invoiced amount is collected. Needs the finance domain. dbt composite model: table built by its own SQL; key order_to_cash_key is a hash of the grain (order_id); reads fact_order, fact_shipment, fact_ar_invoice, fact_ar_receipt.

| | |
| --- | --- |
| Kind | Table (built by its own SQL, not from one of the three shapes) |
| Materialisation | table |

Quality rules (warnings, from `meta.dq`): must be filled: `order_to_cash_key`, `order_id`.

### fact_shipment

Shipment lines: what left for each order line, when, with which carrier, when it arrived against the promised date, in what quantity and condition, and what the carriage cost. Feeds on-time-in-full and order-to-cash cycle reports. dbt composite model: Fact; key shipment_key is a hash of the grain (shipment_id, shipment_line_number); feed INTEGRATED_DB.ORDERS.stg_fact_shipment.

| | |
| --- | --- |
| Kind | Fact (one row per grain, merged on its key) |
| Materialisation | incremental |
| Feed | `INTEGRATED_DB.ORDERS.stg_fact_shipment` |
| Key | `shipment_key`, a hash of the grain |
| Grain | `shipment_id`, `shipment_line_number` |
| Freshness column | `load_timestamp` |
| Joins to | `dim_currency`, `dim_customer`, `dim_legal_entity`, `dim_location`, `dim_product`, `fact_order` |

Links (every link finds a row: the record, or the unknown member `-1`):

| Column | Points to | Matched on feed columns | Notes |
| --- | --- | --- | --- |
| `order_line_key` | `fact_order` | order_id, order_line_number | a fact, key built from its grain; domain `orders` |
| `customer_key` | `dim_customer` | customer_id | version in force at event time; domain `customer` |
| `product_key` | `dim_product` | product_id | version in force at event time; domain `products` |
| `location_key` | `dim_location` | location_id | version in force at event time; domain `reference_data` |
| `legal_entity_key` | `dim_legal_entity` | legal_entity_id | version in force at event time; domain `reference_data` |
| `currency_key` | `dim_currency` | currency_code | version in force at event time; domain `reference_data` |

Derived columns: `ship_date_key`, `promised_delivery_date_key`, `delivered_date_key`, `transit_days`, `days_late`, `is_on_time`, `is_in_full`, `is_otif`.

Quality rules (warnings, from `meta.dq`): must be filled: `shipment_key`, `shipment_id`, `shipment_line_number`; zero or more: `quantity_shipped`, `quantity_delivered`, `quantity_damaged`, `freight_cost`; not in the future: `ship_timestamp`; `ship_timestamp` not after `delivered_timestamp`.

<details><summary>Columns</summary>

| Column | Type | Role |
| --- | --- | --- |
| `shipment_key` | derived | added by the model |
| `order_line_key` | derived | added by the model |
| `customer_key` | derived | added by the model |
| `product_key` | derived | added by the model |
| `location_key` | derived | added by the model |
| `legal_entity_key` | derived | added by the model |
| `currency_key` | derived | added by the model |
| `ship_date_key` | derived | added by the model |
| `promised_delivery_date_key` | derived | added by the model |
| `delivered_date_key` | derived | added by the model |
| `transit_days` | derived | added by the model |
| `days_late` | derived | added by the model |
| `is_on_time` | derived | added by the model |
| `is_in_full` | derived | added by the model |
| `is_otif` | derived | added by the model |
| `has_unresolved_link` | derived | added by the model |
| `load_timestamp` | timestamp_ntz |  |
| `is_deleted` | boolean |  |
| `shipment_id` | varchar | business key |
| `shipment_line_number` | number(5,0) | business key |
| `order_id` | varchar |  |
| `order_line_number` | number(5,0) |  |
| `customer_id` | varchar |  |
| `product_id` | varchar |  |
| `location_id` | varchar |  |
| `legal_entity_id` | varchar |  |
| `carrier_name` | varchar(100) |  |
| `service_level` | varchar(100) |  |
| `tracking_number` | varchar(100) |  |
| `ship_to_country_code` | varchar(2) |  |
| `ship_to_postal_code` | varchar(20) |  |
| `requested_delivery_date` | date |  |
| `promised_delivery_date` | date |  |
| `ship_timestamp` | timestamp_ntz |  |
| `delivered_timestamp` | timestamp_ntz |  |
| `quantity_ordered` | number(18,4) |  |
| `quantity_shipped` | number(18,4) |  |
| `quantity_delivered` | number(18,4) |  |
| `quantity_damaged` | number(18,4) |  |
| `freight_cost` | number(18,2) |  |
| `freight_charged` | number(18,2) |  |
| `currency_code` | varchar(3) |  |
| `weight_kg` | number(18,3) |  |
| `package_count` | number(9,0) |  |
| `shipment_status` | varchar(50) |  |
| `record_created_timestamp` | timestamp_ntz |  |
| `record_updated_timestamp` | timestamp_ntz |  |
| `source_system` | varchar(100) |  |
| `batch_id` | varchar |  |

</details>
