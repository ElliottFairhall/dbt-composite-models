{{ config(materialized='incremental', unique_key='payment_transaction_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('payments', 'stg_fact_payment_transaction'),
    'payment_transaction_key',
    ['transaction_id', 'payment_gateway'],
    'load_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
        {'column': 'payment_method_key', 'model': 'dim_payment_method', 'domain': 'reference_data', 'ids': ['payment_method_id'], 'history': false, 'key': 'payment_method_key'},
    ],
    event_ts='f.transaction_timestamp',
    date_keys=[('transaction_date_key', 'transaction_timestamp')],
    time_keys=[('transaction_time_key', 'transaction_timestamp')]
) }}
