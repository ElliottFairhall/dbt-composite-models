{#- From the dbt macro library reference (Claude Doc), added 2026-12-01. Cases: run_reusable_checks.py. -#}
{% macro null_count(column_name) %}
  {{ return(adapter.dispatch('null_count')(column_name)) }}
{% endmacro %}

{% macro default__null_count(column_name) %}
  sum(case when {{ column_name }} is null then 1 else 0 end)
{% endmacro %}

{% macro snowflake__null_count(column_name) %}
  count_if({{ column_name }} is null)
{% endmacro %}
