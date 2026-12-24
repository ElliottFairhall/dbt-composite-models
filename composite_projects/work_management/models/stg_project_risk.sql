{{ config(
    materialized='view',
    meta={
        'key_columns': ['PROJECT_RISK_ID'],
        'load_ts_column': 'RECORD_UPDATED_TIMESTAMP',
        'exclude_cols': ['LOAD_TIMESTAMP', 'RECORD_CREATED_TIMESTAMP', 'BATCH_ID'],
        'history_mode': var('history_mode', 'latest')
    }
) }}

{{ scd2_stg(feed('work_management', 'stg_dim_project_risk')) }}
