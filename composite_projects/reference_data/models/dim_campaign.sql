{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_campaign'),
    feed('reference_data', 'stg_dim_campaign'),
    'campaign_key',
    ['campaign_id'],
    links=[
        {'column': 'owner_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_employee_id'], 'history': true, 'key': 'employee_key'},
    ]
) }}
