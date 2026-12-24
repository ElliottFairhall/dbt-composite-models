{{ config(materialized='incremental', unique_key='session_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('marketing', 'stg_fact_web_session'),
    'session_key',
    ['session_id', 'web_property_id'],
    'load_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'device_key', 'model': 'dim_device', 'domain': 'reference_data', 'ids': ['device_id'], 'history': false, 'key': 'device_key'},
        {'column': 'landing_page_key', 'model': 'dim_web_page', 'domain': 'marketing', 'ids': ['landing_page_id', 'web_property_id'], 'history': false, 'key': 'web_page_key'},
        {'column': 'exit_page_key', 'model': 'dim_web_page', 'domain': 'marketing', 'ids': ['exit_page_id', 'web_property_id'], 'history': false, 'key': 'web_page_key'},
        {'column': 'channel_key', 'model': 'dim_marketing_channel', 'domain': 'marketing', 'ids': ['channel_id'], 'history': false, 'key': 'channel_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
    ],
    event_ts='f.session_start_timestamp',
    date_keys=[('session_start_date_key', 'session_start_timestamp')],
    time_keys=[('session_start_time_key', 'session_start_timestamp')]
) }}
