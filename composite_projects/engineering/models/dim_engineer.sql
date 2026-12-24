{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_engineer'),
    feed('engineering', 'stg_dim_engineer'),
    'engineer_key',
    ['engineer_id', 'source_system'],
    links=[
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
    ]
) }}
