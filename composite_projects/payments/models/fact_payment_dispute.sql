{{ config(materialized='incremental', unique_key='dispute_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('payments', 'stg_fact_payment_dispute'),
    'dispute_key',
    ['dispute_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'fact': true, 'column': 'payment_transaction_key', 'model': 'fact_payment_transaction', 'domain': 'payments', 'ids': ['payment_transaction_id', 'payment_gateway'], 'history': false, 'key': 'payment_transaction_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.evidence_submitted_date',
    date_keys=[],
    time_keys=[]
) }}
