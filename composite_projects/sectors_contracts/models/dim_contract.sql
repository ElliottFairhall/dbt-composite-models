{{ config(materialized='incremental', unique_key='contract_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'contracts' in var('sectors'))
                   and (var('domains', none) is none or 'finance' in var('domains')))) }}

{#- Contract: one row per contract, latest values. Amendments and renewals belong in fact_contract_event. Values that depend on today's date (days to expiry) are left to reports, so they never go stale. -#}
{{ type1_dimension(
    feed('finance', 'stg_dim_contract'),
    'contract_key',
    ['contract_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'vendor_key', 'model': 'dim_vendor', 'domain': 'reference_data', 'ids': ['vendor_id'], 'history': true, 'key': 'vendor_key'},
        {'column': 'owner_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_employee_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
    ],
    calculated=[
        ('is_open_ended', '(c.end_date is null)'),
        ('term_months', dbt.datediff("c.start_date", "c.end_date", "month")),
        ('is_auto_renew', "(c.renewal_type = 'Auto Renew')"),
    ],
    codes=[('status', 'contract_status')]
) }}
