{#- tracked_cols matches the attributes the native load procedure versions on. -#}
{{ config(
    database='INTEGRATED_DB',
    schema='REFERENCE_DATA',
    alias='VW_DBT_STG_DIM_CUSTOMER',
    materialized='view',
    meta={
        'key_columns': ['CUSTOMER_ID'],
        'load_ts_column': 'LOAD_TIMESTAMP',
        'tracked_cols': [
        'FIRST_NAME',
        'LAST_NAME',
        'PRIMARY_EMAIL',
        'PRIMARY_PHONE',
        'ADDRESS_LINE_1',
        'CITY',
        'POSTAL_CODE',
        'COUNTRY_CODE',
        'CUSTOMER_STATUS',
        'CUSTOMER_TIER',
        'CUSTOMER_SEGMENT'
    ],
        'exclude_cols': ['BATCH_ID', 'RECORD_CREATED_TIMESTAMP', 'RECORD_UPDATED_TIMESTAMP'],
        'clean_rules': ['strip_invisible', 'trim', 'empty_to_null']
    }
) }}

{{ scd2_stg(ref('int_enterprise_customer')) }}
