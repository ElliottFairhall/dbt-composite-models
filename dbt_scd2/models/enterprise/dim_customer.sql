{#- allow_type_drift: the dimension DDL, not dbt, owns the column types. -#}
{{ config(
    database='MODELS_DB',
    schema='REFERENCE_DATA',
    alias='DIM_CUSTOMER',
    materialized='scd2',
    meta={'allow_type_drift': true, 'delete_handling': 'ignore'},
    post_hook='{{ scd2_sync_enterprise_cols() }}'
) }}

select * from {{ ref('stg_enterprise_customer') }}
