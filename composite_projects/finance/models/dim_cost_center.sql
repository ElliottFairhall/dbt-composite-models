{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_cost_center'),
    feed('finance', 'stg_dim_cost_center'),
    'cost_center_key',
    ['cost_center_id'],
    links=[
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'business_unit_key', 'model': 'dim_business_unit', 'domain': 'reference_data', 'ids': ['business_unit_id'], 'history': false, 'key': 'business_unit_key'},
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
        {'column': 'manager_employee_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['manager_employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    self_links=[('parent_cost_center_key', ['parent_cost_center_id'])]
) }}
