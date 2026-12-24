{{ config(materialized='incremental', unique_key='usage_record_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('subscriptions', 'stg_fact_usage_record'),
    'usage_record_key',
    ['usage_record_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'subscription_key', 'model': 'dim_subscription', 'domain': 'subscriptions', 'ids': ['subscription_id'], 'history': true, 'key': 'subscription_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
    ],
    event_ts='f.usage_date',
    date_keys=[('usage_date_key', 'usage_date')],
    time_keys=[]
) }}
