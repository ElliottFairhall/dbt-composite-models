{#- Which commit was last built and tested successfully, so tools/dbt_pipeline.py can deploy only what changed since.
    The table lives beside the models: dropping the database forgets it, and the next deployment builds everything. -#}
{% macro deployments_relation() %}
  {{- return(api.Relation.create(database=target.database, schema=ops_schema(), identifier='dbt_deployments')) -}}
{%- endmacro %}

{% macro last_deployment() %}
  {%- if execute and adapter.get_relation(target.database, ops_schema(), 'dbt_deployments') -%}
    {%- set rows = run_query('select commit_sha, feed_database from ' ~ deployments_relation()
                             ~ ' order by deployed_at desc limit 1') -%}
    {%- if rows.rows | length -%}
      {{ log('LAST_DEPLOYMENT=' ~ rows.rows[0][0] ~ '|' ~ rows.rows[0][1], info=True) }}
    {%- endif -%}
  {%- endif -%}
{% endmacro %}

{% macro record_deployment(commit) %}
  {%- set table = deployments_relation() -%}
  {%- set feeds = env_var('DBT_FEED_DATABASE', 'INTEGRATED_DB') -%}
  {%- do run_query('create schema if not exists ' ~ target.database ~ '.' ~ ops_schema()) -%}
  {%- do run_query('create table if not exists ' ~ table
                   ~ ' (commit_sha varchar(40), feed_database varchar(255), deployed_at timestamp)') -%}
  {%- do run_query('insert into ' ~ table ~ " (commit_sha, feed_database, deployed_at) values ('"
                   ~ commit ~ "', '" ~ feeds ~ "', current_timestamp)") -%}
  {%- do adapter.commit() if target.type == 'duckdb' -%}
{% endmacro %}
