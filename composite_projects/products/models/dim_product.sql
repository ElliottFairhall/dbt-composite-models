{{ config(materialized='table') }}

{{ history_dimension(
    ref('ods_product'),
    feed('products', 'stg_dim_product'),
    'product_key',
    ['product_id'],
    links=[],
    self_links=[('parent_product_key', ['parent_product_id'])],
    codes=[('item_type', 'item_type')]
) }}
