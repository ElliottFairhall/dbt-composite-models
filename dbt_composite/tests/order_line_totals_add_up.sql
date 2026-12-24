-- A line total is quantity x unit price, less the line discount, plus the line tax. A warning, not a
-- failure: the model carries the source's amounts as sent.
{{ config(severity='warn', enabled=(var('domains', none) is none or 'orders' in var('domains'))) }}
select order_id, order_line_number, quantity, unit_price, line_discount_amount, line_tax_amount, line_total_amount
from {{ source('pub_orders', 'fact_order') }}
where abs(
    quantity * unit_price - coalesce(line_discount_amount, 0) + coalesce(line_tax_amount, 0) - line_total_amount
) > 0.01
