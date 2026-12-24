{{ config(materialized='incremental', unique_key='ap_payment_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('finance', 'stg_fact_ap_payment'),
    'ap_payment_key',
    ['payment_id', 'application_line_number'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'vendor_key', 'model': 'dim_vendor', 'domain': 'reference_data', 'ids': ['vendor_id'], 'history': true, 'key': 'vendor_key'},
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'bank_gl_account_key', 'model': 'dim_gl_account', 'domain': 'finance', 'ids': ['bank_gl_account_id'], 'history': true, 'key': 'gl_account_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_code'], 'history': true, 'key': 'currency_key'},
        {'column': 'approved_by_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['approved_by_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'created_by_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['created_by_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.payment_date',
    date_keys=[('payment_date_key', 'payment_date'), ('bill_date_key', 'bill_date'), ('bill_due_date_key', 'bill_due_date')],
    time_keys=[]
) }}
