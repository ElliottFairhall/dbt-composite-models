{#- From the dbt macro library reference (Claude Doc), added 2026-12-01. Cases: run_reusable_checks.py. -#}
{% test row_count_matches(model, compare_model, tolerance_pct=0) %}
with a as (select count(*) as n from {{ model }}),
     b as (select count(*) as n from {{ compare_model }})
select a.n as model_rows, b.n as compare_rows
from a cross join b
where abs(a.n - b.n) > b.n * {{ tolerance_pct }} / 100
{% endtest %}
