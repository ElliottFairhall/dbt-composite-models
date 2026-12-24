{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_lease'),
    feed('finance', 'stg_dim_lease'),
    'lease_key',
    ['lease_id'],
    links=[
        {'column': 'vendor_key', 'model': 'dim_vendor', 'domain': 'reference_data', 'ids': ['vendor_id'], 'history': true, 'key': 'vendor_key'},
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
    ]
) }}
