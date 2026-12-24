{{ config(materialized='incremental', unique_key='demand_forecast_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('supply_chain', 'stg_fact_demand_forecast'),
    'demand_forecast_key',
    ['demand_forecast_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
    ],
    event_ts='f.period_start_date',
    date_keys=[('period_start_date_key', 'period_start_date')],
    time_keys=[]
) }}
