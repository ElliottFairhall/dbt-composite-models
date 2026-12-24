{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_product_user'),
    feed('product_analytics', 'stg_dim_product_user'),
    'user_key',
    ['user_id', 'source_system'],
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
    ]
) }}
