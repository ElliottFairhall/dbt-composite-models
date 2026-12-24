{{ config(materialized='incremental', unique_key='training_progress_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('workforce', 'stg_fact_training_progress'),
    'training_progress_key',
    ['employee_id', 'course_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'course_key', 'model': 'dim_course', 'domain': 'workforce', 'ids': ['course_id'], 'history': true, 'key': 'course_key'},
    ],
    event_ts='f.expires_date',
    date_keys=[],
    time_keys=[],
    codes=[('status', 'training_status')]
) }}
