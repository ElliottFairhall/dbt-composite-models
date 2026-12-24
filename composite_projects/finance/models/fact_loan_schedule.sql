{{ config(materialized='incremental', unique_key='loan_schedule_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('finance', 'stg_fact_loan_schedule'),
    'loan_schedule_key',
    ['loan_schedule_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'loan_key', 'model': 'dim_loan', 'domain': 'finance', 'ids': ['loan_id'], 'history': true, 'key': 'loan_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.period_date',
    date_keys=[('period_date_key', 'period_date')],
    time_keys=[]
) }}
