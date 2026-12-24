{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_agent'),
    feed('customer_service', 'stg_dim_agent'),
    'agent_key',
    ['agent_id'],
    links=[
        {'column': 'employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['employee_id'], 'history': true, 'key': 'employee_key'},
    ]
) }}
