{#- From the dbt macro library reference (Claude Doc), added 2026-12-01. Cases: run_reusable_checks.py. -#}
{% test fingerprint_matches(model, compare_model, columns) %}
{%- set cols = columns | join(', ') -%}
select a.fp as model_fp, b.fp as compare_fp
from (select hash_agg({{ cols }}) as fp from {{ model }}) a
cross join (select hash_agg({{ cols }}) as fp from {{ compare_model }}) b
where a.fp != b.fp
{% endtest %}
