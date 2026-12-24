{{ config(materialized='incremental', unique_key='lease_schedule_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('finance', 'stg_fact_lease_schedule'),
    'lease_schedule_key',
    ['lease_schedule_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'lease_key', 'model': 'dim_lease', 'domain': 'finance', 'ids': ['lease_id'], 'history': true, 'key': 'lease_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.period_date',
    date_keys=[('period_date_key', 'period_date')],
    time_keys=[]
) }}
