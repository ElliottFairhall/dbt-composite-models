{{ config(materialized='incremental', unique_key='order_promotion_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('orders', 'stg_bridge_order_promotion'),
    'order_promotion_key',
    ['order_id', 'order_line_number', 'promotion_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'fact': true, 'column': 'order_line_key', 'model': 'fact_order', 'domain': 'orders', 'ids': ['order_id', 'order_line_number'], 'history': false, 'key': 'order_line_key'},
        {'column': 'promotion_key', 'model': 'dim_promotion', 'domain': 'reference_data', 'ids': ['promotion_id'], 'history': true, 'key': 'promotion_key'},
    ],
    event_ts='f.applied_timestamp'
) }}
