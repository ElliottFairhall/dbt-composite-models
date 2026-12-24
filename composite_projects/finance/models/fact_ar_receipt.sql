{{ config(materialized='incremental', unique_key='ar_receipt_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('finance', 'stg_fact_ar_receipt'),
    'ar_receipt_key',
    ['receipt_id', 'application_line_number'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'bank_gl_account_key', 'model': 'dim_gl_account', 'domain': 'finance', 'ids': ['bank_gl_account_id'], 'history': true, 'key': 'gl_account_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_code'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.receipt_date',
    date_keys=[('receipt_date_key', 'receipt_date'), ('invoice_date_key', 'invoice_date'), ('invoice_due_date_key', 'invoice_due_date')],
    time_keys=[]
) }}
