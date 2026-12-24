{{ config(materialized='incremental', unique_key='target_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('reference_data', 'stg_fact_target'),
    'target_key',
    ['target_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'org_unit_key', 'model': 'dim_org_unit', 'domain': 'reference_data', 'ids': ['org_unit_id'], 'history': true, 'key': 'org_unit_key'},
        {'column': 'currency_key', 'model': 'dim_currency', 'domain': 'reference_data', 'ids': ['currency_id'], 'history': true, 'key': 'currency_key'},
    ],
    event_ts='f.period_start_date',
    date_keys=[('period_start_date_key', 'period_start_date'), ('period_end_date_key', 'period_end_date')],
    time_keys=[]
) }}
