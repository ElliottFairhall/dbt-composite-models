{{ config(
    materialized='view',
    meta={
        'key_columns': ['ACCOUNT_NUMBER'],
        'load_ts_column': 'RECORD_UPDATED_TIMESTAMP',
        'exclude_cols': ['LOAD_TIMESTAMP', 'RECORD_CREATED_TIMESTAMP', 'BATCH_ID'],
        'history_mode': var('history_mode', 'latest'),
        'type1_cols': ['DESCRIPTION'],
        'type1_change_log': true
    }
) }}

{{ scd2_stg(feed('finance', 'stg_dim_gl_account')) }}
