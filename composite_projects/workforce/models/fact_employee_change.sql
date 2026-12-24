{{ config(materialized='incremental', unique_key='employee_change_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('workforce', 'stg_fact_employee_change'),
    'employee_change_key',
    ['employee_change_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'previous_manager_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['previous_manager_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'new_manager_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['new_manager_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.effective_date',
    date_keys=[('effective_date_key', 'effective_date')],
    time_keys=[]
) }}
