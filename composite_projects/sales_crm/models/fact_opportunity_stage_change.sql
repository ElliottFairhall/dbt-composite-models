{{ config(materialized='incremental', unique_key='stage_change_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('sales_crm', 'stg_fact_opportunity_stage_change'),
    'stage_change_key',
    ['opportunity_id', 'change_timestamp'],
    'load_timestamp desc',
    links=[
        {'column': 'opportunity_key', 'model': 'dim_opportunity', 'domain': 'sales_crm', 'ids': ['opportunity_id'], 'history': true, 'key': 'opportunity_key'},
        {'column': 'account_key', 'model': 'dim_account', 'domain': 'sales_crm', 'ids': ['account_id'], 'history': true, 'key': 'account_key'},
        {'column': 'from_stage_key', 'model': 'dim_opportunity_stage', 'domain': 'sales_crm', 'ids': ['from_stage_id'], 'history': false, 'key': 'opportunity_stage_key'},
        {'column': 'to_stage_key', 'model': 'dim_opportunity_stage', 'domain': 'sales_crm', 'ids': ['to_stage_id'], 'history': false, 'key': 'opportunity_stage_key'},
        {'column': 'owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'changed_by_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['changed_by_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.change_timestamp',
    date_keys=[('change_date_key', 'change_timestamp')],
    time_keys=[('change_time_key', 'change_timestamp')]
) }}
