{{ config(materialized='incremental', unique_key='channel_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('marketing', 'stg_dim_marketing_channel'),
    'channel_key',
    ['channel_name'],
    'load_timestamp desc',
    links=[],
    self_links=[]
) }}
