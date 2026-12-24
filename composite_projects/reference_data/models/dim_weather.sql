{{ config(materialized='incremental', unique_key='weather_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('reference_data', 'stg_dim_weather'),
    'weather_key',
    ['weather_date', 'location_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
    ],
    self_links=[]
) }}
