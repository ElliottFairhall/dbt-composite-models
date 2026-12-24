{{ config(materialized='incremental', unique_key='spend_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('finance', 'stg_fact_corporate_spend'),
    'spend_key',
    ['transaction_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'vendor_key', 'model': 'dim_vendor', 'domain': 'reference_data', 'ids': ['vendor_id'], 'history': true, 'key': 'vendor_key'},
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'gl_account_key', 'model': 'dim_gl_account', 'domain': 'finance', 'ids': ['gl_account_id'], 'history': true, 'key': 'gl_account_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
        {'column': 'approved_by_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['approved_by_employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.transaction_date',
    date_keys=[('transaction_date_key', 'transaction_date')],
    time_keys=[]
) }}
