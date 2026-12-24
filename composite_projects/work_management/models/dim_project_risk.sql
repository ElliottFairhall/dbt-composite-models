{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_project_risk'),
    feed('work_management', 'stg_dim_project_risk'),
    'project_risk_key',
    ['project_risk_id'],
    links=[
        {'column': 'project_key', 'model': 'dim_project', 'domain': 'work_management', 'ids': ['project_id'], 'history': false, 'key': 'project_key'},
        {'column': 'owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_employee_id'], 'history': true, 'key': 'employee_key'},
    ]
) }}
