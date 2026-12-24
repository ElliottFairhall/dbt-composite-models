{#- Classification tags, on Snowflake only, when the variable `classification` is on (hardening plan H5). The masking
    policies are attached to the tag PII_CLASS (sql_scripts/90_DEMO_DB/DBT_COMPOSITE), so tagging a column masks it.
    The rules come from solutions/dbt_composite/classification.yml through classification_list.sql.
-#}
{% macro classification_on() %}
  {{- return(target.type == 'snowflake' and var('classification', false)) -}}
{% endmacro %}

{% macro column_class(table, column) %}
  {%- set rule = classification_rules().columns.get(column | lower) -%}
  {%- if not rule -%}{{- return('') -}}{%- endif -%}
  {%- set name = table | lower -%}
  {%- for word in rule[2] if word in name -%}{{- return('') -}}{%- endfor -%}
  {%- if not rule[1] -%}{{- return(rule[0]) -}}{%- endif -%}
  {%- for word in rule[1] if word in name -%}{{- return(rule[0]) -}}{%- endfor -%}
  {{- return('') -}}
{% endmacro %}

{#- A post-hook of every model and seed: a replaced table loses its tags, so they are set on every run. -#}
{% macro classify_columns() %}
  {%- if execute and classification_on() -%}
    {%- set kind = {'dynamic_table': 'dynamic table', 'view': 'view'}.get(config.get('materialized'), 'table') -%}
    {%- set tags = target.database ~ '.GOVERNANCE.' -%}
    {%- for c in adapter.get_columns_in_relation(this) -%}
      {%- set class = column_class(this.identifier, c.name) -%}
      {%- if class -%}
        {%- do run_query('alter ' ~ kind ~ ' ' ~ this ~ ' alter column ' ~ c.quoted ~ ' set tag ' ~ tags ~ "PII_CLASS = '" ~ class ~ "'") -%}
      {%- endif -%}
    {%- endfor -%}
    {%- set owner = classification_rules().table_owners.get(this.identifier | lower) -%}
    {%- if owner -%}
      {%- do run_query('alter ' ~ kind ~ ' ' ~ this ~ ' set tag ' ~ tags ~ "DATA_DOMAIN = '" ~ owner ~ "'") -%}
    {%- endif -%}
  {%- endif -%}
{% endmacro %}

{#- Each schema this project builds in is tagged with the domain that owns it, which its tables inherit. -#}
{% macro tag_schemas() %}
  {%- if execute and classification_on() and domain_schemas_on() -%}
    {%- set done = [] -%}
    {%- for node in graph.nodes.values() if node.resource_type in ['model', 'seed'] and node.package_name == project_name -%}
      {%- set schema = node.schema | upper -%}
      {%- if schema not in done and schema != 'OPS' and adapter.get_relation(target.database, node.schema, node.alias) -%}
        {%- do done.append(schema) -%}
        {%- set domain = classification_rules().schema_owners.get(schema, schema.replace('_STG', '').replace('_RPT', '')) -%}
        {%- do run_query('alter schema ' ~ target.database ~ '.' ~ schema ~ ' set tag ' ~ target.database ~ ".GOVERNANCE.DATA_DOMAIN = '" ~ domain ~ "'") -%}
      {%- endif -%}
    {%- endfor -%}
  {%- endif -%}
{% endmacro %}
