{#- From the dbt macro library reference (Claude Doc), added 2026-12-01. Cases: run_reusable_checks.py. -#}
{% macro list_untested_models(path_contains='') %}
  {% if execute %}
    {% set tested = [] %}
    {% for n in graph.nodes.values() if n.resource_type == 'test' %}
      {% for dep in n.depends_on.nodes %}{% do tested.append(dep) %}{% endfor %}
    {% endfor %}

    {% set missing = [] %}
    {% set matched = [] %}
    {% for n in graph.nodes.values()
         if n.resource_type == 'model' and path_contains in n.path %}
      {% do matched.append(n.name) %}
      {% if n.unique_id not in tested %}
        {% do missing.append(n.name) %}
        {{ log('NO TESTS  ' ~ n.name, info=true) }}
      {% endif %}
    {% endfor %}

    {#- A mistyped path must not read as "everything is tested". -#}
    {% if not matched %}
      {% do exceptions.raise_compiler_error('no models match path ' ~ path_contains) %}
    {% endif %}

    {% if missing | length > 0 %}
      {% do exceptions.raise_compiler_error(missing | length ~ ' model(s) have no tests') %}
    {% endif %}
  {% endif %}
{% endmacro %}
