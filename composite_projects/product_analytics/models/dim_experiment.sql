{{ config(materialized='incremental', unique_key='experiment_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('product_analytics', 'stg_dim_experiment'),
    'experiment_key',
    ['experiment_id', 'source_system'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[],
    self_links=[]
) }}
