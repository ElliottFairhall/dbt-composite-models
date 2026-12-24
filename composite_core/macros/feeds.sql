{#- Empty copies of the feed tables in models/sources.yml, so the models can be built and tested before any real feed
    exists. tools/dbt_pipeline.py runs this before `dbt build`:

        dbt run-operation create_feed_tables      (with DBT_FEED_DATABASE set to the test database)

    It only creates schemas and tables and adds columns that are missing, so loaded test rows stay. It refuses to
    touch INTEGRATED_DB, where the real feeds belong to sql_scripts. -#}
{% macro feed_column_type(data_type) -%}
  {%- set type = complete_type(data_type) | lower -%}
  {%- if target.type == 'duckdb' -%}
    {#- semi-structured columns are text locally: not every DuckDB file format can store VARIANT -#}
    {%- if type in ('variant', 'object', 'array') -%}{{ return('varchar') }}{%- endif -%}
    {{ return(type.replace('timestamp_ntz', 'timestamp').replace('number', 'decimal')) }}
  {%- endif -%}
  {{ return(type) }}
{%- endmacro %}

{% macro create_feed_tables() %}
  {%- set schemas = [] -%}
  {%- set made = 0 -%}
  {#- The sources named pub_* are other projects' tables, not feeds. -#}
  {%- for feed in graph.sources.values() | sort(attribute='unique_id') if execute and not feed.source_name.startswith('pub_') -%}
    {%- if feed.database | upper == 'INTEGRATED_DB' -%}
      {{ exceptions.raise_compiler_error('create_feed_tables never writes to INTEGRATED_DB: set DBT_FEED_DATABASE') }}
    {%- endif -%}
    {%- set relation = api.Relation.create(database=feed.database, schema=feed.schema, identifier=feed.identifier,
                                           type='table') -%}
    {%- if feed.schema not in schemas -%}
      {%- do run_query('create schema if not exists ' ~ feed.database ~ '.' ~ feed.schema) -%}
      {%- do schemas.append(feed.schema) -%}
    {%- endif -%}
    {%- set definitions = [] -%}
    {%- for name, column in feed.columns.items() -%}
      {%- do definitions.append(name ~ ' ' ~ feed_column_type(column.data_type)) -%}
    {%- endfor -%}
    {%- do run_query('create table if not exists ' ~ relation ~ ' (' ~ definitions | join(', ') ~ ')') -%}
    {%- set present = adapter.get_columns_in_relation(relation) | map(attribute='name') | map('lower') | list -%}
    {%- for name, column in feed.columns.items() if name | lower not in present -%}
      {%- do run_query('alter table ' ~ relation ~ ' add column ' ~ name ~ ' ' ~ feed_column_type(column.data_type)) -%}
    {%- endfor -%}
  {%- endfor -%}
  {%- do adapter.commit() if execute and target.type == 'duckdb' -%}
  {{ log('Feed tables are in place for ' ~ graph.sources | length ~ ' sources.', info=True) }}
{% endmacro %}
