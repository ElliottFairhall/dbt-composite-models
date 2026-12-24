{#- tracked_cols matches the attributes the native load procedure versions on. -#}
{{ config(
    database='INTEGRATED_DB',
    schema='SALES_CRM',
    alias='VW_DBT_STG_DIM_ACCOUNT',
    materialized='view',
    meta={
        'key_columns': ['ACCOUNT_ID'],
        'load_ts_column': 'LOAD_TIMESTAMP',
        'tracked_cols': [
        'ACCOUNT_NAME',
        'ACCOUNT_TYPE',
        'ACCOUNT_TIER',
        'ACCOUNT_SEGMENT',
        'ANNUAL_REVENUE',
        'NUMBER_OF_EMPLOYEES',
        'ACCOUNT_OWNER_KEY',
        'ACCOUNT_RATING',
        'IS_ACTIVE',
        'IS_CUSTOMER'
    ],
        'exclude_cols': ['BATCH_ID', 'RECORD_CREATED_TIMESTAMP', 'RECORD_UPDATED_TIMESTAMP'],
        'type1_cols': ['ACCOUNT_EMAIL'],
        'clean_rules': ['strip_invisible', 'trim', 'empty_to_null']
    }
) }}

{% set src = source('integrated_sales_crm', 'STG_DIM_ACCOUNT')
   if var('enterprise_source_layer', 'raw') == 'integrated'
   else source('raw_sales_crm', 'ACCOUNT') %}

{{ scd2_stg(src) }}
