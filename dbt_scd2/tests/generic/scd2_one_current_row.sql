{#- Exactly one current version per key (or at most one when deletes are allowed to close a key). -#}
{% test scd2_one_current_row(model, key_column='row_key', current_flag='is_current', allow_no_current=false) %}
select
    {{ key_column }},
    sum(case when {{ current_flag }} then 1 else 0 end) as current_rows
from {{ model }}
group by {{ key_column }}
having sum(case when {{ current_flag }} then 1 else 0 end)
    {{ '> 1' if allow_no_current else '<> 1' }}
{% endtest %}
