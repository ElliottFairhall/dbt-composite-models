{{ config(
    materialized='table',
    enabled=(var('domains', none) is none or ('marketing' in var('domains') and 'orders' in var('domains') and 'reference_data' in var('domains')))
) }}

-- Customer acquisition, one row per month with spend or new customers: marketing spend, customers
-- whose first order fell in the month, their first-order value and their revenue in the 90 days from
-- the first order, cost per new customer (CAC) and 90-day revenue over CAC. Blended: all spend over
-- all new customers. A customer is the order's customer_id.
with orders as (
    select
        o.customer_id,
        o.order_timestamp,
        -- sales before tax in the reporting currency, and no cancelled orders (D12, D13, D14)
        -- as an exact decimal: a sum of floating amounts depends on the order the rows are read in
        cast(o.sales_amount as decimal(18, 4)) as line_total_amount
    from {{ sales_lines(not_cancelled(live('fact_order'))) }} as o
    where
        o.customer_id is not null
        and o.order_timestamp is not null
),

firsts as (
    select
        r.customer_id,
        min(r.order_timestamp) as first_order_timestamp
    from orders as r
    group by r.customer_id
),

acquired as (
    select
        cast({{ dbt.date_trunc('month', 'f.first_order_timestamp') }} as date) as month_start_date,
        count(distinct f.customer_id) as new_customers,
        sum(case when r.order_timestamp = f.first_order_timestamp then r.line_total_amount else 0 end) as first_order_revenue,
        sum(case
            when r.order_timestamp < {{ dbt.dateadd('day', 90, 'f.first_order_timestamp') }}
                then r.line_total_amount
            else 0
        end) as revenue_first_90_days
    from firsts as f
    inner join orders as r
        on r.customer_id = f.customer_id
    group by 1  -- noqa: AM06
),

spend as (
    select
        d.month_start_date,
        sum(s.spend_amount) as marketing_spend
    from {{ live('fact_marketing_spend_daily') }} as s
    inner join {{ source('pub_reference_data', 'dim_date') }} as d
        on s.date_key = d.date_key
    group by d.month_start_date
),

months as (
    select a.month_start_date from acquired as a
    union distinct
    select s.month_start_date from spend as s
)

select
    {{ grain_key(['m.month_start_date']) }} as customer_acquisition_key,
    m.month_start_date,
    {{ date_key('m.month_start_date') }} as month_start_date_key,
    coalesce(s.marketing_spend, 0) as marketing_spend,
    coalesce(a.new_customers, 0) as new_customers,
    coalesce(a.first_order_revenue, 0) as first_order_revenue,
    coalesce(a.revenue_first_90_days, 0) as revenue_first_90_days,
    case when a.new_customers > 0 then coalesce(s.marketing_spend, 0) / a.new_customers end as customer_acquisition_cost,
    case when a.new_customers > 0 then a.first_order_revenue / a.new_customers end as average_first_order_value,
    case when a.new_customers > 0 then a.revenue_first_90_days / a.new_customers end as revenue_per_new_customer_90_days,
    case when s.marketing_spend > 0 then a.revenue_first_90_days / s.marketing_spend end as revenue_90_days_to_cac
from months as m
left join acquired as a
    on a.month_start_date = m.month_start_date
left join spend as s
    on s.month_start_date = m.month_start_date
