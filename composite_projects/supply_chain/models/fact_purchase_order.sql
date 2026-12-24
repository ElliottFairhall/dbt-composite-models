{{ config(materialized='incremental', unique_key='purchase_order_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('supply_chain', 'stg_fact_purchase_order'),
    'purchase_order_key',
    ['purchase_order_id', 'purchase_order_line_number'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'vendor_key', 'model': 'dim_vendor', 'domain': 'reference_data', 'ids': ['vendor_id'], 'history': true, 'key': 'vendor_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
    ],
    event_ts='f.expected_delivery_date',
    date_keys=[],
    time_keys=[],
    codes=[('status', 'purchase_order_status')]
) }}
