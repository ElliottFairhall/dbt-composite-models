{{ config(materialized='incremental', unique_key='interaction_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('customer_service', 'stg_fact_customer_interaction'),
    'interaction_key',
    ['source_system', 'interaction_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'channel_key', 'model': 'dim_channel', 'domain': 'reference_data', 'ids': ['channel_id'], 'history': false, 'key': 'channel_key'},
        {'column': 'device_key', 'model': 'dim_device', 'domain': 'reference_data', 'ids': ['device_id'], 'history': false, 'key': 'device_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'promotion_key', 'model': 'dim_promotion', 'domain': 'reference_data', 'ids': ['promotion_id'], 'history': true, 'key': 'promotion_key'},
    ],
    event_ts='f.interaction_timestamp',
    date_keys=[('date_key', 'interaction_timestamp')],
    time_keys=[('time_key', 'interaction_timestamp')]
) }}
