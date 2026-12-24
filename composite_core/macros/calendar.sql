{#- Small helpers for the date and time dimensions. Each gives the same answer on Snowflake and DuckDB. -#}

{# ISO day of week: 1 = Monday ... 7 = Sunday. #}
{% macro iso_day_of_week(date_expr) -%}
  {%- if target.type == 'snowflake' -%}extract(dayofweekiso from {{ date_expr }})
  {%- else -%}extract(isodow from {{ date_expr }}){%- endif -%}
{%- endmacro %}

{# ISO week number, 1 to 53. #}
{% macro iso_week(date_expr) -%}
  {%- if target.type == 'snowflake' -%}extract(weekiso from {{ date_expr }})
  {%- else -%}extract(week from {{ date_expr }}){%- endif -%}
{%- endmacro %}

{# A name picked from a list by a 1-based number. #}
{% macro name_of(number_expr, names) -%}
  case {{ number_expr }}
  {%- for name in names %} when {{ loop.index }} then '{{ name }}'{% endfor %}
  end
{%- endmacro %}

{# Label for an hour from a list of {name, from_hour, to_hour} ranges. A range may wrap past midnight. #}
{% macro label_for_hour(hour_expr, ranges, otherwise='Other') -%}
  case
  {%- for r in ranges %}
    {%- if r.from_hour <= r.to_hour %}
    when {{ hour_expr }} between {{ r.from_hour }} and {{ r.to_hour }} then '{{ r.name }}'
    {%- else %}
    when {{ hour_expr }} >= {{ r.from_hour }} or {{ hour_expr }} <= {{ r.to_hour }} then '{{ r.name }}'
    {%- endif %}
  {%- endfor %}
    else '{{ otherwise }}'
  end
{%- endmacro %}

{# True when the hour is inside any of the {from_hour, to_hour} ranges. #}
{% macro hour_in(hour_expr, ranges) -%}
  (
    false
    {%- for r in ranges %}
    {%- if r.from_hour <= r.to_hour %}
    or {{ hour_expr }} between {{ r.from_hour }} and {{ r.to_hour }}
    {%- else %}
    or {{ hour_expr }} >= {{ r.from_hour }} or {{ hour_expr }} <= {{ r.to_hour }}
    {%- endif %}
    {%- endfor %}
  )
{%- endmacro %}

{#- Retail period (1 to 12) of a retail week. The weeks of each quarter follow the pattern,
    e.g. [4, 4, 5]; a 53rd week belongs to period 12. -#}
{% macro retail_period(week_expr) -%}
  {%- set retail = var('retail_calendar', none) -%}
  {%- if retail -%}
    {%- set pattern = retail.get('pattern', [4, 4, 5]) -%}
    {%- set ns = namespace(weeks=0) -%}
  case
    {%- for p in range(1, 12) %}
    {%- set ns.weeks = ns.weeks + pattern[(p - 1) % 3] | int %}
    when {{ week_expr }} <= {{ ns.weeks }} then {{ p }}
    {%- endfor %}
    else 12
  end
  {%- else -%}
  cast(null as integer)
  {%- endif -%}
{%- endmacro %}
