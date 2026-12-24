{#- Shared by the forecast window views. Works on Snowflake and on DuckDB. -#}
{% macro day_of(expr) -%}cast({{ expr }} as date){%- endmacro %}

{# One row: the as-of date and the starts of its ISO week, month, fiscal quarter and fiscal year. #}
{% macro forecast_anchor() -%}
  {%- set given = var('forecast_as_of_date', none) %}
  {%- set first_month = var('fiscal_year_start_month', 1) | int %}
  {%- set weekday = 'isodow' if target.type == 'duckdb' else 'dayofweekiso' %}
    select
        d.as_of_date,
        {{ day_of(dbt.dateadd('day', '1 - ' ~ weekday ~ '(d.as_of_date)', 'd.as_of_date')) }} as week_start,
        d.month_start,
        {{ day_of(dbt.dateadd('month', '-mod(month(d.as_of_date) - ' ~ first_month ~ ' + 12, 3)', 'd.month_start')) }} as quarter_start,
        {{ day_of(dbt.dateadd('month', '-mod(month(d.as_of_date) - ' ~ first_month ~ ' + 12, 12)', 'd.month_start')) }} as year_start
    from (
        select t.as_of_date, {{ day_of(dbt.date_trunc('month', 't.as_of_date')) }} as month_start
        from (select {{ "cast('" ~ given ~ "' as date)" if given else 'current_date' }} as as_of_date) as t
    ) as d
{%- endmacro %}
