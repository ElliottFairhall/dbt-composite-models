{{ config(materialized='incremental', unique_key='resource_booking_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('work_management', 'stg_fact_resource_booking'),
    'resource_booking_key',
    ['booking_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'project_key', 'model': 'dim_project', 'domain': 'work_management', 'ids': ['project_id'], 'history': false, 'key': 'project_key'},
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.period_start_date',
    date_keys=[('period_start_date_key', 'period_start_date')],
    time_keys=[]
) }}
