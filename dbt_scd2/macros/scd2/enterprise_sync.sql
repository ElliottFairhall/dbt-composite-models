{#-
  Keeps legacy Snowflake SQL columns (MD5_HASH, EFFECTIVE_FROM_DATE, EFFECTIVE_TO_DATE,
  RECORD_CREATED_TIMESTAMP, RECORD_UPDATED_TIMESTAMP) in sync after a dbt scd2 run so
  downstream views, dynamic tables, and stored procedures work identically either way.
-#}
{% macro scd2_sync_enterprise_cols() %}
  {%- if execute -%}
    {%- set sql -%}
      UPDATE {{ this }}
      SET
        MD5_HASH                 = HASH_DIFF,
        EFFECTIVE_FROM_DATE      = CAST(VALID_FROM AS DATE),
        EFFECTIVE_TO_DATE        = CASE
                                     WHEN IS_CURRENT THEN NULL
                                     ELSE CAST({{ dbt.dateadd('day', -1, 'CAST(VALID_TO AS DATE)') }} AS DATE)
                                   END,
        RECORD_CREATED_TIMESTAMP = COALESCE(RECORD_CREATED_TIMESTAMP, CURRENT_TIMESTAMP),
        RECORD_UPDATED_TIMESTAMP = CURRENT_TIMESTAMP
      WHERE MD5_HASH IS DISTINCT FROM HASH_DIFF
         OR EFFECTIVE_FROM_DATE IS DISTINCT FROM CAST(VALID_FROM AS DATE)
         OR EFFECTIVE_TO_DATE IS DISTINCT FROM (CASE WHEN IS_CURRENT THEN NULL ELSE CAST({{ dbt.dateadd('day', -1, 'CAST(VALID_TO AS DATE)') }} AS DATE) END)
         OR RECORD_CREATED_TIMESTAMP IS NULL
    {%- endset -%}
    {%- do run_query(sql) -%}
  {%- endif -%}
{% endmacro %}
