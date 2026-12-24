{{ config(
    materialized='view',
    meta={
        'key_columns': ['ORG_UNIT_ID'],
        'load_ts_column': 'RECORD_UPDATED_TIMESTAMP',
        'exclude_cols': ['LOAD_TIMESTAMP', 'RECORD_CREATED_TIMESTAMP', 'BATCH_ID'],
        'history_mode': var('history_mode', 'latest')
    }
) }}

{{ scd2_stg(feed('reference_data', 'stg_dim_org_unit')) }}
