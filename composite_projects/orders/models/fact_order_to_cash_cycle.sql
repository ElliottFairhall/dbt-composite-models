{{ config(
    materialized='table',
    enabled=(var('domains', none) is none or ('orders' in var('domains') and 'finance' in var('domains')))
) }}

-- Order to cash, one row per order: the order, first shipment, last delivery, first invoice and
-- receipt dates, the days between them and whether what was invoiced has been collected.
with orders as (
    select
        o.order_id,
        max(o.customer_key) as customer_key,
        max(o.location_key) as location_key,
        min(o.order_timestamp) as order_timestamp,
        sum(o.line_total_amount) as order_amount
    from {{ live('fact_order') }} as o
    group by o.order_id
),

shipped as (
    select
        s.order_id,
        min(s.ship_timestamp) as first_ship_timestamp,
        max(s.delivered_timestamp) as last_delivered_timestamp
    from {{ live('fact_shipment') }} as s
    where s.order_id is not null
    group by s.order_id
),

receipts as (
    select
        r.invoice_id,
        min(case when not coalesce(r.is_reversed, false) then r.receipt_date end) as first_receipt_date,
        max(case when not coalesce(r.is_reversed, false) then r.receipt_date end) as last_receipt_date,
        sum(case when coalesce(r.is_reversed, false) then 0 else r.applied_amount end) as collected_amount
    from {{ live('fact_ar_receipt') }} as r
    group by r.invoice_id
),

invoices as (
    select
        i.order_id,
        i.invoice_id,
        min(i.invoice_date) as invoice_date,
        sum(i.line_total) as invoiced_amount
    from {{ live('fact_ar_invoice') }} as i
    where i.order_id is not null
    group by i.order_id, i.invoice_id
),

paid as (
    select
        i.order_id,
        min(i.invoice_date) as first_invoice_date,
        sum(i.invoiced_amount) as invoiced_amount,
        min(r.first_receipt_date) as first_receipt_date,
        max(r.last_receipt_date) as last_receipt_date,
        sum(coalesce(r.collected_amount, 0)) as collected_amount
    from invoices as i
    left join receipts as r
        on r.invoice_id = i.invoice_id
    group by i.order_id
)

select
    {{ grain_key(['o.order_id']) }} as order_to_cash_key,
    o.order_id,
    o.customer_key,
    o.location_key,
    o.order_amount,
    p.invoiced_amount,
    coalesce(p.collected_amount, 0) as collected_amount,
    o.order_timestamp,
    s.first_ship_timestamp,
    s.last_delivered_timestamp,
    p.first_invoice_date,
    p.first_receipt_date,
    p.last_receipt_date,
    {{ dbt.datediff('cast(o.order_timestamp as date)', 'cast(s.first_ship_timestamp as date)', 'day') }}         as days_order_to_ship,
    {{ dbt.datediff('cast(s.first_ship_timestamp as date)', 'p.first_invoice_date', 'day') }}         as days_ship_to_invoice,
    {{ dbt.datediff('p.first_invoice_date', 'p.last_receipt_date', 'day') }}         as days_invoice_to_cash,
    {{ dbt.datediff('cast(o.order_timestamp as date)', 'p.last_receipt_date', 'day') }}         as days_order_to_cash,
    p.invoiced_amount is not null and coalesce(p.collected_amount, 0) >= p.invoiced_amount as is_fully_collected
from orders as o
left join shipped as s
    on s.order_id = o.order_id
left join paid as p
    on p.order_id = o.order_id
