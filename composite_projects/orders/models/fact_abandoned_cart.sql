{{ config(materialized='incremental', unique_key='abandoned_cart_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('orders', 'stg_fact_abandoned_cart'),
    'abandoned_cart_key',
    ['cart_id', 'cart_line_number'],
    'load_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
    ],
    event_ts='f.abandoned_timestamp',
    date_keys=[('abandoned_date_key', 'abandoned_timestamp')],
    time_keys=[]
) }}
