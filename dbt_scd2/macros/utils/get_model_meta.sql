{#- From the dbt macro library reference (Claude Doc), added 2026-12-01. Cases: run_reusable_checks.py. -#}
{% macro get_model_meta(relation, key, default=none) %}
  {% if execute %}
    {% for n in graph.nodes.values()
         if n.resource_type == 'model'
         and n.alias | lower == relation.identifier | lower
         and n.schema | lower == relation.schema | lower %}
      {{ return(n.config.meta.get(key, default)) }}
    {% endfor %}
  {% endif %}
  {{ return(default) }}
{% endmacro %}
