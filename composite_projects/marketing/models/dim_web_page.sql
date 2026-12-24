{{ config(materialized='incremental', unique_key='web_page_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('marketing', 'stg_dim_web_page'),
    'web_page_key',
    ['page_path', 'web_property_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[],
    self_links=[('parent_page_key', ['parent_page_id', 'web_property_id'])]
) }}
