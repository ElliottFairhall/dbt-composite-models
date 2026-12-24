{{ config(materialized='incremental', unique_key='performance_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('supply_chain', 'stg_fact_vendor_performance_monthly'),
    'performance_key',
    ['vendor_id', 'month_start_date'],
    'load_timestamp desc',
    links=[
        {'column': 'vendor_key', 'model': 'dim_vendor', 'domain': 'reference_data', 'ids': ['vendor_id'], 'history': true, 'key': 'vendor_key'},
    ],
    event_ts='f.month_start_date',
    date_keys=[],
    time_keys=[]
) }}
