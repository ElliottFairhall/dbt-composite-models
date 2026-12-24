{{ config(materialized='incremental', unique_key='session_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('product_analytics', 'stg_fact_user_session'),
    'session_key',
    ['session_id', 'source_system'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'user_key', 'model': 'dim_product_user', 'domain': 'product_analytics', 'ids': ['user_id', 'source_system'], 'history': true, 'key': 'user_key'},
    ],
    event_ts='f.record_updated_timestamp',
    date_keys=[],
    time_keys=[]
) }}
