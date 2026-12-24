{{ config(materialized='incremental', unique_key='opportunity_stage_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('sales_crm', 'stg_dim_opportunity_stage'),
    'opportunity_stage_key',
    ['stage_id'],
    'load_timestamp desc',
    links=[],
    self_links=[]
) }}
