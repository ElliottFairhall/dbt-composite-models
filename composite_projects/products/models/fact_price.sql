{{ config(materialized='incremental', unique_key='price_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('products', 'stg_fact_price'),
    'price_key',
    ['price_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.valid_from_date',
    date_keys=[('valid_from_date_key', 'valid_from_date'), ('valid_to_date_key', 'valid_to_date')],
    time_keys=[]
) }}
