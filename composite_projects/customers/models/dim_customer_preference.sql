{{ config(materialized='incremental', unique_key='preference_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('customers', 'stg_dim_customer_preference'),
    'preference_key',
    ['customer_id', 'preference_type'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
    ],
    self_links=[]
) }}
