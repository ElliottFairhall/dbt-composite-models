{{ config(materialized='incremental', unique_key='budget_daily_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('products', 'stg_fact_budget_daily'),
    'budget_daily_key',
    ['budget_name', 'budget_start_date', 'location_id', 'date_key', 'category'],
    'load_timestamp desc',
    links=[
        {'column': 'budget_key', 'model': 'dim_budget', 'domain': 'products', 'ids': ['budget_name', 'budget_start_date'], 'history': false, 'key': 'budget_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
    ],
    event_ts=date_from_key('f.date_key'),
    date_keys=[],
    time_keys=[]
) }}
