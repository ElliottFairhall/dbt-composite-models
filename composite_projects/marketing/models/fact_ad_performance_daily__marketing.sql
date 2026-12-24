{{ config(materialized='incremental', unique_key='ad_performance_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('marketing', 'stg_fact_ad_performance_daily'),
    'ad_performance_key',
    ['ad_id', 'date_key', 'platform'],
    'load_timestamp desc',
    links=[
        {'column': 'ad_key', 'model': 'dim_ad__marketing', 'domain': 'marketing', 'ids': ['ad_id', 'platform'], 'history': true, 'key': 'ad_key'},
        {'column': 'ad_set_key', 'model': 'dim_ad_set', 'domain': 'marketing', 'ids': ['ad_set_id', 'platform'], 'history': true, 'key': 'ad_set_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'ad_account_key', 'model': 'dim_ad_account__marketing', 'domain': 'marketing', 'ids': ['ad_account_id', 'platform'], 'history': true, 'key': 'ad_account_key'},
    ],
    event_ts='f.performance_date',
    date_keys=[],
    time_keys=[]
) }}
