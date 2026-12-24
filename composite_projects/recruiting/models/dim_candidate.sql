{{ config(materialized='incremental', unique_key='candidate_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('recruiting', 'stg_dim_candidate'),
    'candidate_key',
    ['candidate_id', 'source_system'],
    'stg_loaded_at desc',
    links=[],
    self_links=[]
) }}
