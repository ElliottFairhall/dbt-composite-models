{{ config(materialized='incremental', unique_key='exchange_rate_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('reference_data', 'stg_fact_exchange_rate'),
    'exchange_rate_key',
    ['rate_date', 'from_currency_code', 'to_currency_code', 'rate_type'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'from_currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['from_currency_code'], 'history': true, 'key': 'currency_key'},
        {'column': 'to_currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['to_currency_code'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.rate_date',
    date_keys=[('rate_date_key', 'rate_date')],
    time_keys=[]
) }}
