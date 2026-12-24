{% test dq_no_failing_tables(model) %}
{{ config(store_failures=true) }}
{#- Tables whose latest quality score is below the warning threshold. -#}
select table_name, table_score, table_status
from {{ model }}
where table_status = 'FAIL'
{% endtest %}
