{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_org_unit'),
    feed('reference_data', 'stg_dim_org_unit'),
    'org_unit_key',
    ['org_unit_id'],
    links=[
        {'column': 'business_unit_key', 'model': 'dim_business_unit', 'domain': 'reference_data', 'ids': ['business_unit_id'], 'history': false, 'key': 'business_unit_key'},
    ],
    self_links=[('parent_org_unit_key', ['parent_org_unit_id'])]
) }}
