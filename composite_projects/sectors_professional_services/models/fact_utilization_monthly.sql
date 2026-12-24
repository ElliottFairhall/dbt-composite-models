{{ config(
    materialized='table',
    enabled=((var('sectors', none) is none or 'professional_services' in var('sectors'))
             and (var('domains', none) is none or 'workforce' in var('domains')))
) }}

-- Utilisation, one row per month and employee, from approved and invoiced time. Utilisation is billable hours
-- over logged hours; for capacity-based utilisation divide billable hours by the employee's contracted hours.
with entries as (
    select
        cast({{ dbt.date_trunc('month', 't.work_date') }} as date) as month_start_date,
        t.employee_key,
        t.hours,
        t.billable_hours,
        t.bill_amount,
        t.cost_amount
    from {{ live('fact_timesheet_entry') }} as t
    where
        t.timesheet_entry_key <> '-1'
        and t.work_date is not null
        and t.entry_status in ('Approved', 'Invoiced')
),

summed as (
    select
        e.month_start_date,
        e.employee_key,
        sum(coalesce(e.hours, 0)) as total_hours,
        sum(coalesce(e.billable_hours, 0)) as billable_hours,
        sum(coalesce(e.bill_amount, 0)) as bill_amount,
        sum(coalesce(e.cost_amount, 0)) as cost_amount
    from entries as e
    group by e.month_start_date, e.employee_key
)

select
    {{ grain_key(['s.month_start_date', 's.employee_key']) }} as utilization_key,
    s.month_start_date,
    {{ date_key('s.month_start_date') }} as month_start_date_key,
    s.employee_key,
    s.total_hours,
    s.billable_hours,
    s.total_hours - s.billable_hours as non_billable_hours,
    {{ safe_divide('s.billable_hours * 100.0', 's.total_hours') }} as utilization_pct,
    s.bill_amount,
    s.cost_amount,
    s.bill_amount - s.cost_amount as margin_amount
from summed as s
