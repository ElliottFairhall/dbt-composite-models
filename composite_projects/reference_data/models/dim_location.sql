{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_location'),
    feed('reference_data', 'stg_dim_location'),
    'location_key',
    ['location_id'],
    links=[
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
    ]
) }}
