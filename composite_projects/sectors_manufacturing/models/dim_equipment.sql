{{ config(materialized='table',
          enabled=((var('sectors', none) is none or 'manufacturing' in var('sectors'))
                   and (var('domains', none) is none or 'supply_chain' in var('domains')))) }}

{{ history_dimension(
    ref('ods_equipment'),
    feed('supply_chain', 'stg_dim_equipment'),
    'equipment_key',
    ['equipment_id'],
    links=[
        {'column': 'location_key', 'model': 'dim_location', 'domain': 'reference_data', 'ids': ['location_id'], 'history': true, 'key': 'location_key'},
    ]
) }}
