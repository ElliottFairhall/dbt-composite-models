{#- A schema per domain, on Snowflake only (split plan H4; the variable `domain_schemas` turns it off). DuckDB keeps
    one schema, so the local checks read every table by its name alone.

        <DOMAIN>_STG   staging views and history tables
        <DOMAIN>       dimensions, facts, bridges and reference seeds: what other domains may read
        <DOMAIN>_RPT   the reports on that domain
        OPS            run log, quality scores, alerts and the other tables about the runs themselves

    tools/composite_layout.py says the same in Python (`schema_of`); tests/test_domain_schemas.py holds them together. -#}
{% macro domain_schemas_on() %}
  {{- return(target.type == 'snowflake' and var('domain_schemas', false)) -}}
{% endmacro %}

{% macro domain_schema(node) %}
  {%- set area = node_area(node) -%}
  {%- if area in ['metadata', 'data_quality', 'composite'] -%}{{- return('OPS') -}}{%- endif -%}
  {%- if area == 'reporting' -%}
    {%- set parts = node.path.split('/') -%}
    {{- return((parts[1] if parts[0] == 'reporting' else parts[0]) | upper ~ '_RPT') -}}
  {%- endif -%}
  {%- if node.name.startswith(('stg_', 'ods_', 'demo_')) -%}{{- return(area | upper ~ '_STG') -}}{%- endif -%}
  {{- return(area | upper) -}}
{% endmacro %}

{#- A view of every dimension a domain's facts use that another schema owns, so no domain has facts without their
    dimensions. The list is generated (conformed_list.sql). Each project makes its own domain's views at the end of
    its run, and the project-wide run (composite) makes them all, catching any whose owner was built later. One definition and one copy of the data: the view follows its owner.
-#}
{% macro create_conformed_views() %}
  {%- if execute and domain_schemas_on() -%}
    {%- for schema, dim, owner in conformed_dimensions() -%}
      {%- if (project_name == 'composite' or schema == project_name | upper) and adapter.get_relation(target.database, owner, dim) -%}
        {%- do run_query('create schema if not exists ' ~ target.database ~ '.' ~ schema) -%}
        {%- do run_query('create or replace view ' ~ target.database ~ '.' ~ schema ~ '.' ~ dim ~ ' copy grants as select * from ' ~ target.database ~ '.' ~ owner ~ '.' ~ dim) -%}
      {%- endif -%}
    {%- endfor -%}
  {%- endif -%}
{% endmacro %}

{# Where the run log and the other tables about the runs live. #}
{% macro ops_schema() %}
  {{- return('OPS' if domain_schemas_on() else target.schema) -}}
{% endmacro %}
