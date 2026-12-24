{{ config(materialized='incremental', unique_key='performance_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('marketing', 'stg_fact_campaign_performance'),
    'performance_key',
    ['campaign_id', 'customer_id', 'date_key', 'event_timestamp'],
    'load_timestamp desc',
    links=[
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
    ],
    event_ts='f.event_timestamp',
    date_keys=[('date_key', 'event_timestamp')],
    time_keys=[]
) }}
