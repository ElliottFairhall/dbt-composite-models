{{ config(materialized='incremental', unique_key='event_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('marketing', 'stg_fact_web_event'),
    'event_key',
    ['session_id', 'event_name', 'event_timestamp'],
    'load_timestamp desc',
    links=[
        {'column': 'web_event_key', 'model': 'dim_web_event', 'domain': 'marketing', 'ids': ['event_name', 'web_property_id'], 'history': false, 'key': 'web_event_key'},
        {'fact': true, 'column': 'session_key', 'model': 'fact_web_session', 'domain': 'marketing', 'ids': ['session_id', 'web_property_id'], 'history': false, 'key': 'session_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'web_page_key', 'model': 'dim_web_page', 'domain': 'marketing', 'ids': ['web_page_id', 'web_property_id'], 'history': false, 'key': 'web_page_key'},
        {'column': 'device_key', 'model': 'dim_device', 'domain': 'reference_data', 'ids': ['device_id'], 'history': false, 'key': 'device_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
    ],
    event_ts='f.event_timestamp',
    date_keys=[('event_date_key', 'event_timestamp')],
    time_keys=[('event_time_key', 'event_timestamp')]
) }}
