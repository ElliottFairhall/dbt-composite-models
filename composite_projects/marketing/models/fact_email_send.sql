{{ config(materialized='incremental', unique_key='email_send_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('marketing', 'stg_fact_email_send'),
    'email_send_key',
    ['message_id', 'source_system'],
    'load_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'channel_key', 'model': 'dim_marketing_channel', 'domain': 'marketing', 'ids': ['channel_id'], 'history': false, 'key': 'channel_key'},
    ],
    event_ts='f.send_timestamp',
    date_keys=[('send_date_key', 'send_timestamp')],
    time_keys=[('send_time_key', 'send_timestamp')]
) }}
