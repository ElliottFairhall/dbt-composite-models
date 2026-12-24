-- An order total is its lines before tax, plus the order's tax, tip and fees, less the discount on
-- the whole order. Every line of an order must also carry the same total. A warning, not a failure:
-- the source is wrong, or not all of the order's lines have arrived.
{{ config(severity='warn', enabled=(var('domains', none) is none or 'orders' in var('domains'))) }}
with orders as (
    select
        order_id,
        count(*) - count(line_total_amount) as lines_without_a_total,
        max(order_total_amount) as highest_total,
        min(order_total_amount) as lowest_total,
        sum(line_total_amount - coalesce(line_tax_amount, 0))
            + coalesce(max(order_tax_amount), sum(coalesce(line_tax_amount, 0)))
            + coalesce(max(order_tip_amount), 0)
            + coalesce(max(order_delivery_fee), 0)
            + coalesce(max(order_service_fee), 0)
            - coalesce(max(order_discount_amount), 0) as expected_total
    from {{ live('fact_order') }} as o
    group by order_id
)

select order_id, highest_total as order_total_amount, expected_total
from orders
where highest_total - lowest_total > 0.01
    or (lines_without_a_total = 0 and abs(highest_total - expected_total) > 0.05)
