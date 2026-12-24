{{ config(materialized='incremental', unique_key='intercompany_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('finance', 'stg_fact_intercompany'),
    'intercompany_key',
    ['intercompany_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'from_legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['from_legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'to_legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['to_legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.transaction_date',
    date_keys=[('transaction_date_key', 'transaction_date')],
    time_keys=[]
) }}
