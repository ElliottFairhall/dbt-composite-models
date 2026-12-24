{{ config(materialized='incremental', unique_key='event_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('product_analytics', 'stg_fact_user_event'),
    'event_key',
    ['event_id', 'source_system'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'user_key', 'model': 'dim_product_user', 'domain': 'product_analytics', 'ids': ['user_id', 'source_system'], 'history': true, 'key': 'user_key'},
        {'fact': true, 'column': 'session_key', 'model': 'fact_user_session', 'domain': 'product_analytics', 'ids': ['session_id', 'source_system'], 'history': false, 'key': 'session_key'},
        {'match': [('event_name', 'event_type'), ('source_system', 'source_system')], 'column': 'feature_key', 'model': 'dim_feature', 'domain': 'product_analytics', 'ids': ['event_type', 'source_system'], 'history': false, 'key': 'feature_key'},
    ],
    event_ts='f.event_timestamp',
    date_keys=[('date_key', 'event_timestamp')],
    time_keys=[]
) }}
