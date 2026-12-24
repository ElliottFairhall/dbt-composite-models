{{ config(materialized='incremental', unique_key='weather_fact_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('locations', 'stg_fact_weather'),
    'weather_fact_key',
    ['weather_date', 'location_id', 'date_key', 'time_key'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'weather_key', 'model': 'dim_weather', 'domain': 'reference_data', 'ids': ['weather_date', 'location_id'], 'history': false, 'key': 'weather_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
    ],
    event_ts=date_from_key('f.date_key'),
    date_keys=[('date_key', 'weather_date')],
    time_keys=[]
) }}
