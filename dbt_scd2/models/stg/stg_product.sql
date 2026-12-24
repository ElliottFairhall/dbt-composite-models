{{ config(
    meta={
        'key_strategy': 'full_row_hash',
        'exclude_cols': ['batch'],
        'clean_rules': ['trim', 'collapse_ws', 'empty_to_null']
    }
) }}

{{ scd2_stg(ref('raw_product')) }}
