{{ config(
    materialized='table',
    enabled=(var('domains', none) is none or ('subscriptions' in var('domains') and 'reference_data' in var('domains')))
) }}

-- Recurring revenue retention, one row per currency and month from the first movement to the current
-- month: opening MRR, new, expansion, contraction, churn and reactivation, closing MRR, gross revenue
-- retention (opening less contraction and churn, over opening) and net revenue retention (adding
-- expansion). Contraction and churn are negative.
with movements as (
    select
        coalesce(m.currency, 'Unknown') as currency,
        cast({{ dbt.date_trunc('month', 'm.event_timestamp') }} as date) as month_start_date,
        sum(m.mrr_amount) as net_mrr_change,
        sum(case when m.movement_type = 'new' then m.mrr_amount else 0 end) as new_mrr,
        sum(case when m.movement_type = 'expansion' then m.mrr_amount else 0 end) as expansion_mrr,
        sum(case when m.movement_type = 'contraction' then m.mrr_amount else 0 end) as contraction_mrr,
        sum(case when m.movement_type = 'churn' then m.mrr_amount else 0 end) as churned_mrr,
        sum(case when m.movement_type = 'reactivation' then m.mrr_amount else 0 end) as reactivation_mrr,
        sum(case when m.movement_type = 'other' then m.mrr_amount else 0 end) as other_mrr
    from {{ live('fact_subscription_mrr_movement') }} as m
    where m.event_timestamp is not null
    group by 1, 2
),

currencies as (
    select
        m.currency,
        min(m.month_start_date) as first_month
    from movements as m
    group by m.currency  -- noqa: AM06
),

grid as (
    select
        c.currency,
        d.month_start_date,
        coalesce(m.net_mrr_change, 0) as net_mrr_change,
        coalesce(m.new_mrr, 0) as new_mrr,
        coalesce(m.expansion_mrr, 0) as expansion_mrr,
        coalesce(m.contraction_mrr, 0) as contraction_mrr,
        coalesce(m.churned_mrr, 0) as churned_mrr,
        coalesce(m.reactivation_mrr, 0) as reactivation_mrr,
        coalesce(m.other_mrr, 0) as other_mrr
    from currencies as c
    inner join (
        select distinct x.month_start_date
        from {{ source('pub_reference_data', 'dim_date') }} as x
        where x.full_date <= current_date
    ) as d
        on d.month_start_date >= c.first_month
    left join movements as m
        on
            m.currency = c.currency
            and m.month_start_date = d.month_start_date
),

running as (
    select
        g.currency,
        g.month_start_date,
        g.net_mrr_change,
        g.new_mrr,
        g.expansion_mrr,
        g.contraction_mrr,
        g.churned_mrr,
        g.reactivation_mrr,
        g.other_mrr,
        sum(g.net_mrr_change) over (
            partition by g.currency order by g.month_start_date
            rows between unbounded preceding and current row
        ) as closing_mrr
    from grid as g
)

select
    {{ grain_key(['r.currency', 'r.month_start_date']) }} as revenue_retention_key,
    r.currency,
    r.month_start_date,
    {{ date_key('r.month_start_date') }} as month_start_date_key,
    r.closing_mrr - r.net_mrr_change as opening_mrr,
    r.new_mrr,
    r.expansion_mrr,
    r.contraction_mrr,
    r.churned_mrr,
    r.reactivation_mrr,
    r.other_mrr,
    r.closing_mrr,
    case
        when r.closing_mrr - r.net_mrr_change > 0
            then
                (r.closing_mrr - r.net_mrr_change + r.contraction_mrr + r.churned_mrr)
                / (r.closing_mrr - r.net_mrr_change)
    end as gross_revenue_retention,
    case
        when r.closing_mrr - r.net_mrr_change > 0
            then
                (r.closing_mrr - r.net_mrr_change + r.expansion_mrr + r.contraction_mrr + r.churned_mrr)
                / (r.closing_mrr - r.net_mrr_change)
    end as net_revenue_retention
from running as r
