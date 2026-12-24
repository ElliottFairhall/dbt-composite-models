{{ config(materialized='incremental', unique_key='business_unit_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('reference_data', 'stg_dim_business_unit'),
    'business_unit_key',
    ['business_unit_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[],
    self_links=[]
) }}
