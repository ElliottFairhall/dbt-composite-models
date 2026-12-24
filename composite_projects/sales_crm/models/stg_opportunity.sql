{{ config(
    materialized='view',
    meta={
        'key_columns': ['OPPORTUNITY_ID'],
        'load_ts_column': 'RECORD_UPDATED_TIMESTAMP',
        'exclude_cols': ['LOAD_TIMESTAMP', 'RECORD_CREATED_TIMESTAMP', 'BATCH_ID'],
        'history_mode': var('history_mode', 'latest')
    }
) }}

{{ scd2_stg(feed('sales_crm', 'stg_dim_opportunity')) }}
