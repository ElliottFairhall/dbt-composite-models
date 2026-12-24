# Orders data dictionary

Last updated: 2026-12-23 · commit 879f6d199

Each column with its type, meaning and rules. Back to the [dictionary index](README.md).

## bridge_order_promotion

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `order_promotion_key` | varchar | key | Surrogate key for unique order/promotion application Text hash in the composite models; -1 when unknown. | must be filled |
| `order_line_key` | varchar | link | FK to ORDERS.FACT_ORDER.ORDER_LINE_KEY Text hash in the composite models; -1 when unknown. |  |
| `promotion_key` | varchar | link | FK to MARKETING.DIM_PROMOTION.PROMOTION_KEY Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `order_id` | varchar(100) | business key | Business identifier; part of the key of the order promotion. | must be filled |
| `order_line_number` | number(38,0) | business key | Business identifier; part of the key of the order promotion. | must be filled |
| `promotion_id` | varchar(50) | business key | Promotion business identifier at time of load | must be filled |
| `discount_amount` | number(12,2) | attribute | Discount amount applied to this order line from promotion |  |
| `discount_percent` | number(5,2) | attribute | Percentage discount applied |  |
| `loyalty_points_applied` | number(10,0) | attribute | Loyalty points redeemed for this promotion (if any) |  |
| `applied_timestamp` | timestamp_ntz | attribute | Timestamp when promotion was applied |  |
| `source_system` | varchar(50) | load metadata | Origin POS or ecommerce system |  |
| `batch_id` | number(38,0) | load metadata | ETL batch identifier |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Record last update timestamp |  |

## fact_abandoned_cart

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `abandoned_cart_key` | varchar | key | Surrogate primary key Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER (nullable - may be anonymous) Text hash in the composite models; -1 when unknown. |  |
| `product_key` | varchar | link | FK to PRODUCTS.DIM_PRODUCT Text hash in the composite models; -1 when unknown. |  |
| `currency_key` | varchar | link | FK to REFERENCE_DATA.DIM_CURRENCY Text hash in the composite models; -1 when unknown. |  |
| `campaign_key` | varchar | link | FK to REFERENCE_DATA.DIM_CAMPAIGN (if attributed) Text hash in the composite models; -1 when unknown. |  |
| `abandoned_date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `cart_id` | varchar | business key | Abandoned checkout ID in the source system | must be filled |
| `cart_line_number` | number(5,0) | business key | Line item number within cart | must be filled |
| `abandoned_timestamp` | timestamp_ntz | attribute | Cart abandonment timestamp (last update) |  |
| `created_timestamp` | timestamp_ntz | attribute | Cart creation timestamp |  |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `product_id` | varchar | link source | Business identifier of the product; used to find `product_key`. |  |
| `product_name` | varchar(500) | attribute | Product name |  |
| `product_sku` | varchar(255) | attribute | Product SKU |  |
| `variant_title` | varchar(255) | attribute | Variant description |  |
| `quantity` | number(18,2) | attribute | Quantity in cart | zero or more |
| `unit_price` | number(10,2) | attribute | Unit price |  |
| `line_total` | number(18,2) | attribute | Line total (quantity * price) |  |
| `cart_subtotal` | number(18,2) | attribute | Cart subtotal (all lines) |  |
| `cart_tax` | number(18,2) | attribute | Estimated tax |  |
| `cart_shipping` | number(18,2) | attribute | Estimated shipping |  |
| `cart_discount` | number(18,2) | attribute | Applied discounts |  |
| `cart_total` | number(18,2) | attribute | Cart grand total |  |
| `currency_code` | varchar(3) | attribute | ISO 4217 currency code |  |
| `currency_id` | varchar | link source | Business identifier of the currency; used to find `currency_key`. |  |
| `customer_email` | varchar(255) | attribute | Customer email (for recovery) |  |
| `customer_phone` | varchar(100) | attribute | Customer phone |  |
| `is_anonymous` | boolean | attribute | True if customer not logged in |  |
| `cart_age_hours` | number(10,2) | attribute | Hours since cart creation | zero or more |
| `last_update_hours_ago` | number(10,2) | attribute | Hours since last cart update |  |
| `recovery_email_sent` | boolean | attribute | True if recovery email was sent |  |
| `recovery_email_sent_date` | date | attribute | Date recovery email sent |  |
| `recovery_email_opened` | boolean | attribute | True if recovery email opened |  |
| `recovery_email_clicked` | boolean | attribute | True if recovery email clicked |  |
| `sms_recovery_sent` | boolean | attribute | True if SMS recovery sent |  |
| `is_recovered` | boolean | attribute | True if cart was recovered (customer completed purchase) |  |
| `recovered_date` | date | attribute | Date of cart recovery |  |
| `recovered_order_id` | varchar | attribute | Order ID if recovered (links to FACT_ORDER) |  |
| `days_to_recovery` | number(10,0) | attribute | Days from abandonment to recovery |  |
| `abandonment_stage` | varchar(50) | attribute | Stage abandoned (Cart, Shipping Info, Payment Info) |  |
| `checkout_step_reached` | number(2,0) | attribute | Furthest checkout step reached (1-5) |  |
| `discount_code_attempted` | varchar(255) | attribute | Discount code attempted (if any) |  |
| `discount_code_valid` | boolean | attribute | True if discount code was valid |  |
| `device_type` | varchar(50) | attribute | Device type (Mobile, Desktop, Tablet) |  |
| `browser` | varchar(100) | attribute | Browser used |  |
| `landing_page_url` | varchar | attribute | Landing page URL |  |
| `utm_source` | varchar(255) | attribute | UTM source |  |
| `utm_medium` | varchar(255) | attribute | UTM medium |  |
| `utm_campaign` | varchar(255) | attribute | UTM campaign |  |
| `campaign_id` | varchar | link source | Business identifier of the campaign; used to find `campaign_key`. |  |
| `referring_site` | varchar(500) | attribute | Referring site URL |  |
| `is_first_time_visitor` | boolean | attribute | True if first-time visitor |  |
| `previous_cart_abandonment_count` | number(5,0) | attribute | Number of previous abandoned carts by this customer | zero or more |
| `shipping_country` | varchar(100) | attribute | Shipping country |  |
| `shipping_city` | varchar(100) | attribute | Shipping city |  |
| `shipping_method` | varchar(100) | attribute | Selected shipping method |  |
| `lost_revenue_opportunity` | number(18,2) | attribute | Potential revenue if recovered (cart total) |  |
| `recovered_revenue` | number(18,2) | attribute | Actual revenue if recovered |  |
| `is_high_value` | boolean | attribute | True if cart value above threshold (e.g., $100+) |  |
| `is_repeat_abandoner` | boolean | attribute | True if customer has 3+ abandoned carts |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `source_system` | varchar(50) | load metadata | Source e-commerce platform |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_customer_lifecycle_monthly

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `customer_lifecycle_key` |  | derived | Key of the row: one per month. | must be filled |
| `month_start_date_key` |  | derived | TODO: describe |  |
| `active_customers` |  | derived | Customers who ordered in the month. | zero or more; not before new_customers; not before retained_customers |
| `new_customers` |  | derived | Customers whose first month with an order is this one. | zero or more; not after active_customers |
| `retained_customers` |  | derived | Customers who ordered in this month and the month before. | zero or more; not after active_customers |
| `reactivated_customers` |  | derived | Customers who ordered in this month after a gap of at least one month. | zero or more |
| `churned_customers` |  | derived | Customers who ordered in the month before but not in this one. | zero or more |

## fact_order

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `order_line_key` | varchar | key | Surrogate primary key for order line Text hash in the composite models; -1 when unknown. | must be filled |
| `customer_key` | varchar | link | FK to REFERENCE_DATA.DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `product_key` | varchar | link | FK to PRODUCTS.DIM_PRODUCT Text hash in the composite models; -1 when unknown. |  |
| `location_key` | varchar | link | FK to REFERENCE_DATA.DIM_LOCATION Text hash in the composite models; -1 when unknown. |  |
| `currency_key` | varchar | link | Key of the currency this row refers to; -1 when the record has not arrived. |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `campaign_key` | varchar | link | Key of the campaign this row refers to; -1 when the record has not arrived. |  |
| `fulfillment_location_key` | varchar | link | Key of the location this row refers to; -1 when the record has not arrived. |  |
| `membership_key` | varchar | link | FK to CUSTOMERS.DIM_MEMBERSHIP (nullable) Text hash in the composite models; -1 when unknown. |  |
| `date_key` | integer | date key | FK to REFERENCE_DATA.DIM_DATE |  |
| `time_key` | integer | time key | FK to REFERENCE_DATA.DIM_TIME |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `order_id` | varchar | business key | Order header identifier | must be filled |
| `order_line_number` | number(5,0) | business key | Line number within the order | must be filled |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `product_id` | varchar | link source | Business identifier of the product; used to find `product_key`. |  |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `currency_code` | varchar(3) | link source | ISO 4217 code of the currency the line amounts are in. |  |
| `legal_entity_id` | varchar | link source | Legal entity that made the sale: the company whose books record it. |  |
| `date_key` | number(8,0) | attribute | FK to REFERENCE_DATA.DIM_DATE |  |
| `time_key` | number(6,0) | attribute | FK to REFERENCE_DATA.DIM_TIME |  |
| `membership_id` | varchar | link source | Business identifier of the membership; used to find `membership_key`. |  |
| `order_date` | date | attribute | Order placed date |  |
| `order_timestamp` | timestamp_ntz | attribute | Order placed timestamp | not in the future |
| `order_type` | varchar(50) | attribute | Order type (Dine-in, Takeout, Delivery, Drive-through, Catering) |  |
| `order_channel` | varchar(50) | attribute | Ordering channel (In-store, Mobile App, Website, Phone, Kiosk, Third-party) |  |
| `order_status` | varchar(20) | attribute | Order status (Pending, Preparing, Ready, Completed, Cancelled) |  |
| `quantity` | number(18,2) | attribute | Quantity ordered (may be fractional by weight) | zero or more |
| `unit_price` | number(10,2) | attribute | Price per unit |  |
| `line_discount_amount` | number(10,2) | attribute | Discount applied to line item |  |
| `line_tax_amount` | number(10,2) | attribute | Tax applied to line item |  |
| `line_total_amount` | number(12,2) | attribute | Computed line total: qty*price - discount + tax |  |
| `unit_cost` | number(10,2) | attribute | COGS per unit |  |
| `line_cost_amount` | number(12,2) | attribute | COGS for the line |  |
| `line_profit_amount` | number(12,2) | attribute | Gross profit for the line (line total - cost) |  |
| `line_profit_margin_pct` | number(5,2) | attribute | Profit margin percentage for the line |  |
| `has_modifications` | boolean | attribute | True if item was customised |  |
| `modification_details` | variant | attribute | JSON of modifications applied to item |  |
| `special_instructions` | string | attribute | Free-text special instructions |  |
| `order_subtotal` | number(12,2) | attribute | Order subtotal (denormalised, same on each line) |  |
| `order_tax_amount` | number(10,2) | attribute | Order-level tax (denormalised) |  |
| `order_tip_amount` | number(10,2) | attribute | Order-level tip (denormalised) |  |
| `order_delivery_fee` | number(8,2) | attribute | Order delivery fee (denormalised) |  |
| `order_service_fee` | number(8,2) | attribute | Order service fee (denormalised) |  |
| `order_total_amount` | number(12,2) | attribute | Order grand total (denormalised) |  |
| `payment_method` | varchar(50) | attribute | Payment method (Cash, Credit, Debit, Mobile, Gift Card, Points) |  |
| `payment_status` | varchar(20) | attribute | Payment status (Paid, Pending, Failed, Refunded, Partial) |  |
| `loyalty_points_earned` | number(10,0) | attribute | Loyalty points earned on this line |  |
| `loyalty_points_redeemed` | number(10,0) | attribute | Loyalty points redeemed on this line |  |
| `promotion_code` | varchar(50) | attribute | Promotion code used (if any) |  |
| `discount_type` | varchar(50) | attribute | Discount type (Percentage, Amount, etc.) |  |
| `ready_timestamp` | timestamp_ntz | attribute | Timestamp when order was ready |  |
| `pickup_timestamp` | timestamp_ntz | attribute | Timestamp when order was picked up/delivered |  |
| `is_returned` | boolean | attribute | True if the item was returned |  |
| `return_reason` | varchar(255) | attribute | Reason for return |  |
| `refund_amount` | number(10,2) | attribute | Refund amount for the line |  |
| `gross_revenue` | number(12,2) | attribute | Revenue before discounts |  |
| `net_revenue` | number(12,2) | attribute | Revenue after discounts |  |
| `contribution_margin` | number(12,2) | attribute | Line total amount minus line cost amount |  |
| `contribution_margin_pct` | number(5,2) | attribute | Contribution margin percentage |  |
| `order_to_fulfillment_seconds` | number(10,0) | attribute | Time in seconds from order placement to ready/pickup | zero or more |
| `customer_segment_at_order` | varchar(50) | attribute | Customer segment at the time of order (e.g., New, Returning, VIP) |  |
| `order_number` | varchar(100) | attribute | Order number the customer sees, when it differs from order_id. |  |
| `product_sku` | varchar(100) | attribute | Stock keeping unit of the product as sold. |  |
| `product_variant_name` | varchar(255) | attribute | Variant sold, for example size or colour, when the product has variants. |  |
| `quantity_fulfilled` | number(18,2) | attribute | Units shipped or handed over so far. |  |
| `quantity_canceled` | number(18,2) | attribute | Units cancelled before fulfilment. |  |
| `restocked_quantity` | number(18,2) | attribute | Units returned to stock after a cancellation or return. |  |
| `order_discount_amount` | number(12,2) | attribute | Discount applied to the whole order, as opposed to this line. |  |
| `is_gift_card` | boolean | attribute | True when the line sells a gift card or voucher. |  |
| `requires_shipping` | boolean | attribute | True when the line is delivered by a carrier. |  |
| `fulfillment_status` | varchar(50) | attribute | Unfulfilled, Partially Fulfilled, Fulfilled or Restocked. |  |
| `fulfilled_timestamp` | timestamp_ntz | attribute | When the line was fulfilled (shipped, collected or served). |  |
| `fulfillment_location_id` | varchar | link source | Site the line was fulfilled from, when it differs from the selling location. |  |
| `carrier_name` | varchar(100) | attribute | Carrier that delivered the line. |  |
| `tracking_number` | varchar(255) | attribute | Carrier tracking number. |  |
| `is_cancelled` | boolean | attribute | True when the order was cancelled. |  |
| `cancelled_timestamp` | timestamp_ntz | attribute | When the order was cancelled. |  |
| `cancel_reason` | varchar(255) | attribute | Why the order was cancelled. |  |
| `refund_date` | date | attribute | Date a refund on the line was issued. |  |
| `is_first_order` | boolean | attribute | True when this is the customer's first order. |  |
| `is_guest_checkout` | boolean | attribute | True when the customer ordered without an account. |  |
| `order_source_name` | varchar(100) | attribute | App, marketplace or system the order was placed through. |  |
| `referring_site` | varchar(500) | attribute | Site that referred the customer, for digital orders. |  |
| `landing_page_url` | varchar(2000) | attribute | First page of the visit that led to the order, for digital orders. |  |
| `utm_source` | varchar(255) | attribute | Campaign source tag of the visit. |  |
| `utm_medium` | varchar(255) | attribute | Campaign medium tag of the visit. |  |
| `utm_campaign` | varchar(255) | attribute | Campaign name tag of the visit. |  |
| `campaign_id` | varchar | link source | Marketing campaign credited with the order (matches campaign_id in the campaign feed). |  |
| `tags` | varchar | attribute | Labels the source system put on the order. |  |
| `risk_level` | varchar(50) | attribute | Fraud risk the source system gave the order: Low, Medium or High. |  |
| `loaded_timestamp` | timestamp_ntz | attribute | ETL load timestamp |  |
| `source_system` | varchar(50) | load metadata | Source POS system name |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |

## fact_order_return

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `order_return_key` | varchar | key | Surrogate key for order return event Text hash in the composite models; -1 when unknown. | must be filled |
| `order_line_key` | varchar | link | FK to ORDERS.FACT_ORDER when line-level return Text hash in the composite models; -1 when unknown. |  |
| `customer_key` | varchar | link | FK to DIM_CUSTOMER Text hash in the composite models; -1 when unknown. |  |
| `location_key` | varchar | link | FK to DIM_LOCATION Text hash in the composite models; -1 when unknown. |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `order_id` | varchar | business key | Order identifier associated with the return | must be filled |
| `order_line_number` | number(5,0) | business key | Business identifier; part of the key of the order return. | must be filled |
| `customer_id` | varchar | link source | Business identifier of the customer; used to find `customer_key`. |  |
| `location_id` | varchar | link source | Business identifier of the location; used to find `location_key`. |  |
| `date_key` | number(8,0) | attribute | Return date surrogate key |  |
| `time_key` | number(6,0) | attribute | Return time surrogate key |  |
| `return_reason_code` | varchar(50) | business key | Reason code (Quality, Service, Wrong Item, Late) | must be filled |
| `return_reason_description` | string | attribute | Extended reason description |  |
| `return_type` | varchar(20) | attribute | Type (Refund, Replacement, Credit) |  |
| `return_amount` | number(12,2) | attribute | Amount refunded or credited |  |
| `restock_fee_amount` | number(10,2) | attribute | Restocking fee amount |  |
| `is_loss_prevention` | boolean | attribute | True if the return triggered loss prevention follow-up |  |
| `return_status` | varchar(20) | attribute | Status (Pending, Approved, Rejected, Completed) |  |
| `source_system` | varchar(50) | load metadata | Source system capturing the return |  |
| `batch_id` | varchar | load metadata | ETL batch identifier |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | Record creation timestamp |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | Record update timestamp |  |

## fact_order_to_cash_cycle

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `order_to_cash_key` |  | derived | Key of the row: one per order. | must be filled |
| `collected_amount` |  | derived | TODO: describe |  |
| `days_order_to_ship` |  | derived | TODO: describe |  |
| `days_ship_to_invoice` |  | derived | TODO: describe |  |
| `days_invoice_to_cash` |  | derived | TODO: describe |  |
| `days_order_to_cash` |  | derived | TODO: describe |  |
| `is_fully_collected` |  | derived | TODO: describe |  |

## fact_shipment

| Column | Type | Role | Description | Rules |
| --- | --- | --- | --- | --- |
| `shipment_key` | varchar | key | Key of the shipment: a hash, not a number. | must be filled |
| `order_line_key` | varchar | link | Key of the order this row refers to; -1 when the record has not arrived. |  |
| `customer_key` | varchar | link | Key of the customer this row refers to; -1 when the record has not arrived. |  |
| `product_key` | varchar | link | Key of the product this row refers to; -1 when the record has not arrived. |  |
| `location_key` | varchar | link | Key of the location this row refers to; -1 when the record has not arrived. |  |
| `legal_entity_key` | varchar | link | Key of the legal entity this row refers to; -1 when the record has not arrived. |  |
| `currency_key` | varchar | link | Key of the currency this row refers to; -1 when the record has not arrived. |  |
| `ship_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `promised_delivery_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `delivered_date_key` | integer | date key | Joins to dim_date.date_key. |  |
| `transit_days` | expression | calculated | TODO: describe |  |
| `days_late` | expression | calculated | TODO: describe |  |
| `is_on_time` | expression | calculated | TODO: describe |  |
| `is_in_full` | expression | calculated | TODO: describe |  |
| `is_otif` | expression | calculated | TODO: describe |  |
| `has_unresolved_link` | boolean | flag | True while a linked record had not arrived; the row is read again on every later run until it does. |  |
| `load_timestamp` | timestamp_ntz | load metadata | When the row reached staging; picks the latest row and drives the freshness check. |  |
| `is_deleted` | boolean | flag | True when the source has deleted the row. The row is kept; totals and current lists leave it out. |  |
| `shipment_id` | varchar | business key | Business identifier of the shipment or delivery. | must be filled |
| `shipment_line_number` | number(5,0) | business key | Line of the shipment. | must be filled |
| `order_id` | varchar | link source | Order the line ships (matches order_id in the order feed). |  |
| `order_line_number` | number(5,0) | link source | Order line the shipment line ships. |  |
| `customer_id` | varchar | link source | Customer shipped to. |  |
| `product_id` | varchar | link source | Item shipped. |  |
| `location_id` | varchar | link source | Site or warehouse shipped from. |  |
| `legal_entity_id` | varchar | link source | Entity that shipped. |  |
| `carrier_name` | varchar(100) | attribute | Carrier or courier. |  |
| `service_level` | varchar(100) | attribute | Carrier service: standard, express, next day, freight. |  |
| `tracking_number` | varchar(100) | attribute | Carrier tracking number. |  |
| `ship_to_country_code` | varchar(2) | attribute | Country delivered to. |  |
| `ship_to_postal_code` | varchar(20) | attribute | Postal code delivered to. |  |
| `requested_delivery_date` | date | attribute | Date the customer asked for. |  |
| `promised_delivery_date` | date | attribute | Date the business committed to; on time is judged against it. |  |
| `ship_timestamp` | timestamp_ntz | attribute | When the goods left. | not in the future; not after delivered_timestamp |
| `delivered_timestamp` | timestamp_ntz | attribute | When the goods were delivered; empty until then. | not before ship_timestamp |
| `quantity_ordered` | number(18,4) | attribute | Quantity on the order line. |  |
| `quantity_shipped` | number(18,4) | attribute | Quantity on this shipment line. | zero or more |
| `quantity_delivered` | number(18,4) | attribute | Quantity the customer received in good condition. | zero or more |
| `quantity_damaged` | number(18,4) | attribute | Quantity delivered damaged. | zero or more |
| `freight_cost` | number(18,2) | attribute | Cost of carriage charged to the business for this line. | zero or more |
| `freight_charged` | number(18,2) | attribute | Carriage charged to the customer for this line. |  |
| `currency_code` | varchar(3) | link source | Currency of the freight amounts. |  |
| `weight_kg` | number(18,3) | attribute | Shipped weight. |  |
| `package_count` | number(9,0) | attribute | Number of packages. |  |
| `shipment_status` | varchar(50) | attribute | Picked, Packed, Shipped, In Transit, Delivered, Returned or Lost. |  |
| `record_created_timestamp` | timestamp_ntz | load metadata | When the record was created. |  |
| `record_updated_timestamp` | timestamp_ntz | load metadata | When the record was last updated. |  |
| `source_system` | varchar(100) | load metadata | The system the record came from. |  |
| `batch_id` | varchar | load metadata | Identifier of the load batch. |  |
