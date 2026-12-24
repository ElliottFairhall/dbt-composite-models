{{ config(
    materialized='view',
    meta={
        'key_columns': ['SUBSCRIPTION_ID'],
        'load_ts_column': 'RECORD_UPDATED_TIMESTAMP',
        'exclude_cols': ['LOAD_TIMESTAMP', 'BATCH_ID'],
        'history_mode': var('history_mode', 'latest')
    }
) }}

{{ scd2_stg(feed('subscriptions', 'stg_dim_subscription')) }}
