{{ config(materialized='incremental', unique_key='inventory_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('products', 'stg_fact_inventory'),
    'inventory_key',
    ['product_id', 'location_id', 'date_key'],
    'load_timestamp desc',
    links=[
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
    ],
    event_ts='f.snapshot_date',
    date_keys=[('date_key', 'snapshot_date')],
    time_keys=[],
    codes=[('stock_status', 'stock_status')]
) }}
