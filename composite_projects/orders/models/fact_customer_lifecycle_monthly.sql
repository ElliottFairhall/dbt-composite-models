{{ config(materialized='table') }}

-- Customer lifecycle, one row per month with orders or churn: active customers, new (first order),
-- retained (also ordered the month before), reactivated (back after a gap of a month or more) and
-- churned (ordered the month before but not this month). A customer is the order's customer_id.
with active as (
    select distinct
        o.customer_id,
        cast({{ dbt.date_trunc('month', 'o.order_timestamp') }} as date) as month_start_date
    from {{ live('fact_order') }} as o
    where
        o.customer_id is not null
        and o.order_timestamp is not null
),

sequenced as (
    select
        a.customer_id,
        a.month_start_date,
        lag(a.month_start_date) over (partition by a.customer_id order by a.month_start_date) as previous_month,
        lead(a.month_start_date) over (partition by a.customer_id order by a.month_start_date) as next_month
    from active as a
),

movements as (
    select
        s.month_start_date,
        1 as is_active,
        case when s.previous_month is null then 1 else 0 end as is_new,
        case
            when s.previous_month = cast({{ dbt.dateadd('month', -1, 's.month_start_date') }} as date)
                then 1
            else 0
        end as is_retained,
        case
            when s.previous_month < cast({{ dbt.dateadd('month', -1, 's.month_start_date') }} as date)
                then 1
            else 0
        end as is_reactivated,
        0 as is_churned
    from sequenced as s
    union all
    -- a customer with no order the month after an active month churned in that month
    select
        cast({{ dbt.dateadd('month', 1, 's.month_start_date') }} as date),
        0,
        0,
        0,
        0,
        1
    from sequenced as s
    where
        (s.next_month is null or s.next_month > cast({{ dbt.dateadd('month', 1, 's.month_start_date') }} as date))
        and cast({{ dbt.dateadd('month', 1, 's.month_start_date') }} as date) <= current_date
)

select
    {{ grain_key(['m.month_start_date']) }} as customer_lifecycle_key,
    m.month_start_date,
    {{ date_key('m.month_start_date') }} as month_start_date_key,
    sum(m.is_active) as active_customers,
    sum(m.is_new) as new_customers,
    sum(m.is_retained) as retained_customers,
    sum(m.is_reactivated) as reactivated_customers,
    sum(m.is_churned) as churned_customers
from movements as m
group by m.month_start_date
