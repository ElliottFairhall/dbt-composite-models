{{ config(materialized='incremental', unique_key='pr_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('engineering', 'stg_fact_pull_request'),
    'pr_key',
    ['pr_id', 'source_system'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'repo_key', 'model': 'dim_repository', 'domain': 'engineering', 'ids': ['repo_id', 'source_system'], 'history': false, 'key': 'repo_key'},
        {'column': 'author_key', 'model': 'dim_engineer', 'domain': 'engineering', 'ids': ['author_id', 'source_system'], 'history': true, 'key': 'engineer_key'},
    ],
    event_ts='f.record_updated_timestamp',
    date_keys=[('created_date_key', 'created_at'), ('merged_date_key', 'merged_at')],
    time_keys=[],
    calculated=[
        ('cycle_time_hours', dbt.datediff("f.created_at", "f.merged_at", "hour")),
        ('time_to_first_review_hours', dbt.datediff("f.created_at", "f.first_review_at", "hour")),
    ]
) }}
