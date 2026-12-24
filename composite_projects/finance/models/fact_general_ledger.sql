{{ config(materialized='incremental', unique_key='gl_transaction_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('finance', 'stg_fact_general_ledger'),
    'gl_transaction_key',
    ['journal_entry_id', 'line_number'],
    'load_timestamp desc',
    links=[
        {'column': 'gl_account_key', 'model': 'dim_gl_account', 'domain': 'finance', 'ids': ['gl_account_id'], 'history': true, 'key': 'gl_account_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'vendor_key', 'model': 'dim_vendor', 'domain': 'reference_data', 'ids': ['vendor_id'], 'history': true, 'key': 'vendor_key'},
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
        {'column': 'approved_by_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['approved_by_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'created_by_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['created_by_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'cost_center_key', 'model': 'dim_cost_center', 'domain': 'finance', 'ids': ['cost_center_id'], 'history': true, 'key': 'cost_center_key'},
        {'column': 'intercompany_legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['intercompany_legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
    ],
    event_ts='f.transaction_timestamp',
    date_keys=[('transaction_date_key', 'transaction_timestamp')],
    time_keys=[]
) }}
