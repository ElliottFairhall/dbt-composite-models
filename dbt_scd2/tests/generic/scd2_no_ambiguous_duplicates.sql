{#- Warns when duplicate raw rows disagree on content at the winning timestamp. The winner is still chosen
    deterministically, but the source needs a real tie-breaker. -#}
{% test scd2_no_ambiguous_duplicates(model) %}
{{ config(severity='warn') }}
select row_key, _scd2_dup_rows
from {{ model }}
where _scd2_conflict
{% endtest %}
