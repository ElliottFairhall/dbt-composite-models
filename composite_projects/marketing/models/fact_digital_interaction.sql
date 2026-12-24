{{ config(materialized='incremental', unique_key='digital_interaction_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('marketing', 'stg_fact_digital_interaction'),
    'digital_interaction_key',
    ['event_id', 'session_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'channel_key', 'model': 'dim_channel', 'domain': 'reference_data', 'ids': ['channel_id'], 'history': false, 'key': 'channel_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'creative_key', 'model': 'dim_creative', 'domain': 'marketing', 'ids': ['creative_id'], 'history': true, 'key': 'creative_key'},
        {'column': 'offer_key', 'model': 'dim_offer', 'domain': 'marketing', 'ids': ['offer_id'], 'history': true, 'key': 'offer_key'},
        {'column': 'device_key', 'model': 'dim_device', 'domain': 'reference_data', 'ids': ['device_id'], 'history': false, 'key': 'device_key'},
    ],
    event_ts='f.event_timestamp',
    date_keys=[('date_key', 'event_timestamp')],
    time_keys=[('time_key', 'event_timestamp')]
) }}
