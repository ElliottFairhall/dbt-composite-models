{{ config(materialized='view') }}

-- One row per table from its latest recorded run: the worst of its table-level score and its scored columns, with
-- freshness and the change in rows since the run before.
with ranked as (
    select
        m.*,
        dense_rank() over (partition by m.table_name order by m.metric_date desc) as run_rank
    from {{ ref('dq_metrics') }} as m
),

latest as (
    select * from ranked
    where run_rank = 1
),

previous as (
    select * from ranked
    where run_rank = 2 and column_name is null
),

tables as (
    select * from latest
    where column_name is null
),

columns as (
    select
        table_name,
        count(*) as columns_checked,
        sum(case when overall_dq_score is not null then 1 else 0 end) as columns_scored,
        min(overall_dq_score) as worst_column_score,
        sum(coalesce(invalid_count, 0)) as invalid_values
    from latest
    where column_name is not null
    group by table_name
)

select
    t.table_name,
    t.metric_date,
    t.total_records,
    p.total_records as previous_records,
    case
        when p.total_records > 0
            then round(100.0 * (t.total_records - p.total_records) / p.total_records, 2)
    end as row_change_pct,
    t.duplicate_count,
    t.orphaned_records as waiting_for_a_record,
    t.freshness_hours,
    coalesce(c.columns_checked, 0) as columns_checked,
    coalesce(c.columns_scored, 0) as columns_scored,
    coalesce(c.invalid_values, 0) as invalid_values,
    c.worst_column_score,
    least(coalesce(t.overall_dq_score, 100), coalesce(c.worst_column_score, 100)) as table_score,
    {{ dq_status("case when t.overall_dq_score is null and c.worst_column_score is null then null else least(coalesce(t.overall_dq_score, 100), coalesce(c.worst_column_score, 100)) end") }}
        as table_status
from tables as t
left join columns as c on c.table_name = t.table_name
left join previous as p on p.table_name = t.table_name
