{{ config(materialized='incremental', unique_key='repo_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('engineering', 'stg_dim_repository'),
    'repo_key',
    ['repo_id', 'source_system'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[],
    self_links=[],
    calculated=[
        ('is_active', '(not c.is_archived)'),
    ]
) }}
