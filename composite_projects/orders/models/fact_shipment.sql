{{ config(materialized='incremental', unique_key='shipment_key', on_schema_change='append_new_columns') }}

{%- set delivered_date %}cast(f.delivered_timestamp as date){% endset %}

{{ fact_model(
    feed('orders', 'stg_fact_shipment'),
    'shipment_key',
    ['shipment_id', 'shipment_line_number'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'order_line_key', 'model': 'fact_order', 'domain': 'orders', 'ids': ['order_id', 'order_line_number'], 'fact': true, 'history': false, 'key': 'order_line_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_code'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.ship_timestamp',
    date_keys=[('ship_date_key', 'ship_timestamp'), ('promised_delivery_date_key', 'promised_delivery_date'), ('delivered_date_key', 'delivered_timestamp')],
    time_keys=[],
    calculated=[
        ('transit_days', dbt.datediff('cast(f.ship_timestamp as date)', delivered_date, 'day')),
        ('days_late', 'case when f.promised_delivery_date is not null and f.delivered_timestamp is not null then '
            ~ dbt.datediff('f.promised_delivery_date', delivered_date, 'day') ~ ' end'),
        ('is_on_time', 'case when f.promised_delivery_date is not null and f.delivered_timestamp is not null then '
            ~ delivered_date ~ ' <= f.promised_delivery_date end'),
        ('is_in_full', 'case when f.delivered_timestamp is not null then coalesce(f.quantity_delivered, 0) >= coalesce(f.quantity_ordered, f.quantity_shipped, 0) end'),
        ('is_otif', 'case when f.promised_delivery_date is not null and f.delivered_timestamp is not null then '
            ~ delivered_date ~ ' <= f.promised_delivery_date and coalesce(f.quantity_delivered, 0) >= coalesce(f.quantity_ordered, f.quantity_shipped, 0) end'),
    ]
) }}
