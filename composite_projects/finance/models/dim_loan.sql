{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_loan'),
    feed('finance', 'stg_dim_loan'),
    'loan_key',
    ['loan_id'],
    links=[
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
    ]
) }}
