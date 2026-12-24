{{ config(materialized='incremental', unique_key='bank_transaction_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('finance', 'stg_fact_bank_transaction'),
    'bank_transaction_key',
    ['bank_transaction_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'bank_account_key', 'model': 'dim_bank_account', 'domain': 'finance', 'ids': ['bank_account_id'], 'history': true, 'key': 'bank_account_key'},
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.transaction_date',
    date_keys=[('transaction_date_key', 'transaction_date'), ('value_date_key', 'value_date'), ('reconciled_date_key', 'reconciled_date')],
    time_keys=[],
    calculated=[('is_reconciled', "coalesce(lower(f.reconciliation_status) = 'matched', false)")]
) }}
