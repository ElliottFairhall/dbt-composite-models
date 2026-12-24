{{ config(materialized='incremental', unique_key='build_run_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('engineering', 'stg_fact_build_run'),
    'build_run_key',
    ['build_run_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'repo_key', 'model': 'dim_repository', 'domain': 'engineering', 'ids': ['repo_id', 'source_system'], 'history': false, 'key': 'repo_key'},
    ],
    event_ts='f.run_started_at',
    date_keys=[('run_started_at_key', 'run_started_at')],
    time_keys=[]
) }}
