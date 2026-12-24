{{ config(materialized='incremental', unique_key='project_key', on_schema_change='append_new_columns',
          enabled=(var('domains', none) is none or 'work_management' in var('domains'))) }}

{#- Project, engagement, matter or board: one row per project, latest values. cost_center_id is a plain column; join it to dim_cost_center when the finance domain is on. -#}
{{ type1_dimension(
    feed('work_management', 'stg_dim_project'),
    'project_key',
    ['project_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
        {'column': 'project_manager_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['project_manager_id'], 'history': true, 'key': 'employee_key'},
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
    ],
    calculated=[
        ('budget_margin_amount', '(c.budget_amount - c.budget_cost)'),
    ],
    codes=[('status', 'project_status'), ('billing_type', 'project_billing_type')]
) }}
