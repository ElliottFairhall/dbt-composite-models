{% test dq_no_volume_drop(model) %}
{{ config(store_failures=true) }}
{#- Tables that lost more than var dq_max_drop_pct percent of their rows since the previous recorded run. -#}
select table_name, previous_records, total_records, row_change_pct
from {{ model }}
where row_change_pct < -{{ var('dq_max_drop_pct', 50) }}
{% endtest %}
