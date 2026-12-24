{{ config(materialized='incremental', unique_key='tax_transaction_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('finance', 'stg_fact_tax_transaction'),
    'tax_transaction_key',
    ['tax_transaction_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'tax_code_key', 'model': 'dim_tax_code', 'domain': 'finance', 'ids': ['tax_code_id'], 'history': true, 'key': 'tax_code_key'},
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.tax_point_date',
    date_keys=[('tax_point_date_key', 'tax_point_date'), ('filed_date_key', 'filed_date')],
    time_keys=[]
) }}
