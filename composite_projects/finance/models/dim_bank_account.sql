{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_bank_account'),
    feed('finance', 'stg_dim_bank_account'),
    'bank_account_key',
    ['bank_account_id'],
    links=[
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'gl_account_key', 'model': 'dim_gl_account', 'domain': 'finance', 'ids': ['gl_account_id'], 'history': true, 'key': 'gl_account_key'},
    ]
) }}
