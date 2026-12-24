{#- Cleaning and comparison used to match customer records. Both work on Snowflake and on DuckDB. -#}

{% macro strip_to(expr, keep) -%}
  regexp_replace({{ expr }}, '[^{{ keep }}]', ''{% if target.type == 'duckdb' %}, 'g'{% endif %})
{%- endmacro %}

{% macro edit_distance(a, b) -%}
  {{ 'levenshtein' if target.type == 'duckdb' else 'editdistance' }}({{ a }}, {{ b }})
{%- endmacro %}

{# The value from the most preferred record that has one: `pref` is 1 for the most preferred. #}
{% macro best_value(column, pref='pref') -%}
  substr(min(lpad(cast({{ pref }} as varchar), 9, '0') || cast({{ column }} as varchar)), 10)
{%- endmacro %}

{# Marketing consent: the most restrictive answer wins, so matching never opts anyone in. #}
{% macro strictest_consent(column) -%}
  case when count({{ column }}) = 0 then null
       else min(case when {{ column }} then 1 when not {{ column }} then 0 end) = 1 end
{%- endmacro %}

{# The shared ID behind a customer_id as facts carry it, without the system. An ID that stands for
   different customers in two systems is left out rather than guessed. #}
{% macro unified_customers_by_id() -%}
(select customer_id, min(unified_customer_id) as unified_customer_id
 from {{ pub('bridge_customer_identity') }}
 where not coalesce(is_deleted, false)
 group by customer_id
 having count(distinct unified_customer_id) = 1)
{%- endmacro %}
