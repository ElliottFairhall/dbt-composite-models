{{ config(
    materialized='table',
    enabled=(var('domains', none) is none or ('workforce' in var('domains') and 'reference_data' in var('domains')))
) }}
-- the layout rule misreads the lines dbt.dateadd renders to
-- noqa: disable=LT02

-- Headcount, one row per month and department from the first hire to the current month: opening and
-- closing headcount, starters, leavers, transfers, the month's attrition rate (leavers over average
-- headcount) and average tenure. Hire and termination dates come from the current employee record.
-- The department is the one on the record version in force at the time, so a move does not rewrite
-- past months. In every row: opening + starters + transfers_in - leavers - transfers_out = closing.
with employees as (
    select
        e.employee_durable_key,
        coalesce(e.department, 'Unknown') as current_department,
        e.hire_date,
        e.termination_date
    from {{ live('dim_employee') }} as e
    where e.is_current
        and e.employee_key <> '-1'
        and e.hire_date is not null
),

versions as (
    select
        v.employee_durable_key,
        coalesce(v.department, 'Unknown') as department,
        v.effective_from,
        v.effective_to
    from {{ live('dim_employee') }} as v
    where v.employee_key <> '-1'
),

bounds as (
    select min(x.hire_date) as first_hire_date
    from employees as x
),

months as (
    select
        d.month_start_date,
        max(d.full_date) as month_end_date
    from {{ source('pub_reference_data', 'dim_date') }} as d
    inner join bounds as b
        on d.month_start_date >= {{ dbt.date_trunc('month', 'b.first_hire_date') }}
    where d.month_start_date <= current_date
    group by d.month_start_date
),

-- One row per employee and month worked. Their department is read just before from_before (the start
-- of the month, or the end of the hire day) and to_before (the end of the month, or of the last day).
employed as (
    select
        m.month_start_date,
        m.month_end_date,
        e.employee_durable_key,
        e.current_department,
        e.hire_date,
        case when e.hire_date >= m.month_start_date then 1 else 0 end as is_starter,
        case when e.termination_date <= m.month_end_date then 1 else 0 end as is_leaver,
        cast(case when e.hire_date >= m.month_start_date then {{ dbt.dateadd('day', 1, 'e.hire_date') }}
                  else m.month_start_date end as timestamp) as from_before,
        cast({{ dbt.dateadd('day', 1, 'case when e.termination_date <= m.month_end_date then e.termination_date else m.month_end_date end') }}
             as timestamp) as to_before
    from months as m
    inner join employees as e
        on e.hire_date <= m.month_end_date
        and (e.termination_date is null or e.termination_date >= m.month_start_date)
),

placed as (
    select
        s.month_start_date,
        s.month_end_date,
        s.hire_date,
        s.is_starter,
        s.is_leaver,
        case when a.employee_durable_key is null then s.current_department else a.department end
            as from_department,
        case when b.employee_durable_key is null then s.current_department else b.department end
            as to_department
    from employed as s
    left join versions as a
        on a.employee_durable_key = s.employee_durable_key
        and a.effective_from < s.from_before
        and a.effective_to >= s.from_before
    left join versions as b
        on b.employee_durable_key = s.employee_durable_key
        and b.effective_from < s.to_before
        and b.effective_to >= s.to_before
),

-- Each employee-month counts once where it began and once where it ended.
sides as (
    select
        p.month_start_date,
        p.month_end_date,
        p.from_department as department,
        1 - p.is_starter as opening_headcount,
        p.is_starter as starters,
        0 as leavers,
        0 as closing_headcount,
        0 as transfers_in,
        case when p.from_department <> p.to_department then 1 else 0 end as transfers_out,
        cast(null as integer) as tenure_months
    from placed as p
    union all
    select
        p.month_start_date,
        p.month_end_date,
        p.to_department as department,
        0 as opening_headcount,
        0 as starters,
        p.is_leaver as leavers,
        1 - p.is_leaver as closing_headcount,
        case when p.from_department <> p.to_department then 1 else 0 end as transfers_in,
        0 as transfers_out,
        case when p.is_leaver = 0 then {{ dbt.datediff('p.hire_date', 'p.month_end_date', 'month') }} end
            as tenure_months
    from placed as p
),

counted as (
    select
        s.month_start_date,
        s.month_end_date,
        s.department,
        sum(s.opening_headcount) as opening_headcount,
        sum(s.starters) as starters,
        sum(s.leavers) as leavers,
        sum(s.transfers_in) as transfers_in,
        sum(s.transfers_out) as transfers_out,
        sum(s.closing_headcount) as closing_headcount,
        avg(s.tenure_months) as average_tenure_months
    from sides as s
    group by s.month_start_date, s.month_end_date, s.department
)

select
    {{ grain_key(['c.month_start_date', 'c.department']) }} as headcount_key,
    c.month_start_date,
    {{ date_key('c.month_start_date') }} as month_start_date_key,
    c.month_end_date,
    c.department,
    c.opening_headcount,
    c.starters,
    c.leavers,
    c.transfers_in,
    c.transfers_out,
    c.closing_headcount,
    case when c.opening_headcount + c.closing_headcount > 0
         then c.leavers / ((c.opening_headcount + c.closing_headcount) / 2.0) end as attrition_rate,
    c.average_tenure_months
from counted as c
