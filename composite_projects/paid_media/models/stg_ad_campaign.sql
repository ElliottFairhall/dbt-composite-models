{{ config(
    materialized='view',
    meta={
        'key_columns': ['CAMPAIGN_ID', 'PLATFORM'],
        'load_ts_column': 'RECORD_UPDATED_TIMESTAMP',
        'exclude_cols': ['LOAD_TIMESTAMP', 'BATCH_ID'],
        'history_mode': var('history_mode', 'latest')
    }
) }}

{{ scd2_stg(feed('paid_media', 'stg_dim_ad_campaign')) }}
