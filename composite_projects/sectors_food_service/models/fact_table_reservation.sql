{{ config(materialized='incremental', unique_key='table_reservation_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'food_service' in var('sectors'))
                   and (var('domains', none) is none or 'orders' in var('domains')))) }}

{{ fact_model(
    feed('orders', 'stg_fact_table_reservation'),
    'table_reservation_key',
    ['reservation_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
    ],
    event_ts='f.reserved_at',
    date_keys=[('reserved_at_key', 'reserved_at')],
    time_keys=[]
) }}
