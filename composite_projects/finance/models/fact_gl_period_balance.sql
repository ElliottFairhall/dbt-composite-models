{{ config(materialized='incremental', unique_key='gl_period_balance_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('finance', 'stg_fact_gl_period_balance'),
    'gl_period_balance_key',
    ['legal_entity_id', 'gl_account_id', 'cost_center_id', 'fiscal_year', 'fiscal_period', 'scenario', 'scenario_version', 'intercompany_legal_entity_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'gl_account_key', 'model': 'dim_gl_account', 'domain': 'finance', 'ids': ['gl_account_id'], 'history': true, 'key': 'gl_account_key'},
        {'column': 'cost_center_key', 'model': 'dim_cost_center', 'domain': 'finance', 'ids': ['cost_center_id'], 'history': true, 'key': 'cost_center_key'},
        {'column': 'accounting_period_key', 'model': 'dim_accounting_period', 'domain': 'finance', 'ids': ['legal_entity_id', 'fiscal_year', 'fiscal_period'], 'history': false, 'key': 'accounting_period_key'},
        {'column': 'intercompany_legal_entity_key', 'model': 'dim_legal_entity', 'domain': 'reference_data', 'ids': ['intercompany_legal_entity_id'], 'history': true, 'key': 'legal_entity_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['functional_currency_code'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.period_end_date',
    date_keys=[('period_end_date_key', 'period_end_date')],
    time_keys=[],
    codes=[('scenario', 'scenario')]
) }}
