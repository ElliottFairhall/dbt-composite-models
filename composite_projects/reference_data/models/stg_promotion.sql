{{ config(
    materialized='view',
    meta={
        'key_columns': ['PROMOTION_ID'],
        'load_ts_column': 'RECORD_UPDATED_TIMESTAMP',
        'exclude_cols': ['LOAD_TIMESTAMP', 'RECORD_CREATED_TIMESTAMP', 'BATCH_ID'],
        'history_mode': var('history_mode', 'latest'),
        'type1_cols': ['PROMOTION_DESCRIPTION'],
        'type1_change_log': true
    }
) }}

{{ scd2_stg(feed('marketing', 'stg_dim_promotion')) }}
