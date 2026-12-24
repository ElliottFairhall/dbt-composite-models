{{ config(materialized='incremental', unique_key='payment_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('payments', 'stg_fact_payment'),
    'payment_key',
    ['order_id', 'payment_timestamp'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'fact': true, 'column': 'order_line_key', 'model': 'fact_order', 'domain': 'orders', 'ids': ['order_id', 'order_line_number'], 'history': false, 'key': 'order_line_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'channel_key', 'model': 'dim_channel', 'domain': 'reference_data', 'ids': ['channel_id'], 'history': false, 'key': 'channel_key'},
    ],
    event_ts='f.payment_timestamp',
    date_keys=[('date_key', 'payment_timestamp')],
    time_keys=[('time_key', 'payment_timestamp')]
) }}
