{{ config(
    materialized='table',
    enabled=(var('domains', none) is none or ('supply_chain' in var('domains') and 'reference_data' in var('domains')))
) }}

-- Stock balance, one row per product, site, entity and month from the first movement to the current
-- month (months with no movement carry the balance): opening and closing quantity and value,
-- movements in and out, adjustments, cost of sales, shrinkage and stock turn. Movement types follow
-- the stock ledger feed's list; closing = opening + in - out + adjustment.
with movements as (
    select
        t.product_key,
        t.location_key,
        t.legal_entity_key,
        cast({{ dbt.date_trunc('month', 't.transaction_timestamp') }} as date) as month_start_date,
        sum(t.quantity) as net_quantity,
        sum(t.extended_cost) as net_value,
        sum(case
            when t.transaction_type in ('Receipt', 'Production Output', 'Transfer In', 'Customer Return')
                then t.quantity
            else 0
        end) as quantity_in,
        sum(case
            when t.transaction_type in ('Issue', 'Sale', 'Production Consumption', 'Transfer Out', 'Supplier Return')
                then -t.quantity
            else 0
        end) as quantity_out,
        -- everything else (adjustments, counts, write-offs, other types), so the quantity columns add up
        sum(case
            when
                t.transaction_type in (
                    'Receipt', 'Production Output', 'Transfer In', 'Customer Return',
                    'Issue', 'Sale', 'Production Consumption', 'Transfer Out', 'Supplier Return'
                )
                then 0
            else t.quantity
        end) as adjustment_quantity,
        sum(case when t.transaction_type = 'Sale' then -t.extended_cost else 0 end) as cost_of_sales_value,
        sum(case
            when
                t.transaction_type = 'Write-off'
                or (t.transaction_type in ('Adjustment', 'Count') and t.quantity < 0)
                then -t.extended_cost
            else 0
        end) as shrinkage_value,
        count(*) as movement_count
    from {{ live('fact_inventory_transaction') }} as t
    where t.transaction_timestamp is not null
    group by 1, 2, 3, 4
),

items as (
    select
        m.product_key,
        m.location_key,
        m.legal_entity_key,
        min(m.month_start_date) as first_month
    from movements as m
    group by 1, 2, 3
),

months as (
    select distinct d.month_start_date
    from {{ source('pub_reference_data', 'dim_date') }} as d
    where d.full_date <= current_date
),

grid as (
    select
        i.product_key,
        i.location_key,
        i.legal_entity_key,
        c.month_start_date,
        coalesce(m.net_quantity, 0) as net_quantity,
        coalesce(m.net_value, 0) as net_value,
        coalesce(m.quantity_in, 0) as quantity_in,
        coalesce(m.quantity_out, 0) as quantity_out,
        coalesce(m.adjustment_quantity, 0) as adjustment_quantity,
        coalesce(m.cost_of_sales_value, 0) as cost_of_sales_value,
        coalesce(m.shrinkage_value, 0) as shrinkage_value,
        coalesce(m.movement_count, 0) as movement_count
    from items as i
    inner join months as c
        on c.month_start_date >= i.first_month
    left join movements as m
        on
            m.product_key = i.product_key
            and m.location_key = i.location_key
            and m.legal_entity_key = i.legal_entity_key
            and m.month_start_date = c.month_start_date
),

running as (
    select
        g.product_key,
        g.location_key,
        g.legal_entity_key,
        g.month_start_date,
        g.net_quantity,
        g.net_value,
        g.quantity_in,
        g.quantity_out,
        g.adjustment_quantity,
        g.cost_of_sales_value,
        g.shrinkage_value,
        g.movement_count,
        sum(g.net_quantity) over (
            partition by g.product_key, g.location_key, g.legal_entity_key order by g.month_start_date
            rows between unbounded preceding and current row
        ) as closing_quantity,
        sum(g.net_value) over (
            partition by g.product_key, g.location_key, g.legal_entity_key order by g.month_start_date
            rows between unbounded preceding and current row
        ) as closing_value
    from grid as g
)

select
    {{ grain_key(['r.product_key', 'r.location_key', 'r.legal_entity_key', 'r.month_start_date']) }} as inventory_balance_key,
    r.product_key,
    r.location_key,
    r.legal_entity_key,
    r.month_start_date,
    {{ date_key('r.month_start_date') }} as month_start_date_key,
    r.closing_quantity - r.net_quantity as opening_quantity,
    r.quantity_in,
    r.quantity_out,
    r.adjustment_quantity,
    r.closing_quantity,
    r.closing_value - r.net_value as opening_value,
    r.closing_value,
    case when r.closing_quantity <> 0 then r.closing_value / r.closing_quantity end as average_unit_cost,
    r.cost_of_sales_value,
    r.shrinkage_value,
    case
        when (2 * r.closing_value - r.net_value) <> 0
            then r.cost_of_sales_value / ((2 * r.closing_value - r.net_value) / 2)
    end as stock_turn_in_month,
    r.movement_count
from running as r
