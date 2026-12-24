{#- The current rows must reproduce the stage: same keys, same content hash.
    With full_snapshot, current rows that are missing from the stage also fail. -#}
{% test scd2_current_matches_stage(model, stage, full_snapshot=true) %}
select 'missing_or_changed' as issue, s.row_key
from {{ stage }} as s
left join (select row_key, hash_diff from {{ model }} where is_current) as c
       on c.row_key = s.row_key
where c.row_key is null or c.hash_diff <> s.hash_diff
{% if full_snapshot %}
union all
select 'extra_current' as issue, c.row_key
from {{ model }} as c
left join {{ stage }} as s on s.row_key = c.row_key
where c.is_current and s.row_key is null
{% endif %}
{% endtest %}
