{{ config(
    materialized='view',
    meta={
        'key_columns': ['AD_SET_ID', 'PLATFORM'],
        'load_ts_column': 'RECORD_UPDATED_TIMESTAMP',
        'exclude_cols': ['LOAD_TIMESTAMP', 'RECORD_CREATED_TIMESTAMP', 'BATCH_ID'],
        'history_mode': var('history_mode', 'latest')
    }
) }}

{{ scd2_stg(feed('marketing', 'stg_dim_ad_set')) }}
