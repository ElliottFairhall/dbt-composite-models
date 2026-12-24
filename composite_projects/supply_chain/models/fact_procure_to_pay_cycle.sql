{{ config(
    materialized='table',
    enabled=(var('domains', none) is none or ('supply_chain' in var('domains') and 'finance' in var('domains')))
) }}

-- Procure to pay, one row per purchase order: the order, first receipt, first bill and first
-- payment dates and the days between them.
with orders as (
    select
        o.purchase_order_id,
        max(o.vendor_key) as vendor_key,
        min({{ date_from_key('o.order_date_key') }}) as order_date,
        sum(o.total_cost) as ordered_amount
    from {{ live('fact_purchase_order') }} as o
    group by o.purchase_order_id
),

receipts as (
    select
        r.purchase_order_id,
        min({{ date_from_key('r.receiving_date_key') }}) as first_receipt_date
    from {{ live('fact_receiving') }} as r
    group by r.purchase_order_id
),

bills as (
    select
        b.purchase_order_id,
        b.bill_id,
        min(b.bill_date) as bill_date
    from {{ live('fact_ap_bill') }} as b
    where b.purchase_order_id is not null
    group by b.purchase_order_id, b.bill_id
),

bill_payments as (
    select
        p.bill_id,
        min(case when not coalesce(p.is_void, false) then p.payment_date end) as first_payment_date,
        sum(case when coalesce(p.is_void, false) then 0 else p.payment_amount end) as paid_amount
    from {{ live('fact_ap_payment') }} as p
    group by p.bill_id
),

payments as (
    select
        b.purchase_order_id,
        min(b.bill_date) as first_bill_date,
        min(p.first_payment_date) as first_payment_date,
        sum(coalesce(p.paid_amount, 0)) as paid_amount
    from bills as b
    left join bill_payments as p
        on p.bill_id = b.bill_id
    group by b.purchase_order_id
)

select
    {{ grain_key(['o.purchase_order_id']) }} as procure_to_pay_key,
    o.purchase_order_id,
    o.vendor_key,
    o.ordered_amount,
    coalesce(p.paid_amount, 0) as paid_amount,
    o.order_date,
    r.first_receipt_date,
    p.first_bill_date,
    p.first_payment_date,
    {{ dbt.datediff('o.order_date', 'r.first_receipt_date', 'day') }} as days_order_to_receipt,
    {{ dbt.datediff('r.first_receipt_date', 'p.first_bill_date', 'day') }}         as days_receipt_to_bill,
    {{ dbt.datediff('p.first_bill_date', 'p.first_payment_date', 'day') }}         as days_bill_to_payment,
    {{ dbt.datediff('o.order_date', 'p.first_payment_date', 'day') }} as days_order_to_payment,
    p.first_bill_date < r.first_receipt_date as is_billed_before_receipt
from orders as o
left join receipts as r
    on r.purchase_order_id = o.purchase_order_id
left join payments as p
    on p.purchase_order_id = o.purchase_order_id
