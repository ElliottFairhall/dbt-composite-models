{#- From the dbt macro library reference (Claude Doc), added 2026-12-01. Cases: run_reusable_checks.py. -#}
{% test null_rate_below(model, column_name, max_rate=0.01) %}
select null_rate
from (
    select count_if({{ column_name }} is null) / nullif(count(*), 0) as null_rate
    from {{ model }}
)
where null_rate > {{ max_rate }}
{% endtest %}
