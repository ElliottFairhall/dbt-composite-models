{{ config(materialized='incremental', unique_key='job_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('recruiting', 'stg_dim_job_opening'),
    'job_key',
    ['job_id', 'source_system'],
    'stg_loaded_at desc',
    links=[],
    self_links=[],
    calculated=[
        ('is_open', "(c.status = 'open')"),
    ]
) }}
