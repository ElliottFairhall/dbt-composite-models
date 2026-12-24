{{ config(materialized='incremental', unique_key='sales_quota_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('sales_crm', 'stg_fact_sales_quota'),
    'sales_quota_key',
    ['owner_id', 'quota_period_start_date', 'quota_type'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'territory_key', 'model': 'dim_territory', 'domain': 'sales_crm', 'ids': ['territory_id'], 'history': true, 'key': 'territory_key'},
        {'column': 'owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_code'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.quota_period_start_date',
    date_keys=[('quota_period_start_date_key', 'quota_period_start_date'), ('quota_period_end_date_key', 'quota_period_end_date')],
    time_keys=[]
) }}
