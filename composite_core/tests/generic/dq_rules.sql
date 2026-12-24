{% test dq_rules(model) %}
{{ config(store_failures=true) }}
{#- The business rules the model declares in meta.dq. Returns one row per rule that has violations. -#}
{%- set rules = {} -%}
{%- if execute -%}
  {%- set node = dq_find_node(model) -%}
  {%- if node and node.meta and node.meta.get('dq') -%}{%- set rules = node.meta.get('dq') -%}{%- endif -%}
{%- endif -%}
{%- set parts = [] -%}
{%- for r in dq_rule_conditions(rules) -%}
  {%- do parts.append("select '" ~ r.rule ~ ":" ~ r.column ~ "' as rule, count(*) as violations from " ~ model ~ " where " ~ r.condition) -%}
{%- endfor -%}
{%- set fresh = rules.get('freshness') -%}
{#- sample feeds are static, so their age says nothing; the pipeline turns this off for them -#}
{%- if fresh and var('dq_check_freshness', true) -%}
  {%- do parts.append("select 'stale:" ~ fresh.column ~ "' as rule, count(*) as violations from (select max(" ~ fresh.column ~ ") as newest from " ~ model ~ ") as t where " ~ dq_stale_condition('newest', fresh.get('max_age_hours', var('dq_max_age_hours', 48)))) -%}
{%- endif -%}
{%- if parts %}
select rule, violations from (
    {{ parts | join('\n    union all\n    ') }}
) as r
where violations > 0
{%- else %}
select 1 as nothing where 1 = 0
{%- endif %}
{% endtest %}
