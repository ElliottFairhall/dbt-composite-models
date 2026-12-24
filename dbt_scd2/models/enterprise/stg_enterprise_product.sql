{#- tracked_cols matches the attributes the native load procedure versions on. -#}
{{ config(
    database='INTEGRATED_DB',
    schema='PRODUCTS',
    alias='VW_DBT_STG_DIM_PRODUCT',
    materialized='view',
    meta={
        'key_columns': ['PRODUCT_ID'],
        'load_ts_column': 'LOAD_TIMESTAMP',
        'tracked_cols': [
        'PRODUCT_NAME',
        'BASE_PRICE',
        'COST_OF_GOODS',
        'IS_ACTIVE',
        'PRODUCT_TYPE',
        'MENU_CATEGORY',
        'ONLINE_PRICE',
        'IS_AVAILABLE_ONLINE',
        'IS_AVAILABLE_IN_STORE'
    ],
        'exclude_cols': ['BATCH_ID', 'RECORD_CREATED_TIMESTAMP', 'RECORD_UPDATED_TIMESTAMP'],
        'clean_rules': ['strip_invisible', 'trim', 'collapse_ws', 'empty_to_null']
    }
) }}

{% set src = source('integrated_products', 'STG_DIM_PRODUCT')
   if var('enterprise_source_layer', 'raw') == 'integrated'
   else source('raw_products', 'PRODUCT') %}

{{ scd2_stg(src) }}
