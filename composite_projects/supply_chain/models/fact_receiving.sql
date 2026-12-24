{{ config(materialized='incremental', unique_key='receiving_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('supply_chain', 'stg_fact_receiving'),
    'receiving_key',
    ['purchase_order_id', 'receipt_number', 'purchase_order_line_number'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
        {'column': 'inspected_by_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['inspected_by_employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts=date_from_key('f.receiving_date_key'),
    date_keys=[],
    time_keys=[]
) }}
