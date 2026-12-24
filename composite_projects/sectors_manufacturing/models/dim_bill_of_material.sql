{{ config(materialized='incremental', unique_key='bom_line_key', on_schema_change='append_new_columns',
          enabled=((var('sectors', none) is none or 'manufacturing' in var('sectors'))
                   and (var('domains', none) is none or 'products' in var('domains')))) }}

{#- Bill of materials line. Read the parent and component products through their durable keys; to explode a multi-level bill, join component_product_key back to parent_product_key. -#}
{{ type1_dimension(
    feed('products', 'stg_dim_bill_of_material'),
    'bom_line_key',
    ['bom_id', 'line_number'],
    'load_timestamp desc, record_updated_timestamp desc',
    links=[
        {'column': 'parent_product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['parent_product_id'], 'history': true, 'key': 'product_key'},
        {'column': 'component_product_key', 'model': 'dim_product', 'domain': 'products', 'ids': ['component_product_id'], 'history': true, 'key': 'product_key'},
    ],
    calculated=[
        ('quantity_with_scrap', '(c.quantity_per * (1 + coalesce(c.scrap_pct, 0) / 100.0))'),
    ],
    codes=[]
) }}
