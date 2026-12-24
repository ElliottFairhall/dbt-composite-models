{#- From the dbt macro library reference (Claude Doc), added 2026-12-01. Cases: run_reusable_checks.py. -#}
{% test row_count_matches_legacy(model, tolerance_pct=0) %}
{%- set legacy = get_model_meta(model, 'legacy_table') -%}
{%- if execute and legacy is none -%}
  {{ exceptions.raise_compiler_error('Set config.meta.legacy_table on ' ~ model) }}
{%- endif -%}
with a as (select count(*) as n from {{ model }}),
     b as (select count(*) as n from {{ legacy or model }})
select a.n as model_rows, b.n as legacy_rows
from a cross join b
where abs(a.n - b.n) > b.n * {{ tolerance_pct }} / 100
{% endtest %}
