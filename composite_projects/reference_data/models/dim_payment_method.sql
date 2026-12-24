{{ config(materialized='incremental', unique_key='payment_method_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('reference_data', 'stg_dim_payment_method'),
    'payment_method_key',
    ['payment_method_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[],
    self_links=[]
) }}
