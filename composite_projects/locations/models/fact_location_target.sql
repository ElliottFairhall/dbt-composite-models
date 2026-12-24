{{ config(materialized='incremental', unique_key='location_target_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('locations', 'stg_fact_location_target'),
    'location_target_key',
    ['location_id', 'date_key', 'target_type', 'effective_start_date'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
    ],
    event_ts='f.effective_start_date',
    date_keys=[],
    time_keys=[],
    codes=[('target_subtype', 'target_subtype')]
) }}
