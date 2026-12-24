{{ config(materialized='incremental', unique_key='event_registration_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('marketing', 'stg_fact_event_registration'),
    'event_registration_key',
    ['registration_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
    ],
    event_ts='f.event_date',
    date_keys=[('event_date_key', 'event_date'), ('registered_date_key', 'registered_date')],
    time_keys=[]
) }}
