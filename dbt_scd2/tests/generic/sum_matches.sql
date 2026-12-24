{#- From the dbt macro library reference (Claude Doc), added 2026-12-01. Cases: run_reusable_checks.py. -#}
{% test sum_matches(model, column_name, compare_model, compare_column=none, tolerance=0) %}
{%- set other = compare_column or column_name -%}
with a as (select sum({{ column_name }}) as v from {{ model }}),
     b as (select sum({{ other }}) as v from {{ compare_model }})
select a.v as model_value, b.v as compare_value,
       abs(coalesce(a.v, 0) - coalesce(b.v, 0)) as diff
from a cross join b
where abs(coalesce(a.v, 0) - coalesce(b.v, 0)) > {{ tolerance }}
{% endtest %}
