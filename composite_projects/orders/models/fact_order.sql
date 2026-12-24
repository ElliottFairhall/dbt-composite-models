{{ config(materialized='incremental', unique_key='order_line_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('orders', 'stg_fact_order'),
    'order_line_key',
    ['order_id', 'order_line_number'],
    'load_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_code'], 'history': true, 'key': 'currency_key'},
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'fulfillment_location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['fulfillment_location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'membership_key', 'model': 'dim_membership', 'domain': 'customers', 'ids': ['membership_id'], 'history': true, 'key': 'membership_key'},
    ],
    event_ts='f.order_timestamp',
    date_keys=[('date_key', 'order_timestamp')],
    time_keys=[('time_key', 'order_timestamp')],
    codes=[('order_channel', 'order_channel'), ('order_status', 'order_status')]
) }}
