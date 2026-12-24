{{ config(materialized='incremental', unique_key='accounting_period_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('finance', 'stg_dim_accounting_period'),
    'accounting_period_key',
    ['legal_entity_id', 'fiscal_year', 'fiscal_period'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'closed_by_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['closed_by_id'], 'history': true, 'key': 'employee_key'},
    ],
    self_links=[]
) }}
