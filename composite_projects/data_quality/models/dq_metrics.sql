{{ config(materialized='incremental', full_refresh=false, on_schema_change='append_new_columns') }}

-- The table the scores are recorded into by `dbt run-operation record_dq_metrics`. This select only gives it its shape;
-- it never adds rows and a full refresh never empties it, so the history is kept. Same columns as
-- MODELS_DB.METADATA.DATA_QUALITY_METRICS, plus the run and freshness. One row per model (column_name is null) and one
-- row per column. completeness_pct is scored only for required columns; the rest are recorded for information.
select
    cast(null as varchar) as run_id,
    cast(null as date) as metric_date,
    cast(null as varchar) as table_name,
    cast(null as varchar) as column_name,
    cast(null as bigint) as total_records,
    cast(null as bigint) as null_count,
    cast(null as decimal(7, 2)) as completeness_pct,
    cast(null as bigint) as invalid_count,
    cast(null as decimal(7, 2)) as validity_pct,
    cast(null as bigint) as duplicate_count,
    cast(null as decimal(7, 2)) as uniqueness_pct,
    cast(null as bigint) as orphaned_records,
    cast(null as decimal(7, 2)) as consistency_pct,
    cast(null as bigint) as freshness_hours,
    cast(null as decimal(7, 2)) as overall_dq_score,
    cast(null as varchar) as dq_status,
    cast(null as timestamp) as load_timestamp
where 1 = 0
