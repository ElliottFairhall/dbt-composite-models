{{ config(materialized='incremental', unique_key='survey_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('workforce', 'stg_dim_survey'),
    'survey_key',
    ['survey_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[],
    self_links=[]
) }}
