{{ config(materialized='incremental', unique_key='list_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('email_marketing', 'stg_dim_email_list'),
    'list_key',
    ['list_id', 'source_system'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[],
    self_links=[],
    calculated=[
        ('is_active', 'true'),
    ]
) }}
