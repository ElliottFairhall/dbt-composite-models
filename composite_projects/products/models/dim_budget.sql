{{ config(materialized='incremental', unique_key='budget_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('products', 'stg_dim_budget'),
    'budget_key',
    ['budget_name', 'start_date'],
    'load_timestamp desc',
    links=[],
    self_links=[]
) }}
