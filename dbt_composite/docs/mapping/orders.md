# Orders source-to-target mapping

Last updated: 2026-12-23 · commit 879f6d199

Each column of each model, where it comes from and how it is built. Back to the [mapping index](README.md).

## bridge_order_promotion

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `order_promotion_key` | varchar | derived | md5 of the grain (order_id, order_line_number, promotion_id); empty parts allowed. | ORDER_PROMOTION_KEY | was a number; now a text hash |
| `order_line_key` | varchar | derived | Hash of feed order_id, order_line_number matches `fact_order.order_line_key`; -1 when it has not arrived. | ORDER_LINE_KEY | was a number; now a text hash |
| `promotion_key` | varchar | derived | Hash of feed promotion_id finds the `dim_promotion` version in force at the event time; -1 when it has not arrived. | PROMOTION_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_bridge_order_promotion.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_bridge_order_promotion.is_deleted | Passed through from the latest row. |  | new |
| `order_id` | varchar(100) | stg_bridge_order_promotion.order_id | Passed through from the latest row. |  | new |
| `order_line_number` | number(38,0) | stg_bridge_order_promotion.order_line_number | Passed through from the latest row. |  | new |
| `promotion_id` | varchar(50) | stg_bridge_order_promotion.promotion_id | Passed through from the latest row. | PROMOTION_ID | same |
| `discount_amount` | number(12,2) | stg_bridge_order_promotion.discount_amount | Passed through from the latest row. | DISCOUNT_AMOUNT | same |
| `discount_percent` | number(5,2) | stg_bridge_order_promotion.discount_percent | Passed through from the latest row. | DISCOUNT_PERCENT | same |
| `loyalty_points_applied` | number(10,0) | stg_bridge_order_promotion.loyalty_points_applied | Passed through from the latest row. | LOYALTY_POINTS_APPLIED | same |
| `applied_timestamp` | timestamp_ntz | stg_bridge_order_promotion.applied_timestamp | Passed through from the latest row. | APPLIED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_bridge_order_promotion.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | number(38,0) | stg_bridge_order_promotion.batch_id | Passed through from the latest row. | BATCH_ID | same |
| `record_created_timestamp` | timestamp_ntz | stg_bridge_order_promotion.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_bridge_order_promotion.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |

## fact_abandoned_cart

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `abandoned_cart_key` | varchar | derived | md5 of the grain (cart_id, cart_line_number); empty parts allowed. | ABANDONED_CART_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. | PRODUCT_KEY | was a number; now a text hash |
| `currency_key` | varchar | derived | Hash of feed currency_id finds the `dim_currency` version in force at the event time; -1 when it has not arrived. | CURRENCY_KEY | was a number; now a text hash |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. | CAMPAIGN_KEY | was a number; now a text hash |
| `abandoned_date_key` | integer | derived | YYYYMMDD of feed abandoned_timestamp. | ABANDONED_DATE_KEY | type was number(8,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_abandoned_cart.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_abandoned_cart.is_deleted | Passed through from the latest row. |  | new |
| `cart_id` | varchar | stg_fact_abandoned_cart.cart_id | Passed through from the latest row. | CART_ID | type was varchar(255) |
| `cart_line_number` | number(5,0) | stg_fact_abandoned_cart.cart_line_number | Passed through from the latest row. | CART_LINE_NUMBER | same |
| `abandoned_timestamp` | timestamp_ntz | stg_fact_abandoned_cart.abandoned_timestamp | Passed through from the latest row. | ABANDONED_TIMESTAMP | same |
| `created_timestamp` | timestamp_ntz | stg_fact_abandoned_cart.created_timestamp | Passed through from the latest row. | CREATED_TIMESTAMP | same |
| `customer_id` | varchar | stg_fact_abandoned_cart.customer_id | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_abandoned_cart.product_id | Passed through from the latest row. |  | new |
| `product_name` | varchar(500) | stg_fact_abandoned_cart.product_name | Passed through from the latest row. | PRODUCT_NAME | same |
| `product_sku` | varchar(255) | stg_fact_abandoned_cart.product_sku | Passed through from the latest row. | PRODUCT_SKU | same |
| `variant_title` | varchar(255) | stg_fact_abandoned_cart.variant_title | Passed through from the latest row. | VARIANT_TITLE | same |
| `quantity` | number(18,2) | stg_fact_abandoned_cart.quantity | Passed through from the latest row. | QUANTITY | same |
| `unit_price` | number(10,2) | stg_fact_abandoned_cart.unit_price | Passed through from the latest row. | UNIT_PRICE | same |
| `line_total` | number(18,2) | stg_fact_abandoned_cart.line_total | Passed through from the latest row. | LINE_TOTAL | same |
| `cart_subtotal` | number(18,2) | stg_fact_abandoned_cart.cart_subtotal | Passed through from the latest row. | CART_SUBTOTAL | same |
| `cart_tax` | number(18,2) | stg_fact_abandoned_cart.cart_tax | Passed through from the latest row. | CART_TAX | same |
| `cart_shipping` | number(18,2) | stg_fact_abandoned_cart.cart_shipping | Passed through from the latest row. | CART_SHIPPING | same |
| `cart_discount` | number(18,2) | stg_fact_abandoned_cart.cart_discount | Passed through from the latest row. | CART_DISCOUNT | same |
| `cart_total` | number(18,2) | stg_fact_abandoned_cart.cart_total | Passed through from the latest row. | CART_TOTAL | same |
| `currency_code` | varchar(3) | stg_fact_abandoned_cart.currency_code | Passed through from the latest row. | CURRENCY_CODE | same |
| `currency_id` | varchar | stg_fact_abandoned_cart.currency_id | Passed through from the latest row. |  | new |
| `customer_email` | varchar(255) | stg_fact_abandoned_cart.customer_email | Passed through from the latest row. | CUSTOMER_EMAIL | same |
| `customer_phone` | varchar(100) | stg_fact_abandoned_cart.customer_phone | Passed through from the latest row. | CUSTOMER_PHONE | same |
| `is_anonymous` | boolean | stg_fact_abandoned_cart.is_anonymous | Passed through from the latest row. | IS_ANONYMOUS | same |
| `cart_age_hours` | number(10,2) | stg_fact_abandoned_cart.cart_age_hours | Passed through from the latest row. | CART_AGE_HOURS | same |
| `last_update_hours_ago` | number(10,2) | stg_fact_abandoned_cart.last_update_hours_ago | Passed through from the latest row. | LAST_UPDATE_HOURS_AGO | same |
| `recovery_email_sent` | boolean | stg_fact_abandoned_cart.recovery_email_sent | Passed through from the latest row. | RECOVERY_EMAIL_SENT | same |
| `recovery_email_sent_date` | date | stg_fact_abandoned_cart.recovery_email_sent_date | Passed through from the latest row. | RECOVERY_EMAIL_SENT_DATE | same |
| `recovery_email_opened` | boolean | stg_fact_abandoned_cart.recovery_email_opened | Passed through from the latest row. | RECOVERY_EMAIL_OPENED | same |
| `recovery_email_clicked` | boolean | stg_fact_abandoned_cart.recovery_email_clicked | Passed through from the latest row. | RECOVERY_EMAIL_CLICKED | same |
| `sms_recovery_sent` | boolean | stg_fact_abandoned_cart.sms_recovery_sent | Passed through from the latest row. | SMS_RECOVERY_SENT | same |
| `is_recovered` | boolean | stg_fact_abandoned_cart.is_recovered | Passed through from the latest row. | IS_RECOVERED | same |
| `recovered_date` | date | stg_fact_abandoned_cart.recovered_date | Passed through from the latest row. | RECOVERED_DATE | same |
| `recovered_order_id` | varchar | stg_fact_abandoned_cart.recovered_order_id | Passed through from the latest row. | RECOVERED_ORDER_ID | type was varchar(255) |
| `days_to_recovery` | number(10,0) | stg_fact_abandoned_cart.days_to_recovery | Passed through from the latest row. | DAYS_TO_RECOVERY | same |
| `abandonment_stage` | varchar(50) | stg_fact_abandoned_cart.abandonment_stage | Passed through from the latest row. | ABANDONMENT_STAGE | same |
| `checkout_step_reached` | number(2,0) | stg_fact_abandoned_cart.checkout_step_reached | Passed through from the latest row. | CHECKOUT_STEP_REACHED | same |
| `discount_code_attempted` | varchar(255) | stg_fact_abandoned_cart.discount_code_attempted | Passed through from the latest row. | DISCOUNT_CODE_ATTEMPTED | same |
| `discount_code_valid` | boolean | stg_fact_abandoned_cart.discount_code_valid | Passed through from the latest row. | DISCOUNT_CODE_VALID | same |
| `device_type` | varchar(50) | stg_fact_abandoned_cart.device_type | Passed through from the latest row. | DEVICE_TYPE | same |
| `browser` | varchar(100) | stg_fact_abandoned_cart.browser | Passed through from the latest row. | BROWSER | same |
| `landing_page_url` | varchar | stg_fact_abandoned_cart.landing_page_url | Passed through from the latest row. | LANDING_PAGE_URL | same |
| `utm_source` | varchar(255) | stg_fact_abandoned_cart.utm_source | Passed through from the latest row. | UTM_SOURCE | same |
| `utm_medium` | varchar(255) | stg_fact_abandoned_cart.utm_medium | Passed through from the latest row. | UTM_MEDIUM | same |
| `utm_campaign` | varchar(255) | stg_fact_abandoned_cart.utm_campaign | Passed through from the latest row. | UTM_CAMPAIGN | same |
| `campaign_id` | varchar | stg_fact_abandoned_cart.campaign_id | Passed through from the latest row. |  | new |
| `referring_site` | varchar(500) | stg_fact_abandoned_cart.referring_site | Passed through from the latest row. | REFERRING_SITE | same |
| `is_first_time_visitor` | boolean | stg_fact_abandoned_cart.is_first_time_visitor | Passed through from the latest row. | IS_FIRST_TIME_VISITOR | same |
| `previous_cart_abandonment_count` | number(5,0) | stg_fact_abandoned_cart.previous_cart_abandonment_count | Passed through from the latest row. | PREVIOUS_CART_ABANDONMENT_COUNT | same |
| `shipping_country` | varchar(100) | stg_fact_abandoned_cart.shipping_country | Passed through from the latest row. | SHIPPING_COUNTRY | same |
| `shipping_city` | varchar(100) | stg_fact_abandoned_cart.shipping_city | Passed through from the latest row. | SHIPPING_CITY | same |
| `shipping_method` | varchar(100) | stg_fact_abandoned_cart.shipping_method | Passed through from the latest row. | SHIPPING_METHOD | same |
| `lost_revenue_opportunity` | number(18,2) | stg_fact_abandoned_cart.lost_revenue_opportunity | Passed through from the latest row. | LOST_REVENUE_OPPORTUNITY | same |
| `recovered_revenue` | number(18,2) | stg_fact_abandoned_cart.recovered_revenue | Passed through from the latest row. | RECOVERED_REVENUE | same |
| `is_high_value` | boolean | stg_fact_abandoned_cart.is_high_value | Passed through from the latest row. | IS_HIGH_VALUE | same |
| `is_repeat_abandoner` | boolean | stg_fact_abandoned_cart.is_repeat_abandoner | Passed through from the latest row. | IS_REPEAT_ABANDONER | same |
| `loaded_timestamp` | timestamp_ntz | stg_fact_abandoned_cart.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_abandoned_cart.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_abandoned_cart.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_customer_lifecycle_monthly

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `customer_lifecycle_key` |  | model SQL | See the model SQL. |  | new |
| `month_start_date_key` |  | model SQL | See the model SQL. |  | new |
| `active_customers` |  | model SQL | See the model SQL. |  | new |
| `new_customers` |  | model SQL | See the model SQL. |  | new |
| `retained_customers` |  | model SQL | See the model SQL. |  | new |
| `reactivated_customers` |  | model SQL | See the model SQL. |  | new |
| `churned_customers` |  | model SQL | See the model SQL. |  | new |

## fact_order

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `order_line_key` | varchar | derived | md5 of the grain (order_id, order_line_number); empty parts allowed. | ORDER_LINE_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. | PRODUCT_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `currency_key` | varchar | derived | Hash of feed currency_code finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `campaign_key` | varchar | derived | Hash of feed campaign_id finds the `dim_campaign` version in force at the event time; -1 when it has not arrived. |  | new |
| `fulfillment_location_key` | varchar | derived | Hash of feed fulfillment_location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. |  | new |
| `membership_key` | varchar | derived | Hash of feed membership_id finds the `dim_membership` version in force at the event time; -1 when it has not arrived. | MEMBERSHIP_KEY | was a number; now a text hash |
| `date_key` | integer | derived | YYYYMMDD of feed order_timestamp. | DATE_KEY | type was number(8,0) |
| `time_key` | integer | derived | HHMMSS of feed order_timestamp. | TIME_KEY | type was number(6,0) |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_order.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_order.is_deleted | Passed through from the latest row. |  | new |
| `order_id` | varchar | stg_fact_order.order_id | Passed through from the latest row. | ORDER_ID | type was varchar(50) |
| `order_line_number` | number(5,0) | stg_fact_order.order_line_number | Passed through from the latest row. | ORDER_LINE_NUMBER | same |
| `customer_id` | varchar | stg_fact_order.customer_id | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_order.product_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_order.location_id | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_fact_order.currency_code | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_fact_order.legal_entity_id | Passed through from the latest row. |  | new |
| `date_key` | number(8,0) | stg_fact_order.date_key | Passed through from the latest row. | DATE_KEY | same |
| `time_key` | number(6,0) | stg_fact_order.time_key | Passed through from the latest row. | TIME_KEY | same |
| `membership_id` | varchar | stg_fact_order.membership_id | Passed through from the latest row. |  | new |
| `order_date` | date | stg_fact_order.order_date | Passed through from the latest row. | ORDER_DATE | same |
| `order_timestamp` | timestamp_ntz | stg_fact_order.order_timestamp | Passed through from the latest row. | ORDER_TIMESTAMP | same |
| `order_type` | varchar(50) | stg_fact_order.order_type | Passed through from the latest row. | ORDER_TYPE | same |
| `order_channel` | varchar(50) | stg_fact_order.order_channel | Passed through from the latest row. | ORDER_CHANNEL | same |
| `order_status` | varchar(20) | stg_fact_order.order_status | Passed through from the latest row. | ORDER_STATUS | same |
| `quantity` | number(18,2) | stg_fact_order.quantity | Passed through from the latest row. | QUANTITY | same |
| `unit_price` | number(10,2) | stg_fact_order.unit_price | Passed through from the latest row. | UNIT_PRICE | same |
| `line_discount_amount` | number(10,2) | stg_fact_order.line_discount_amount | Passed through from the latest row. | LINE_DISCOUNT_AMOUNT | same |
| `line_tax_amount` | number(10,2) | stg_fact_order.line_tax_amount | Passed through from the latest row. | LINE_TAX_AMOUNT | same |
| `line_total_amount` | number(12,2) | stg_fact_order.line_total_amount | Passed through from the latest row. | LINE_TOTAL_AMOUNT | same |
| `unit_cost` | number(10,2) | stg_fact_order.unit_cost | Passed through from the latest row. | UNIT_COST | same |
| `line_cost_amount` | number(12,2) | stg_fact_order.line_cost_amount | Passed through from the latest row. | LINE_COST_AMOUNT | same |
| `line_profit_amount` | number(12,2) | stg_fact_order.line_profit_amount | Passed through from the latest row. | LINE_PROFIT_AMOUNT | same |
| `line_profit_margin_pct` | number(5,2) | stg_fact_order.line_profit_margin_pct | Passed through from the latest row. | LINE_PROFIT_MARGIN_PCT | same |
| `has_modifications` | boolean | stg_fact_order.has_modifications | Passed through from the latest row. | HAS_MODIFICATIONS | same |
| `modification_details` | variant | stg_fact_order.modification_details | Passed through from the latest row. | MODIFICATION_DETAILS | same |
| `special_instructions` | string | stg_fact_order.special_instructions | Passed through from the latest row. | SPECIAL_INSTRUCTIONS | same |
| `order_subtotal` | number(12,2) | stg_fact_order.order_subtotal | Passed through from the latest row. | ORDER_SUBTOTAL | same |
| `order_tax_amount` | number(10,2) | stg_fact_order.order_tax_amount | Passed through from the latest row. | ORDER_TAX_AMOUNT | same |
| `order_tip_amount` | number(10,2) | stg_fact_order.order_tip_amount | Passed through from the latest row. | ORDER_TIP_AMOUNT | same |
| `order_delivery_fee` | number(8,2) | stg_fact_order.order_delivery_fee | Passed through from the latest row. | ORDER_DELIVERY_FEE | same |
| `order_service_fee` | number(8,2) | stg_fact_order.order_service_fee | Passed through from the latest row. | ORDER_SERVICE_FEE | same |
| `order_total_amount` | number(12,2) | stg_fact_order.order_total_amount | Passed through from the latest row. | ORDER_TOTAL_AMOUNT | same |
| `payment_method` | varchar(50) | stg_fact_order.payment_method | Passed through from the latest row. | PAYMENT_METHOD | same |
| `payment_status` | varchar(20) | stg_fact_order.payment_status | Passed through from the latest row. | PAYMENT_STATUS | same |
| `loyalty_points_earned` | number(10,0) | stg_fact_order.loyalty_points_earned | Passed through from the latest row. | LOYALTY_POINTS_EARNED | same |
| `loyalty_points_redeemed` | number(10,0) | stg_fact_order.loyalty_points_redeemed | Passed through from the latest row. | LOYALTY_POINTS_REDEEMED | same |
| `promotion_code` | varchar(50) | stg_fact_order.promotion_code | Passed through from the latest row. | PROMOTION_CODE | same |
| `discount_type` | varchar(50) | stg_fact_order.discount_type | Passed through from the latest row. | DISCOUNT_TYPE | same |
| `ready_timestamp` | timestamp_ntz | stg_fact_order.ready_timestamp | Passed through from the latest row. | READY_TIMESTAMP | same |
| `pickup_timestamp` | timestamp_ntz | stg_fact_order.pickup_timestamp | Passed through from the latest row. | PICKUP_TIMESTAMP | same |
| `is_returned` | boolean | stg_fact_order.is_returned | Passed through from the latest row. | IS_RETURNED | same |
| `return_reason` | varchar(255) | stg_fact_order.return_reason | Passed through from the latest row. | RETURN_REASON | same |
| `refund_amount` | number(10,2) | stg_fact_order.refund_amount | Passed through from the latest row. | REFUND_AMOUNT | same |
| `gross_revenue` | number(12,2) | stg_fact_order.gross_revenue | Passed through from the latest row. | GROSS_REVENUE | same |
| `net_revenue` | number(12,2) | stg_fact_order.net_revenue | Passed through from the latest row. | NET_REVENUE | same |
| `contribution_margin` | number(12,2) | stg_fact_order.contribution_margin | Passed through from the latest row. | CONTRIBUTION_MARGIN | same |
| `contribution_margin_pct` | number(5,2) | stg_fact_order.contribution_margin_pct | Passed through from the latest row. | CONTRIBUTION_MARGIN_PCT | same |
| `order_to_fulfillment_seconds` | number(10,0) | stg_fact_order.order_to_fulfillment_seconds | Passed through from the latest row. | ORDER_TO_FULFILLMENT_SECONDS | same |
| `customer_segment_at_order` | varchar(50) | stg_fact_order.customer_segment_at_order | Passed through from the latest row. | CUSTOMER_SEGMENT_AT_ORDER | same |
| `order_number` | varchar(100) | stg_fact_order.order_number | Passed through from the latest row. |  | new |
| `product_sku` | varchar(100) | stg_fact_order.product_sku | Passed through from the latest row. |  | new |
| `product_variant_name` | varchar(255) | stg_fact_order.product_variant_name | Passed through from the latest row. |  | new |
| `quantity_fulfilled` | number(18,2) | stg_fact_order.quantity_fulfilled | Passed through from the latest row. |  | new |
| `quantity_canceled` | number(18,2) | stg_fact_order.quantity_canceled | Passed through from the latest row. |  | new |
| `restocked_quantity` | number(18,2) | stg_fact_order.restocked_quantity | Passed through from the latest row. |  | new |
| `order_discount_amount` | number(12,2) | stg_fact_order.order_discount_amount | Passed through from the latest row. |  | new |
| `is_gift_card` | boolean | stg_fact_order.is_gift_card | Passed through from the latest row. |  | new |
| `requires_shipping` | boolean | stg_fact_order.requires_shipping | Passed through from the latest row. |  | new |
| `fulfillment_status` | varchar(50) | stg_fact_order.fulfillment_status | Passed through from the latest row. |  | new |
| `fulfilled_timestamp` | timestamp_ntz | stg_fact_order.fulfilled_timestamp | Passed through from the latest row. |  | new |
| `fulfillment_location_id` | varchar | stg_fact_order.fulfillment_location_id | Passed through from the latest row. |  | new |
| `carrier_name` | varchar(100) | stg_fact_order.carrier_name | Passed through from the latest row. |  | new |
| `tracking_number` | varchar(255) | stg_fact_order.tracking_number | Passed through from the latest row. |  | new |
| `is_cancelled` | boolean | stg_fact_order.is_cancelled | Passed through from the latest row. |  | new |
| `cancelled_timestamp` | timestamp_ntz | stg_fact_order.cancelled_timestamp | Passed through from the latest row. |  | new |
| `cancel_reason` | varchar(255) | stg_fact_order.cancel_reason | Passed through from the latest row. |  | new |
| `refund_date` | date | stg_fact_order.refund_date | Passed through from the latest row. |  | new |
| `is_first_order` | boolean | stg_fact_order.is_first_order | Passed through from the latest row. |  | new |
| `is_guest_checkout` | boolean | stg_fact_order.is_guest_checkout | Passed through from the latest row. |  | new |
| `order_source_name` | varchar(100) | stg_fact_order.order_source_name | Passed through from the latest row. |  | new |
| `referring_site` | varchar(500) | stg_fact_order.referring_site | Passed through from the latest row. |  | new |
| `landing_page_url` | varchar(2000) | stg_fact_order.landing_page_url | Passed through from the latest row. |  | new |
| `utm_source` | varchar(255) | stg_fact_order.utm_source | Passed through from the latest row. |  | new |
| `utm_medium` | varchar(255) | stg_fact_order.utm_medium | Passed through from the latest row. |  | new |
| `utm_campaign` | varchar(255) | stg_fact_order.utm_campaign | Passed through from the latest row. |  | new |
| `campaign_id` | varchar | stg_fact_order.campaign_id | Passed through from the latest row. |  | new |
| `tags` | varchar | stg_fact_order.tags | Passed through from the latest row. |  | new |
| `risk_level` | varchar(50) | stg_fact_order.risk_level | Passed through from the latest row. |  | new |
| `loaded_timestamp` | timestamp_ntz | stg_fact_order.loaded_timestamp | Passed through from the latest row. | LOADED_TIMESTAMP | same |
| `source_system` | varchar(50) | stg_fact_order.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_order.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |

## fact_order_return

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `order_return_key` | varchar | derived | md5 of the grain (order_id, order_line_number, return_reason_code); empty parts allowed. | ORDER_RETURN_KEY | was a number; now a text hash |
| `order_line_key` | varchar | derived | Hash of feed order_id, order_line_number matches `fact_order.order_line_key`; -1 when it has not arrived. | ORDER_LINE_KEY | was a number; now a text hash |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` current version; -1 when it has not arrived. | CUSTOMER_KEY | was a number; now a text hash |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` current version; -1 when it has not arrived. | LOCATION_KEY | was a number; now a text hash |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_order_return.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_order_return.is_deleted | Passed through from the latest row. |  | new |
| `order_id` | varchar | stg_fact_order_return.order_id | Passed through from the latest row. | ORDER_ID | type was varchar(50) |
| `order_line_number` | number(5,0) | stg_fact_order_return.order_line_number | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_order_return.customer_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_order_return.location_id | Passed through from the latest row. |  | new |
| `date_key` | number(8,0) | stg_fact_order_return.date_key | Passed through from the latest row. | DATE_KEY | same |
| `time_key` | number(6,0) | stg_fact_order_return.time_key | Passed through from the latest row. | TIME_KEY | same |
| `return_reason_code` | varchar(50) | stg_fact_order_return.return_reason_code | Passed through from the latest row. | RETURN_REASON_CODE | same |
| `return_reason_description` | string | stg_fact_order_return.return_reason_description | Passed through from the latest row. | RETURN_REASON_DESCRIPTION | same |
| `return_type` | varchar(20) | stg_fact_order_return.return_type | Passed through from the latest row. | RETURN_TYPE | same |
| `return_amount` | number(12,2) | stg_fact_order_return.return_amount | Passed through from the latest row. | RETURN_AMOUNT | same |
| `restock_fee_amount` | number(10,2) | stg_fact_order_return.restock_fee_amount | Passed through from the latest row. | RESTOCK_FEE_AMOUNT | same |
| `is_loss_prevention` | boolean | stg_fact_order_return.is_loss_prevention | Passed through from the latest row. | IS_LOSS_PREVENTION | same |
| `return_status` | varchar(20) | stg_fact_order_return.return_status | Passed through from the latest row. | RETURN_STATUS | same |
| `source_system` | varchar(50) | stg_fact_order_return.source_system | Passed through from the latest row. | SOURCE_SYSTEM | same |
| `batch_id` | varchar | stg_fact_order_return.batch_id | Passed through from the latest row. | BATCH_ID | type was number(38,0) |
| `record_created_timestamp` | timestamp_ntz | stg_fact_order_return.record_created_timestamp | Passed through from the latest row. | RECORD_CREATED_TIMESTAMP | same |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_order_return.record_updated_timestamp | Passed through from the latest row. | RECORD_UPDATED_TIMESTAMP | same |

## fact_order_to_cash_cycle

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `order_to_cash_key` |  | model SQL | See the model SQL. |  | new |
| `collected_amount` |  | model SQL | See the model SQL. |  | new |
| `days_order_to_ship` |  | model SQL | See the model SQL. |  | new |
| `days_ship_to_invoice` |  | model SQL | See the model SQL. |  | new |
| `days_invoice_to_cash` |  | model SQL | See the model SQL. |  | new |
| `days_order_to_cash` |  | model SQL | See the model SQL. |  | new |
| `is_fully_collected` |  | model SQL | See the model SQL. |  | new |

## fact_shipment

| Target column | Type | Source | How | Original column | Compared with the original |
| --- | --- | --- | --- | --- | --- |
| `shipment_key` | varchar | derived | md5 of the grain (shipment_id, shipment_line_number); empty parts allowed. |  | new |
| `order_line_key` | varchar | derived | Hash of feed order_id, order_line_number matches `fact_order.order_line_key`; -1 when it has not arrived. |  | new |
| `customer_key` | varchar | derived | Hash of feed customer_id finds the `dim_customer` version in force at the event time; -1 when it has not arrived. |  | new |
| `product_key` | varchar | derived | Hash of feed product_id finds the `dim_product` version in force at the event time; -1 when it has not arrived. |  | new |
| `location_key` | varchar | derived | Hash of feed location_id finds the `dim_location` version in force at the event time; -1 when it has not arrived. |  | new |
| `legal_entity_key` | varchar | derived | Hash of feed legal_entity_id finds the `dim_legal_entity` version in force at the event time; -1 when it has not arrived. |  | new |
| `currency_key` | varchar | derived | Hash of feed currency_code finds the `dim_currency` version in force at the event time; -1 when it has not arrived. |  | new |
| `ship_date_key` | integer | derived | YYYYMMDD of feed ship_timestamp. |  | new |
| `promised_delivery_date_key` | integer | derived | YYYYMMDD of feed promised_delivery_date. |  | new |
| `delivered_date_key` | integer | derived | YYYYMMDD of feed delivered_timestamp. |  | new |
| `transit_days` | expression | derived | See the model SQL. |  | new |
| `days_late` | expression | derived | See the model SQL. |  | new |
| `is_on_time` | expression | derived | See the model SQL. |  | new |
| `is_in_full` | expression | derived | See the model SQL. |  | new |
| `is_otif` | expression | derived | See the model SQL. |  | new |
| `has_unresolved_link` | boolean | derived | True when any link found no record although its ID was present. |  | new |
| `load_timestamp` | timestamp_ntz | stg_fact_shipment.load_timestamp | Passed through from the latest row. |  | staging only |
| `is_deleted` | boolean | stg_fact_shipment.is_deleted | Passed through from the latest row. |  | new |
| `shipment_id` | varchar | stg_fact_shipment.shipment_id | Passed through from the latest row. |  | new |
| `shipment_line_number` | number(5,0) | stg_fact_shipment.shipment_line_number | Passed through from the latest row. |  | new |
| `order_id` | varchar | stg_fact_shipment.order_id | Passed through from the latest row. |  | new |
| `order_line_number` | number(5,0) | stg_fact_shipment.order_line_number | Passed through from the latest row. |  | new |
| `customer_id` | varchar | stg_fact_shipment.customer_id | Passed through from the latest row. |  | new |
| `product_id` | varchar | stg_fact_shipment.product_id | Passed through from the latest row. |  | new |
| `location_id` | varchar | stg_fact_shipment.location_id | Passed through from the latest row. |  | new |
| `legal_entity_id` | varchar | stg_fact_shipment.legal_entity_id | Passed through from the latest row. |  | new |
| `carrier_name` | varchar(100) | stg_fact_shipment.carrier_name | Passed through from the latest row. |  | new |
| `service_level` | varchar(100) | stg_fact_shipment.service_level | Passed through from the latest row. |  | new |
| `tracking_number` | varchar(100) | stg_fact_shipment.tracking_number | Passed through from the latest row. |  | new |
| `ship_to_country_code` | varchar(2) | stg_fact_shipment.ship_to_country_code | Passed through from the latest row. |  | new |
| `ship_to_postal_code` | varchar(20) | stg_fact_shipment.ship_to_postal_code | Passed through from the latest row. |  | new |
| `requested_delivery_date` | date | stg_fact_shipment.requested_delivery_date | Passed through from the latest row. |  | new |
| `promised_delivery_date` | date | stg_fact_shipment.promised_delivery_date | Passed through from the latest row. |  | new |
| `ship_timestamp` | timestamp_ntz | stg_fact_shipment.ship_timestamp | Passed through from the latest row. |  | new |
| `delivered_timestamp` | timestamp_ntz | stg_fact_shipment.delivered_timestamp | Passed through from the latest row. |  | new |
| `quantity_ordered` | number(18,4) | stg_fact_shipment.quantity_ordered | Passed through from the latest row. |  | new |
| `quantity_shipped` | number(18,4) | stg_fact_shipment.quantity_shipped | Passed through from the latest row. |  | new |
| `quantity_delivered` | number(18,4) | stg_fact_shipment.quantity_delivered | Passed through from the latest row. |  | new |
| `quantity_damaged` | number(18,4) | stg_fact_shipment.quantity_damaged | Passed through from the latest row. |  | new |
| `freight_cost` | number(18,2) | stg_fact_shipment.freight_cost | Passed through from the latest row. |  | new |
| `freight_charged` | number(18,2) | stg_fact_shipment.freight_charged | Passed through from the latest row. |  | new |
| `currency_code` | varchar(3) | stg_fact_shipment.currency_code | Passed through from the latest row. |  | new |
| `weight_kg` | number(18,3) | stg_fact_shipment.weight_kg | Passed through from the latest row. |  | new |
| `package_count` | number(9,0) | stg_fact_shipment.package_count | Passed through from the latest row. |  | new |
| `shipment_status` | varchar(50) | stg_fact_shipment.shipment_status | Passed through from the latest row. |  | new |
| `record_created_timestamp` | timestamp_ntz | stg_fact_shipment.record_created_timestamp | Passed through from the latest row. |  | staging only |
| `record_updated_timestamp` | timestamp_ntz | stg_fact_shipment.record_updated_timestamp | Passed through from the latest row. |  | staging only |
| `source_system` | varchar(100) | stg_fact_shipment.source_system | Passed through from the latest row. |  | staging only |
| `batch_id` | varchar | stg_fact_shipment.batch_id | Passed through from the latest row. |  | staging only |
