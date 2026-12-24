{{ config(materialized='incremental', unique_key='touchpoint_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('marketing', 'stg_fact_attribution_touchpoint'),
    'touchpoint_key',
    ['touchpoint_id', 'source_system'],
    'load_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'channel_key', 'model': 'dim_marketing_channel', 'domain': 'marketing', 'ids': ['channel_id'], 'history': false, 'key': 'channel_key'},
        {'column': 'device_key', 'model': 'dim_device', 'domain': 'reference_data', 'ids': ['device_id'], 'history': false, 'key': 'device_key'},
        {'column': 'ad_key', 'model': 'dim_ad__marketing', 'domain': 'marketing', 'ids': ['ad_id', 'ad_platform'], 'history': true, 'key': 'ad_key'},
        {'column': 'web_page_key', 'model': 'dim_web_page', 'domain': 'marketing', 'ids': ['web_page_id', 'web_page_property_id'], 'history': false, 'key': 'web_page_key'},
        {'column': 'ad_account_key', 'model': 'dim_ad_account__marketing', 'domain': 'marketing', 'ids': ['ad_account_id', 'ad_account_platform'], 'history': true, 'key': 'ad_account_key'},
        {'fact': true, 'column': 'email_send_key', 'model': 'fact_email_send', 'domain': 'marketing', 'ids': ['email_message_id', 'source_system'], 'history': false, 'key': 'email_send_key'},
        {'fact': true, 'column': 'session_key', 'model': 'fact_web_session', 'domain': 'marketing', 'ids': ['session_id', 'web_page_property_id'], 'history': false, 'key': 'session_key'},
    ],
    event_ts='f.touchpoint_timestamp',
    date_keys=[('touchpoint_date_key', 'touchpoint_timestamp')],
    time_keys=[('touchpoint_time_key', 'touchpoint_timestamp')]
) }}
