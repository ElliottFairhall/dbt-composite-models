{{ config(materialized='incremental', unique_key='time_punch_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('workforce', 'stg_fact_time_punch'),
    'time_punch_key',
    ['employee_id', 'clock_in_timestamp'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'shift_key', 'model': 'dim_shift', 'domain': 'workforce', 'ids': ['shift_id'], 'history': true, 'key': 'shift_key'},
    ],
    event_ts='f.clock_in_timestamp',
    date_keys=[('date_key', 'clock_in_timestamp')],
    time_keys=[('time_key', 'clock_in_timestamp')]
) }}
