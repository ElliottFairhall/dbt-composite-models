{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_territory'),
    feed('sales_crm', 'stg_dim_territory'),
    'territory_key',
    ['territory_id'],
    links=[
        {'column': 'owner_key', 'model': 'dim_employee', 'domain': 'reference_data', 'ids': ['owner_employee_id'], 'history': true, 'key': 'employee_key'},
    ],
    self_links=[('parent_territory_key', ['parent_territory_id'])]
) }}
