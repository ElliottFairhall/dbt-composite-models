{#- Cleaning check: no string column may hold leading/trailing whitespace or an empty string. -#}
{% test scd2_no_untrimmed_strings(model, exclude=[]) %}
{%- set skip = exclude | map('lower') | list -%}
select cast(null as varchar) as column_name, cast(null as bigint) as bad_rows where 1 = 0
{%- for c in adapter.get_columns_in_relation(model) if c.is_string() and c.name | lower not in skip %}
union all
select '{{ c.name }}', count(*)
from {{ model }}
where {{ adapter.quote(c.name) }} <> trim({{ adapter.quote(c.name) }}, {{ scd2_ws_chars() }})
   or {{ adapter.quote(c.name) }} = ''
having count(*) > 0
{%- endfor %}
{% endtest %}
