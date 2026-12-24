{{ config(materialized='incremental', unique_key='leave_request_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('workforce', 'stg_fact_leave_request'),
    'leave_request_key',
    ['leave_request_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'approved_by_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['approved_by_employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.start_date',
    date_keys=[('start_date_key', 'start_date'), ('end_date_key', 'end_date'), ('requested_date_key', 'requested_date')],
    time_keys=[]
) }}
