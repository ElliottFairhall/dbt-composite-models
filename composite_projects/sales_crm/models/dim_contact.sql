{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_contact'),
    feed('sales_crm', 'stg_dim_contact'),
    'contact_key',
    ['contact_id'],
    links=[
        {'column': 'account_key', 'model': 'dim_account', 'domain': 'sales_crm', 'ids': ['account_id'], 'history': true, 'key': 'account_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'contact_owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['contact_owner_id'], 'history': true, 'key': 'employee_key'},
    ],
    self_links=[('reports_to_contact_key', ['reports_to_contact_id'])]
) }}
