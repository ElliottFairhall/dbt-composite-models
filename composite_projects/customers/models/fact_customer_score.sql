{{ config(materialized='incremental', unique_key='customer_score_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('customers', 'stg_fact_customer_score'),
    'customer_score_key',
    ['customer_id', 'score_type', 'score_date', 'model_run_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'customer_key', 'model': 'dim_customer', 'domain': 'customer', 'ids': ['customer_id'], 'history': true, 'key': 'customer_key'},
    ],
    event_ts='f.score_date',
    date_keys=[],
    time_keys=[],
    codes=[('score_type', 'customer_score_type')]
) }}
