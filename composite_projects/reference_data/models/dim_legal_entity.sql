{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_legal_entity'),
    feed('finance', 'stg_dim_legal_entity'),
    'legal_entity_key',
    ['legal_entity_id'],
    links=[
        {'column': 'functional_currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['functional_currency_code'], 'history': true, 'key': 'currency_key'},
    ],
    self_links=[('parent_legal_entity_key', ['parent_legal_entity_id'])]
) }}
