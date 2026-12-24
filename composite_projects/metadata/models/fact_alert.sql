{{ config(materialized='table') }}

-- Alerts raised from the run log (a failed model, a failing or warning test) and from the latest data quality scores.
-- A run-log alert is Resolved when the same node passed on a later run. Data quality alerts are Open while the latest
-- score is below PASS. Severity and owner are placeholders.
with failures as (
    select
        l.*,
        -- a model with status 'warn' (dbt v2 only) was built but raised a warning; it is not a failure
        case
            when l.resource_type <> 'test' and l.status = 'warn' then 'Pipeline Warning'
            when l.resource_type <> 'test' then 'Pipeline Failure'
            when l.status = 'warn' then 'Test Warning'
            else 'Test Failure'
        end as alert_type,
        case
            when l.resource_type <> 'test' and l.status = 'warn' then 'Low'
            when l.resource_type <> 'test' then 'Critical'
            when l.status = 'warn' then 'Medium'
            else 'High'
        end as severity
    from {{ ref('dbt_run_log') }} as l
    where
        l.status in ('error', 'fail', 'warn')
        and l.completed_at is not null
),

later_pass as (
    select
        node_id,
        max(completed_at) as passed_at
    from {{ ref('dbt_run_log') }}
    where
        status in ('success', 'pass')
        or (status = 'warn' and resource_type <> 'test')  -- a model that built with a warning (dbt v2)
    group by node_id
),

from_runs as (
    select
        f.invocation_id || ':' || f.node_id as alert_id,
        f.alert_type,
        f.severity,
        f.node_name || ': ' || coalesce(nullif(f.message, ''), f.status) as alert_message,
        case when f.resource_type <> 'test' then md5(f.invocation_id || '|' || f.node_id) end as related_pipeline_run_key,
        f.completed_at as raised_at,
        case when p.passed_at > f.completed_at then 'Resolved' else 'Open' end as status,
        case when p.passed_at > f.completed_at then 'Passed on a later run' end as resolution_message,
        'dbt' as source_system
    from failures as f
    left join later_pass as p on p.node_id = f.node_id
),

from_quality as (
    select
        'dq:' || table_name || ':' || cast(metric_date as varchar) as alert_id,
        'Data Quality' as alert_type,
        case table_status when 'FAIL' then 'High' else 'Medium' end as severity,
        table_name || ' scored ' || cast(table_score as varchar) || ' (' || table_status || ')' as alert_message,
        cast(null as varchar) as related_pipeline_run_key,
        cast(metric_date as timestamp) as raised_at,
        'Open' as status,
        cast(null as varchar) as resolution_message,
        'dq_scores' as source_system
    from {{ source('pub_data_quality', 'dq_scores') }}
    where table_status in ('FAIL', 'WARN')
),

alerts as (
    select * from from_runs
    union all
    select * from from_quality
)

select
    md5(alert_id) as alert_key,
    alert_id,
    alert_type,
    severity,
    alert_message,
    related_pipeline_run_key,
    extract(year from raised_at) * 10000 + extract(month from raised_at) * 100 + extract(day from raised_at) as date_key,
    extract(hour from raised_at) * 10000 + extract(minute from raised_at) * 100 + extract(second from raised_at) as time_key,
    '{{ var("alert_owner_team", "Data Engineering") }}' as owner_team,
    status,
    resolution_message,
    source_system,
    cast(null as bigint) as batch_id,
    raised_at as record_created_timestamp,
    raised_at as record_updated_timestamp
from alerts
