{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_lead'),
    feed('sales_crm', 'stg_dim_lead'),
    'lead_key',
    ['lead_id'],
    links=[
        {'column': 'owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'converted_account_key', 'model': 'dim_account', 'domain': 'sales_crm', 'ids': ['converted_account_id'], 'history': true, 'key': 'account_key'},
        {'column': 'converted_contact_key', 'model': 'dim_contact', 'domain': 'sales_crm', 'ids': ['converted_contact_id'], 'history': true, 'key': 'contact_key'},
        {'column': 'converted_opportunity_key', 'model': 'dim_opportunity', 'domain': 'sales_crm', 'ids': ['converted_opportunity_id'], 'history': true, 'key': 'opportunity_key'},
    ]
) }}
