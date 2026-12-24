{{ config(materialized='incremental', unique_key='snapshot_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('sales_crm', 'stg_fact_pipeline_snapshot_daily'),
    'snapshot_key',
    ['opportunity_id', 'snapshot_date'],
    'load_timestamp desc',
    links=[
        {'column': 'opportunity_key', 'model': 'dim_opportunity', 'domain': 'sales_crm', 'ids': ['opportunity_id'], 'history': true, 'key': 'opportunity_key'},
        {'column': 'account_key', 'model': 'dim_account', 'domain': 'sales_crm', 'ids': ['account_id'], 'history': true, 'key': 'account_key'},
        {'column': 'stage_key', 'model': 'dim_opportunity_stage', 'domain': 'sales_crm', 'ids': ['stage_id'], 'history': false, 'key': 'opportunity_stage_key'},
        {'column': 'owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'primary_contact_key', 'model': 'dim_contact', 'domain': 'sales_crm', 'ids': ['primary_contact_id'], 'history': true, 'key': 'contact_key'},
        {'column': 'campaign_key', 'model': 'dim_campaign', 'domain': 'reference_data', 'ids': ['campaign_id'], 'history': true, 'key': 'campaign_key'},
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
    ],
    event_ts='f.snapshot_date',
    date_keys=[('snapshot_date_key', 'snapshot_date')],
    time_keys=[]
) }}
