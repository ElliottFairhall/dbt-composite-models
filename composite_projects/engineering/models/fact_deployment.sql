{{ config(materialized='incremental', unique_key='deployment_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('engineering', 'stg_fact_deployment'),
    'deployment_key',
    ['deployment_id', 'source_system'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'repo_key', 'model': 'dim_repository', 'domain': 'engineering', 'ids': ['repo_id', 'source_system'], 'history': false, 'key': 'repo_key'},
    ],
    event_ts='f.record_updated_timestamp',
    date_keys=[('deployed_date_key', 'deployed_at')],
    time_keys=[],
    calculated=[
        ('is_production', "(f.environment = 'production')"),
        ('is_success', "(f.status = 'success')"),
    ],
    codes=[('environment', 'deployment_environment'), ('status', 'deployment_status')]
) }}
