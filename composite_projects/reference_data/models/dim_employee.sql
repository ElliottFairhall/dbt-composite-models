{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_employee'),
    feed('reference_data', 'stg_dim_employee'),
    'employee_key',
    ['employee_id'],
    links=[
        {'column': 'org_unit_key', 'model': 'dim_org_unit', 'domain': 'reference_data', 'ids': ['org_unit_id'], 'history': true, 'key': 'org_unit_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
    ],
    self_links=[('manager_employee_key', ['manager_employee_id'])],
    codes=[('employment_status', 'employment_status')]
) }}
