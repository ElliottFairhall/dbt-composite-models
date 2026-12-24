{{ config(materialized='incremental', unique_key='channel_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('reference_data', 'stg_dim_channel'),
    'channel_key',
    ['channel_code'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[],
    self_links=[],
    codes=[('channel_group', 'channel_group')]
) }}
