{{ config(materialized='incremental', unique_key='feature_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('product_analytics', 'stg_dim_event_type'),
    'feature_key',
    ['event_type_id', 'source_system'],
    'load_timestamp desc, record_updated_timestamp desc'
) }}
