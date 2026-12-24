{{ config(materialized='incremental', unique_key='safety_incident_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('workforce', 'stg_fact_safety_incident'),
    'safety_incident_key',
    ['safety_incident_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.incident_date',
    date_keys=[('incident_date_key', 'incident_date')],
    time_keys=[]
) }}
