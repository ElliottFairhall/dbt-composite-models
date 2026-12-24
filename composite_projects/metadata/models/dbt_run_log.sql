{{ config(materialized='incremental', full_refresh=false, on_schema_change='append_new_columns') }}

-- Every model, seed, snapshot and test result of every dbt invocation, appended by the on-run-end hook
-- log_run_results. This select only gives the table its shape; a full refresh never empties it.
-- Set --vars '{trigger_type: scheduled}' to label how a run started.
select
    cast(null as varchar) as invocation_id,
    cast(null as varchar) as node_id,
    cast(null as varchar) as node_name,
    cast(null as varchar) as resource_type,
    cast(null as varchar) as status,
    cast(null as timestamp) as started_at,
    cast(null as timestamp) as completed_at,
    cast(null as decimal(12, 3)) as execution_seconds,
    cast(null as bigint) as rows_affected,
    cast(null as varchar) as message,
    cast(null as varchar) as trigger_type,
    cast(null as varchar) as target_name
where 1 = 0
