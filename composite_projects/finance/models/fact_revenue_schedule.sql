{{ config(materialized='incremental', unique_key='revenue_schedule_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('finance', 'stg_fact_revenue_schedule'),
    'revenue_schedule_key',
    ['revenue_schedule_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
        {'column': 'gl_account_key', 'model': 'dim_gl_account', 'domain': 'finance', 'ids': ['gl_account_id'], 'history': true, 'key': 'gl_account_key'},
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.recognition_date',
    date_keys=[('recognition_date_key', 'recognition_date'), ('service_start_date_key', 'service_start_date'), ('service_end_date_key', 'service_end_date'), ('recognised_date_key', 'recognised_date')],
    time_keys=[],
    calculated=[('is_recognised', "coalesce(lower(f.recognition_status) = 'recognised', false)")]
) }}
