{{ config(materialized='incremental', unique_key='payout_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('payments', 'stg_fact_payout'),
    'payout_key',
    ['payout_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.payout_date',
    date_keys=[('payout_date_key', 'payout_date')],
    time_keys=[]
) }}
