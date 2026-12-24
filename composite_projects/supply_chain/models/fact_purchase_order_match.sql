{{ config(
    materialized='table',
    enabled=(var('domains', none) is none or ('supply_chain' in var('domains') and 'finance' in var('domains')))
) }}

-- Three-way match, one row per purchase order line: what was ordered, received (less rejected) and
-- billed, the quantity and price differences, and a match status. A billed unit cost within
-- match_price_tolerance_pct of the order unit cost counts as matched.
with ordered as (
    select
        o.purchase_order_id,
        o.purchase_order_line_number,
        max(o.vendor_key) as vendor_key,
        max(o.product_key) as product_key,
        max(o.location_key) as location_key,
        max(o.order_date_key) as order_date_key,
        max(o.status) as purchase_order_status,
        sum(o.order_quantity) as ordered_quantity,
        max(o.unit_cost) as order_unit_cost,
        sum(o.total_cost) as ordered_amount
    from {{ live('fact_purchase_order') }} as o
    group by o.purchase_order_id, o.purchase_order_line_number
),

received as (
    select
        r.purchase_order_id,
        r.purchase_order_line_number,
        sum(coalesce(r.received_quantity, 0) - coalesce(r.quantity_rejected, 0)) as received_quantity,
        sum(coalesce(r.quantity_rejected, 0)) as rejected_quantity,
        count(distinct r.receipt_number) as receipt_count
    from {{ live('fact_receiving') }} as r
    group by r.purchase_order_id, r.purchase_order_line_number
),

billed as (
    select
        b.purchase_order_id,
        b.purchase_order_line_number,
        sum(case when b.is_credit_note then -abs(b.quantity) else b.quantity end) as billed_quantity,
        sum(case when b.is_credit_note then -abs(b.line_amount) else b.line_amount end) as billed_amount,
        count(distinct b.bill_id) as bill_count
    from {{ live('fact_ap_bill') }} as b
    where b.purchase_order_id is not null
    group by b.purchase_order_id, b.purchase_order_line_number
),

matched as (
    select
        o.purchase_order_id,
        o.purchase_order_line_number,
        o.vendor_key,
        o.product_key,
        o.location_key,
        o.order_date_key,
        o.purchase_order_status,
        o.ordered_quantity,
        o.order_unit_cost,
        o.ordered_amount,
        coalesce(r.received_quantity, 0) as received_quantity,
        coalesce(r.rejected_quantity, 0) as rejected_quantity,
        coalesce(r.receipt_count, 0) as receipt_count,
        coalesce(b.billed_quantity, 0) as billed_quantity,
        coalesce(b.billed_amount, 0) as billed_amount,
        coalesce(b.bill_count, 0) as bill_count,
        case when b.billed_quantity <> 0 then b.billed_amount / b.billed_quantity end as billed_unit_cost
    from ordered as o
    left join received as r
        on
            r.purchase_order_id = o.purchase_order_id
            and r.purchase_order_line_number = o.purchase_order_line_number
    left join billed as b
        on
            b.purchase_order_id = o.purchase_order_id
            and b.purchase_order_line_number = o.purchase_order_line_number
)

select
    {{ grain_key(['m.purchase_order_id', 'm.purchase_order_line_number']) }} as purchase_order_match_key,
    m.purchase_order_id,
    m.purchase_order_line_number,
    m.vendor_key,
    m.product_key,
    m.location_key,
    m.order_date_key,
    m.purchase_order_status,
    m.ordered_quantity,
    m.received_quantity,
    m.rejected_quantity,
    m.billed_quantity,
    m.order_unit_cost,
    m.billed_unit_cost,
    m.ordered_amount,
    m.billed_amount,
    m.receipt_count,
    m.bill_count,
    m.billed_quantity - m.received_quantity as quantity_variance,
    (m.billed_unit_cost - m.order_unit_cost) * m.billed_quantity as price_variance_amount,
    case
        when m.bill_count = 0 and m.receipt_count = 0 then 'Open'
        when m.bill_count = 0 and m.received_quantity <= 0 then 'Rejected'
        when m.bill_count = 0 then 'Received, not billed'
        when m.receipt_count = 0 then 'Billed, not received'
        when m.billed_quantity > m.received_quantity then 'Quantity variance'
        when
            abs(coalesce(m.billed_unit_cost, 0) - coalesce(m.order_unit_cost, 0))
            > abs(coalesce(m.order_unit_cost, 0)) * {{ var('match_price_tolerance_pct', 2) }} / 100.0 then 'Price variance'
        when m.billed_quantity < m.received_quantity then 'Partly billed'
        else 'Matched'
    end as match_status
from matched as m
