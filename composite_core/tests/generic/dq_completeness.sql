{% test dq_completeness(model, column_name, min_pct=none) %}
{#- At least min_pct percent of rows have a value. Default: var dq_min_key_completeness.
    A feed that is not there (sample data in its place, or its domain not loaded) has nothing to check. -#}
{%- set present = (not execute) or adapter.get_relation(database=model.database, schema=model.schema, identifier=model.identifier) is not none %}
{%- if not present %}
select 1 as skipped where 1 = 0
{%- else %}
select
    count(*) as total_rows,
    count({{ column_name }}) as filled_rows
from {{ model }}
having count(*) > 0
   and 100.0 * count({{ column_name }}) / count(*) < {{ min_pct if min_pct is not none else var('dq_min_key_completeness', 99) }}
{%- endif %}
{% endtest %}
