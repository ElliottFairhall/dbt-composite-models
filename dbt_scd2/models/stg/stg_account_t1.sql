{# email is a Type 1 column: overwritten in place, never creates a version #}
{{ config(meta={'key_columns': ['account_id'], 'load_ts_column': 'loaded_at', 'exclude_cols': ['batch'], 'type1_cols': ['email']}) }}
{{ scd2_stg(ref('raw_account')) }}
