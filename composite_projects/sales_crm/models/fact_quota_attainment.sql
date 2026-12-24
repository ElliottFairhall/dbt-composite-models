{{ config(materialized='table') }}

-- Quota attainment, one row per quota: the won opportunities the quota owner closed in the quota
-- period, counted for a count quota (one sent with quota_count and no quota_amount) and summed
-- otherwise, against the target. A deal counts at its own amount when it is in the quota's currency,
-- and at its reporting-currency amount when the quota is in the reporting currency. Otherwise the
-- value is unknown: won_amount is empty rather than a mix of currencies.
{%- set is_count %}(q.quota_count is not null and q.quota_amount is null){% endset %}

with won as (
    select
        o.owner_id,
        o.closed_date,
        o.amount,
        o.currency_code,
        o.amount_reporting_currency
    from {{ live('dim_opportunity') }} as o
    where
        o.is_current
        and o.is_won
        and o.opportunity_key <> '-1'
),

valued as (
    select
        q.sales_quota_key,
        w.owner_id,
        case
            when w.currency_code = q.currency_code or w.currency_code is null or q.currency_code is null
                then w.amount
            when q.currency_code = {{ reporting_currency() }} then w.amount_reporting_currency
        end as deal_value
    from {{ live('fact_sales_quota') }} as q
    left join won as w
        on
            w.owner_id = q.owner_id
            and w.closed_date >= q.quota_period_start_date
            and w.closed_date <= coalesce(q.quota_period_end_date, q.quota_period_start_date)
),

attained as (
    select
        v.sales_quota_key,
        count(v.owner_id) as won_deal_count,
        count(v.owner_id) - count(v.deal_value) as unvalued_deal_count,
        case when count(v.owner_id) = count(v.deal_value) then coalesce(sum(v.deal_value), 0) end as won_amount
    from valued as v
    group by v.sales_quota_key
)

select
    q.sales_quota_key as quota_attainment_key,
    q.sales_quota_key,
    q.owner_key,
    q.owner_id,
    q.team_name,
    q.territory_name,
    q.quota_type,
    q.quota_period_name,
    q.quota_period_start_date,
    q.quota_period_end_date,
    q.quota_period_start_date_key,
    q.currency_code,
    coalesce(q.quota_amount, q.quota_count) as quota_target,
    a.won_deal_count,
    a.unvalued_deal_count,
    a.won_amount,
    case when {{ is_count }} then a.won_deal_count else a.won_amount end as achieved,
    case
        when coalesce(q.quota_amount, q.quota_count) <> 0
            then
                (case when {{ is_count }} then a.won_deal_count else a.won_amount end)
                / coalesce(q.quota_amount, q.quota_count)
    end as attainment_pct
from {{ live('fact_sales_quota') }} as q
inner join attained as a
    on a.sales_quota_key = q.sales_quota_key
