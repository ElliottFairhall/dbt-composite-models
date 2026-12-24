{{ config(materialized='incremental', unique_key='performance_review_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('workforce', 'stg_fact_performance_review'),
    'performance_review_key',
    ['employee_id', 'reviewer_employee_id', 'review_date_key', 'review_type'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'reviewer_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['reviewer_employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts=date_from_key('f.review_date_key'),
    date_keys=[],
    time_keys=[]
) }}
