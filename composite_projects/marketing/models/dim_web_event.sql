{{ config(materialized='incremental', unique_key='web_event_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('marketing', 'stg_dim_web_event'),
    'web_event_key',
    ['event_name', 'web_property_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[],
    self_links=[]
) }}
