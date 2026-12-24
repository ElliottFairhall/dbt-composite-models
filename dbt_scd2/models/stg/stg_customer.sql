{{ config(
    meta={
        'key_columns': ['customer_id'],
        'load_ts_column': 'loaded_at',
        'exclude_cols': ['batch'],
        'clean_rules': ['trim', 'empty_to_null']
    }
) }}

{{ scd2_stg(ref('raw_customer')) }}
