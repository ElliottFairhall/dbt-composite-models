{#- Versions of a key must not overlap, and must not leave gaps unless gaps are allowed
    (a key that disappears and later returns legitimately leaves a gap). -#}
{% test scd2_contiguous_history(model, key_column='row_key', allow_gaps=false) %}
with ordered as (
    select
        {{ key_column }} as key_value,
        valid_from,
        valid_to,
        lag(valid_to) over (partition by {{ key_column }} order by valid_from) as previous_valid_to
    from {{ model }}
)
select *
from ordered
where previous_valid_to is not null
  and (valid_from < previous_valid_to
       {%- if not allow_gaps %} or valid_from > previous_valid_to{% endif %})
{% endtest %}
