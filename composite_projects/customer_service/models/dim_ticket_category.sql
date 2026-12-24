{{ config(materialized='incremental', unique_key='ticket_category_key', on_schema_change='append_new_columns') }}

{{ type1_dimension(
    feed('customer_service', 'stg_dim_ticket_category'),
    'ticket_category_key',
    ['category_id'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[],
    self_links=[('parent_category_key', ['parent_category_id'])]
) }}
