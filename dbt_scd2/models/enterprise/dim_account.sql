{#- allow_type_drift: the dimension DDL, not dbt, owns the column types. -#}
{{ config(
    database='MODELS_DB',
    schema='SALES_CRM',
    alias='DIM_ACCOUNT',
    materialized='scd2',
    meta={'allow_type_drift': true, 'type1_change_log': true},
    post_hook='{{ scd2_sync_enterprise_cols() }}'
) }}

select * from {{ ref('stg_enterprise_account') }}
