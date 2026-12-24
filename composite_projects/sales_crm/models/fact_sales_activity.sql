{{ config(materialized='incremental', unique_key='sales_activity_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('sales_crm', 'stg_fact_sales_activity'),
    'sales_activity_key',
    ['activity_id', 'source_system'],
    'load_timestamp desc',
    links=[
        {'column': 'opportunity_key', 'model': 'dim_opportunity', 'domain': 'sales_crm', 'ids': ['opportunity_id'], 'history': true, 'key': 'opportunity_key'},
        {'column': 'account_key', 'model': 'dim_account', 'domain': 'sales_crm', 'ids': ['account_id'], 'history': true, 'key': 'account_key'},
        {'column': 'contact_key', 'model': 'dim_contact', 'domain': 'sales_crm', 'ids': ['contact_id'], 'history': true, 'key': 'contact_key'},
        {'column': 'owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'created_by_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['created_by_id'], 'history': true, 'key': 'employee_key'},
    ],
    event_ts='f.activity_timestamp',
    date_keys=[('activity_date_key', 'activity_timestamp')],
    time_keys=[('activity_time_key', 'activity_timestamp')],
    codes=[('activity_type', 'sales_activity_type'), ('call_result', 'call_result')]
) }}
