{#- Snowflake drops change tracking when a table is recreated, as every `table` model is on each build. A dynamic
    table reading it then fails to refresh, so the reports would go stale after the second run. -#}
{% macro keep_change_tracking() %}
  {%- if target.type == 'snowflake' and config.get('materialized') in ('table', 'incremental') -%}
    alter table {{ this }} set change_tracking = true
  {%- endif -%}
{% endmacro %}
