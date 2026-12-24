{#- Let the reader role read a report.

    A post-hook of every report. Snowflake only, and only when the `reader_role` variable names a role.
    The role is made once by deploy/reader_role.sql. It gets SELECT on reports and on nothing else, so
    it cannot read the feeds, dimensions or facts behind them. A replaced dynamic table loses its
    grants, so they are given again on every run.
-#}
{% macro grant_reader() %}
  {%- set role = var('reader_role', '') -%}
  {%- if target.type == 'snowflake' and role -%}
    {%- set kind = {'dynamic_table': 'dynamic table', 'view': 'view'}.get(config.get('materialized'), 'table') -%}
    {%- do run_query('grant usage on schema ' ~ this.database ~ '.' ~ this.schema ~ ' to role ' ~ role) %}
    grant select on {{ kind }} {{ this }} to role {{ role }}
  {%- endif -%}
{% endmacro %}
