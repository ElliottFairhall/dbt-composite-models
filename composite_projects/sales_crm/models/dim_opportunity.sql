{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_opportunity'),
    feed('sales_crm', 'stg_dim_opportunity'),
    'opportunity_key',
    ['opportunity_id'],
    links=[
        {'column': 'account_key', 'model': 'dim_account', 'domain': 'sales_crm', 'ids': ['account_id'], 'history': true, 'key': 'account_key'},
        {'column': 'primary_contact_key', 'model': 'dim_contact', 'domain': 'sales_crm', 'ids': ['primary_contact_id'], 'history': true, 'key': 'contact_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'opportunity_stage_key', 'model': 'dim_opportunity_stage', 'domain': 'sales_crm', 'ids': ['opportunity_stage_id'], 'history': false, 'key': 'opportunity_stage_key'},
        {'column': 'owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
        {'column': 'primary_product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['primary_product_id'], 'history': true, 'key': 'product_key'},
    ]
) }}
