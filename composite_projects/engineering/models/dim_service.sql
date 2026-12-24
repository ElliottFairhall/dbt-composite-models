{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_service'),
    feed('engineering', 'stg_dim_service'),
    'service_key',
    ['service_id'],
    links=[
        {'column': 'repo_key', 'model': 'dim_repository', 'domain': 'engineering', 'ids': ['repo_id', 'source_system'], 'history': false, 'key': 'repo_key'},
        {'column': 'owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_employee_id'], 'history': true, 'key': 'employee_key'},
    ]
) }}
