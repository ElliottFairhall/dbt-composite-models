{% test has_unknown_member(model, column_name) %}
{#- A dimension holds its unknown member, the row with key '-1', which every unresolved link points at. -#}
select 1 as missing_unknown_member
where not exists (select 1 from {{ model }} where {{ column_name }} = '-1')
{% endtest %}
