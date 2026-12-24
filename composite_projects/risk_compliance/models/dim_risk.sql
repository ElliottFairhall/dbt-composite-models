{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_risk'),
    feed('risk_compliance', 'stg_dim_risk'),
    'risk_key',
    ['risk_id'],
    links=[
        {'column': 'owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_employee_id'], 'history': true, 'key': 'employee_key'},
    ]
) }}
