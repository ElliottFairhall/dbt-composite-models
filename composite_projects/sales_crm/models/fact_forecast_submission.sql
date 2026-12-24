{{ config(materialized='incremental', unique_key='forecast_submission_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('sales_crm', 'stg_fact_forecast_submission'),
    'forecast_submission_key',
    ['submission_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'territory_key', 'model': 'dim_territory', 'domain': 'sales_crm', 'ids': ['territory_id'], 'history': true, 'key': 'territory_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.submitted_date',
    date_keys=[('submitted_date_key', 'submitted_date'), ('period_start_date_key', 'period_start_date')],
    time_keys=[]
) }}
