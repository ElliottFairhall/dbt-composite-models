{{ config(materialized='incremental', unique_key='experiment_assignment_key', on_schema_change='append_new_columns') }}

{{ fact_model(
    feed('product_analytics', 'stg_fact_experiment_assignment'),
    'experiment_assignment_key',
    ['experiment_id', 'user_id', 'source_system'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'experiment_key', 'model': 'dim_experiment', 'domain': 'product_analytics', 'ids': ['experiment_id', 'source_system'], 'history': false, 'key': 'experiment_key'},
        {'column': 'user_key', 'model': 'dim_product_user', 'domain': 'product_analytics', 'ids': ['user_id', 'source_system'], 'history': true, 'key': 'user_key'},
    ],
    event_ts='f.assigned_timestamp',
    date_keys=[('assigned_date_key', 'assigned_timestamp')],
    time_keys=[]
) }}
