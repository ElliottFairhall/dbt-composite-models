{{ config(materialized='incremental', unique_key='order_return_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('orders', 'stg_fact_order_return'),
    'order_return_key',
    ['order_id', 'order_line_number', 'return_reason_code'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'fact': true, 'column': 'order_line_key', 'model': 'fact_order', 'domain': 'orders', 'ids': ['order_id', 'order_line_number'], 'history': false, 'key': 'order_line_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
    ],
    event_ts=date_from_key('f.date_key'),
    date_keys=[],
    time_keys=[]
) }}
