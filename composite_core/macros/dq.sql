{#- Data quality: the rules a model declares in its `meta.dq`, the tests that check them, and the recording of scores.

    meta.dq on a model (all parts optional):
      key            the model's key column
      required       columns that must be filled; their completeness counts towards the score
      non_negative   columns that must be zero or more
      not_future     date or timestamp columns that must not be later than tomorrow
      ordered        [earlier, later] pairs: earlier must not be after later
      accepted       {column: [allowed values]}
      freshness      {column: ..., max_age_hours: ...}, the newest value must be recent
      dup_feed       [source, table]: the feed this model deduplicates, to count discarded duplicate rows
    Severity: structural tests (keys, links, feed keys) are errors; these rules only warn.
-#}

{# A model's node in the graph, found from the relation a generic test receives. #}
{% macro dq_find_node(relation) %}
  {%- for node in graph.nodes.values() if node.resource_type == 'model' and node.alias == relation.identifier -%}
    {{ return(node) }}
  {%- endfor -%}
  {{ return(none) }}
{% endmacro %}

{# The row-level conditions a model's rules turn into: each is a violation when true. #}
{% macro dq_rule_conditions(rules) %}
  {%- set found = [] -%}
  {%- for c in rules.get('non_negative', []) -%}
    {%- do found.append({'rule': 'non_negative', 'column': c, 'condition': c ~ ' < 0'}) -%}
  {%- endfor -%}
  {%- for c in rules.get('not_future', []) -%}
    {%- do found.append({'rule': 'not_future', 'column': c,
        'condition': 'cast(' ~ c ~ ' as timestamp) > cast(' ~ dbt.dateadd('day', 1, 'current_timestamp') ~ ' as timestamp)'}) -%}
  {%- endfor -%}
  {%- for pair in rules.get('ordered', []) -%}
    {%- do found.append({'rule': 'ordered', 'column': pair[1], 'condition': pair[0] ~ ' > ' ~ pair[1]}) -%}
  {%- endfor -%}
  {%- for c, values in rules.get('accepted', {}).items() -%}
    {%- do found.append({'rule': 'accepted', 'column': c,
        'condition': c ~ " is not null and " ~ c ~ " not in ('" ~ values | join("', '") ~ "')"}) -%}
  {%- endfor -%}
  {{ return(found) }}
{% endmacro %}

{# True when a newest-value expression is older than the limit. #}
{% macro dq_stale_condition(newest, max_age_hours) -%}
  {{ newest }} < cast({{ dbt.dateadd('hour', -(max_age_hours | int), 'current_timestamp') }} as timestamp)
{%- endmacro %}

{# Status from a score, using the thresholds in dbt_project.yml. #}
{% macro dq_status(score) -%}
  case
    when {{ score }} is null then 'INFO'
    when {{ score }} >= {{ var('dq_pass_pct', 99) }} then 'PASS'
    when {{ score }} >= {{ var('dq_warn_pct', 95) }} then 'WARN'
    else 'FAIL'
  end
{%- endmacro %}
