{{ config(materialized='incremental', unique_key='payroll_summary_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('workforce', 'stg_fact_payroll_summary'),
    'payroll_summary_key',
    ['employee_id', 'pay_period_start_date'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.pay_period_start_date',
    date_keys=[],
    time_keys=[]
) }}
