{{ config(materialized='incremental', unique_key='spend_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('marketing', 'stg_fact_marketing_spend_daily'),
    'spend_key',
    ['date_key', 'channel_id', 'campaign_id'],
    'load_timestamp desc',
    links=[
        {'column': 'channel_key', 'model': 'dim_marketing_channel', 'domain': 'marketing', 'ids': ['channel_id'], 'history': false, 'key': 'channel_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
    ],
    event_ts=date_from_key('f.date_key'),
    date_keys=[],
    time_keys=[]
) }}
