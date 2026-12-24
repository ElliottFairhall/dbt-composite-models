{{ config(materialized='incremental', unique_key='commission_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('sales_crm', 'stg_fact_commission'),
    'commission_key',
    ['commission_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'opportunity_key', 'model': 'dim_opportunity', 'domain': 'sales_crm', 'ids': ['opportunity_id'], 'history': true, 'key': 'opportunity_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.period_start_date',
    date_keys=[('period_start_date_key', 'period_start_date'), ('paid_date_key', 'paid_date')],
    time_keys=[]
) }}
