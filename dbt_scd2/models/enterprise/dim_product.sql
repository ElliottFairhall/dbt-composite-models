{#- allow_type_drift: the dimension DDL, not dbt, owns the column types. -#}
{{ config(
    database='MODELS_DB',
    schema='PRODUCTS',
    alias='DIM_PRODUCT',
    materialized='scd2',
    meta={
        'allow_type_drift': true,
        'delete_handling': 'close',
        'max_delete_pct': var('max_delete_pct', 50)
    },
    post_hook='{{ scd2_sync_enterprise_cols() }}'
) }}

select * from {{ ref('stg_enterprise_product') }}
