{{ config(materialized='incremental', unique_key='device_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('reference_data', 'stg_dim_device'),
    'device_key',
    ['device_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[],
    self_links=[]
) }}
