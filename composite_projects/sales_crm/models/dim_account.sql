{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_account'),
    feed('sales_crm', 'stg_dim_account'),
    'account_key',
    ['account_id'],
    links=[
        {'column': 'territory_key', 'model': 'dim_territory', 'domain': 'sales_crm', 'ids': ['territory_id'], 'history': true, 'key': 'territory_key'},
        {'column': 'account_owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['account_owner_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
    ],
    self_links=[('parent_account_key', ['parent_account_id'])]
) }}
