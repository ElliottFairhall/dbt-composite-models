{{ config(materialized='incremental', unique_key='table_service_order_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'food_service' in var('sectors'))
                   and (var('domains', none) is none or 'orders' in var('domains')))) }}

{#- Table service detail of an order: server, table, covers and kitchen times. One row per order;
    join order_id to the order lines. -#}
{{ fact_model(
    feed('orders', 'stg_fact_order_table_service'),
    'table_service_order_key',
    ['order_id'],
    'load_timestamp desc',
    links=[
        {'column': 'server_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['server_id'], 'history': true, 'key': 'employee_key'},
    ]
) }}
