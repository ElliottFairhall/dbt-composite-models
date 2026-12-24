{{ config(materialized='incremental', unique_key='asset_depreciation_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('finance', 'stg_fact_asset_depreciation'),
    'asset_depreciation_key',
    ['asset_id', 'depreciation_book', 'fiscal_year', 'fiscal_period'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'fixed_asset_key', 'model': 'dim_fixed_asset', 'domain': 'finance', 'ids': ['asset_id'], 'history': true, 'key': 'fixed_asset_key'},
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'accounting_period_key', 'model': 'dim_accounting_period', 'domain': 'finance', 'ids': ['legal_entity_id', 'fiscal_year', 'fiscal_period'], 'history': false, 'key': 'accounting_period_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_code'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.period_end_date',
    date_keys=[('period_end_date_key', 'period_end_date')],
    time_keys=[]
) }}
