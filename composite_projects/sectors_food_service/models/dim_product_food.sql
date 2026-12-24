{{ config(materialized='incremental', unique_key='product_food_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'food_service' in var('sectors'))
                   and (var('domains', none) is none or 'products' in var('domains')))) }}

{#- Food service detail of a product. Its key equals dim_product.product_durable_key, so it joins to every version. -#}
{{ type1_dimension(
    feed('products', 'stg_dim_product_food'),
    'product_food_key',
    ['product_id'],
    'load_timestamp desc, record_updated_timestamp desc'
) }}
