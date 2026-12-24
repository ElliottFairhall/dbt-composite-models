{{ config(materialized='incremental', unique_key='food_safety_check_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'food_service' in var('sectors'))
                   and (var('domains', none) is none or 'orders' in var('domains')))) }}

{{ fact_model(
    feed('orders', 'stg_fact_food_safety_check'),
    'food_safety_check_key',
    ['safety_check_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.checked_at',
    date_keys=[('checked_at_key', 'checked_at')],
    time_keys=[]
) }}
