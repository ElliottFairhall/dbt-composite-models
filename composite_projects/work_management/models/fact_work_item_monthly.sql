{{ config(
    materialized='table',
    enabled=(var('domains', none) is none or 'work_management' in var('domains'))
) }}

-- Work items by month and project. Opened counts items by the month they were created, completed counts items
-- by the month they were completed; backlog_end_count is items created so far less items completed so far.
with opened as (
    select
        cast({{ dbt.date_trunc('month', 'w.created_timestamp') }} as date) as month_start_date,
        w.project_key,
        count(*) as opened_count
    from {{ live('dim_work_item') }} as w
    where
        w.work_item_key <> '-1'
        and w.created_timestamp is not null
    group by 1, 2
),

closed as (
    select
        cast({{ dbt.date_trunc('month', 'w.completed_timestamp') }} as date) as month_start_date,
        w.project_key,
        count(*) as completed_count,
        sum(case when w.is_late then 1 else 0 end) as late_completed_count,
        sum(coalesce(w.story_points, 0)) as completed_story_points,
        avg(w.cycle_time_days) as avg_cycle_time_days
    from {{ live('dim_work_item') }} as w
    where
        w.work_item_key <> '-1'
        and w.completed_timestamp is not null
    group by 1, 2
),

months as (
    select
        o.month_start_date,
        o.project_key
    from opened as o
    union distinct
    select
        c.month_start_date,
        c.project_key
    from closed as c
),

joined as (
    select
        m.month_start_date,
        m.project_key,
        coalesce(o.opened_count, 0) as opened_count,
        coalesce(c.completed_count, 0) as completed_count,
        coalesce(c.late_completed_count, 0) as late_completed_count,
        coalesce(c.completed_story_points, 0) as completed_story_points,
        c.avg_cycle_time_days
    from months as m
    left join opened as o
        on o.month_start_date = m.month_start_date and o.project_key = m.project_key
    left join closed as c
        on c.month_start_date = m.month_start_date and c.project_key = m.project_key
)

select
    {{ grain_key(['j.month_start_date', 'j.project_key']) }} as work_item_monthly_key,
    j.month_start_date,
    {{ date_key('j.month_start_date') }} as month_start_date_key,
    j.project_key,
    j.opened_count,
    j.completed_count,
    sum(j.opened_count - j.completed_count) over (
        partition by j.project_key order by j.month_start_date rows between unbounded preceding and current row
    ) as backlog_end_count,
    j.late_completed_count,
    j.completed_story_points,
    j.avg_cycle_time_days
from joined as j
