{# rebuild: every distinct version is kept, so late rows and intermediate versions are applied #}
{{ config(
    meta={
        'key_columns': ['account_id'],
        'load_ts_column': 'loaded_at',
        'exclude_cols': ['batch'],
        'type1_cols': ['email'],
        'history_mode': 'rebuild'
    }
) }}
{{ scd2_stg(ref('raw_account')) }}
