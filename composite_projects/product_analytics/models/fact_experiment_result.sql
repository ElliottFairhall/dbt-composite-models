{{ config(materialized='table') }}

-- Experiment results, one row per experiment and variant: users, conversions, conversion rate and
-- value, uplift against the control variant and a two-proportion z-score; |z| >= 1.96 is
-- significant at 95%. No correction for repeated looks or for several variants.
with variants as (
    select
        a.experiment_key,
        coalesce(a.variant_name, 'Unknown') as variant_name,
        max(case when a.is_control then 1 else 0 end) as is_control,
        count(*) as users,
        sum(case when a.is_converted then 1 else 0 end) as conversions,
        sum(coalesce(a.conversion_value, 0)) as conversion_value
    from {{ live('fact_experiment_assignment') }} as a
    group by 1, 2
),

control as (
    select
        v.experiment_key,
        sum(v.users) as control_users,
        sum(v.conversions) as control_conversions
    from variants as v
    where v.is_control = 1
    group by v.experiment_key  -- noqa: AM06
),

rates as (
    select
        v.experiment_key,
        v.variant_name,
        v.is_control = 1 as is_control,
        v.users,
        v.conversions,
        v.conversion_value,
        cast(v.conversions as double) / nullif(v.users, 0) as conversion_rate,
        c.control_users,
        cast(c.control_conversions as double) / nullif(c.control_users, 0) as control_conversion_rate,
        cast(v.conversions + c.control_conversions as double) / nullif(v.users + c.control_users, 0) as pooled_rate
    from variants as v
    left join control as c
        on c.experiment_key = v.experiment_key
),

scored as (
    select
        r.experiment_key,
        r.variant_name,
        r.is_control,
        r.users,
        r.conversions,
        r.conversion_value,
        r.conversion_rate,
        r.control_users,
        r.control_conversion_rate,
        r.pooled_rate,
        case
            when not r.is_control and r.pooled_rate > 0 and r.pooled_rate < 1
                then
                    (r.conversion_rate - r.control_conversion_rate)
                    / sqrt(r.pooled_rate * (1 - r.pooled_rate) * (1.0 / r.users + 1.0 / r.control_users))
        end as z_score
    from rates as r
)

select
    {{ grain_key(['s.experiment_key', 's.variant_name']) }} as experiment_result_key,
    s.experiment_key,
    s.variant_name,
    s.is_control,
    s.users,
    s.conversions,
    s.conversion_rate,
    s.conversion_value,
    s.conversion_value / nullif(s.users, 0) as value_per_user,
    s.control_conversion_rate,
    case
        when not s.is_control and s.control_conversion_rate > 0
            then s.conversion_rate / s.control_conversion_rate - 1
    end as relative_uplift,
    s.z_score,
    abs(s.z_score) >= 1.96 as is_significant_95
from scored as s
