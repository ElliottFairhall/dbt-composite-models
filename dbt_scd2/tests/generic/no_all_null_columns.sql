{#- From the dbt macro library reference (Claude Doc), added 2026-12-01. Cases: run_reusable_checks.py. -#}
{% test no_all_null_columns(model, exclude=[]) %}
{%- set skip = exclude | map('upper') | list -%}
select column_name
from (
{% for c in adapter.get_columns_in_relation(model) if c.name | upper not in skip %}
    select '{{ c.name }}' as column_name,
           count({{ adapter.quote(c.name) }}) as non_null_rows
    from {{ model }}
    {{ 'union all' if not loop.last }}
{% endfor %}
)
where non_null_rows = 0
{% endtest %}
