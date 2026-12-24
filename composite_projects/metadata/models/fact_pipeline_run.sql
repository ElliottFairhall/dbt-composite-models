{{ config(materialized='table') }}

-- One row per model, seed or snapshot run, from dbt_run_log. dbt reports one row count per statement, so it is
-- rows_processed; inserted, updated and deleted are not split out. Reads the log as it stood before this run, so it
-- lags one invocation behind.
select
    md5(invocation_id || '|' || node_id) as pipeline_run_key,
    node_name as pipeline_name,
    invocation_id || ':' || node_name as pipeline_run_id,
    started_at as start_timestamp,
    completed_at as end_timestamp,
    -- dbt v2 gives a model that built but raised a warning the status 'warn' (dbt 1.x reports 'success'): it ran.
    case status
        when 'success' then 'Success'
        when 'warn' then 'Success'
        when 'error' then 'Failed'
        when 'skipped' then 'Skipped'
        else status
    end as status,
    rows_affected as rows_processed,
    cast(null as bigint) as rows_inserted,
    cast(null as bigint) as rows_updated,
    cast(null as bigint) as rows_deleted,
    nullif(message, '') as error_message,
    trigger_type,
    'dbt' as source_system,
    node_name as target_object,
    cast(null as bigint) as batch_id,
    completed_at as record_created_timestamp,
    completed_at as record_updated_timestamp
from {{ ref('dbt_run_log') }}
where
    resource_type <> 'test'
    and started_at is not null
