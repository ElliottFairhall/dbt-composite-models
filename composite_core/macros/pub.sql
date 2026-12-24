{# A model or seed another project publishes, by name: its source when it lives in another project, otherwise a ref.

   The shared macros cannot know which project renders them, so they ask here. `published_by` (written into every
   dbt_project.yml by generate_projects.py) says which project each published model lives in. #}
{% macro pub(name) %}
  {%- set owner = var('published_by', {}).get(name) -%}
  {%- if owner and owner != project_name -%}
    {{- return(source('pub_' ~ owner, name)) -}}
  {%- endif -%}
  {{- return(ref(name)) -}}
{% endmacro %}

{# For a test (or model) that reads other projects' tables: true unless the `domains` variable is set and leaves
   one of them out. A project switched off has no tables, so what reads it must be switched off too. #}
{% macro projects_on() %}
  {%- set on = var('domains', none) -%}
  {%- if on is none -%}{{ return(true) }}{%- endif -%}
  {%- for name in varargs if name not in on -%}{{ return(false) }}{%- endfor -%}
  {{ return(true) }}
{% endmacro %}

{# Whether the `domains` variable leaves a project's tables in. The shared project goes by the name `customer`. #}
{% macro project_is_on(project) %}
  {{ return(projects_on('customer' if project == 'shared' else project)) }}
{% endmacro %}

{# The domain a model belongs to: its project when that has been split off, otherwise the folder under models/. #}
{% macro node_area(node) %}
  {{- return(node.path.split('/')[0] if node.package_name == 'composite' else node.package_name) -}}
{% endmacro %}
