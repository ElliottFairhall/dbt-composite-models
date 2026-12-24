{{ config(materialized='incremental', unique_key='quote_line_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('sales_crm', 'stg_fact_quote'),
    'quote_line_key',
    ['quote_id', 'line_number'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'account_key', 'model': 'dim_account', 'domain': 'sales_crm', 'ids': ['account_id'], 'history': true, 'key': 'account_key'},
        {'column': 'contact_key', 'model': 'dim_contact', 'domain': 'sales_crm', 'ids': ['contact_id'], 'history': true, 'key': 'contact_key'},
        {'column': 'opportunity_key', 'model': 'dim_opportunity', 'domain': 'sales_crm', 'ids': ['opportunity_id'], 'history': true, 'key': 'opportunity_key'},
        {'column': 'product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['product_id'], 'history': true, 'key': 'product_key'},
        {'column': 'owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.quote_date',
    date_keys=[('quote_date_key', 'quote_date'), ('expiry_date_key', 'expiry_date'), ('accepted_date_key', 'accepted_date')],
    time_keys=[]
) }}
