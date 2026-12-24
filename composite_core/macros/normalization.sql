{#- The normalisation metadata, generated from the dbt graph: each dimension or fact that reads a staging feed, with the
    feed's columns, types and keys. vw_normalization_view_sql turns it into the CREATE VIEW text. -#}

{# A column type from sources.yml, with any unfinished "number(5," closed. #}
{% macro complete_type(data_type) %}
  {%- set t = (data_type or 'varchar') | string -%}
  {%- if '(' in t and ')' not in t -%}{{ return(t.rstrip(', ') ~ ', 0)') }}{%- endif -%}
  {{ return(t) }}
{% endmacro %}

{% macro sql_text(value) -%}'{{ (value | string) | replace("'", "''") }}'{%- endmacro %}

{# One entry per modelled feed: model, source, target and its columns. #}
{% macro normalization_entries() %}
  {%- set entries = [] -%}
  {%- if execute -%}
    {%- for node in graph.nodes.values() if node.resource_type == 'model' and node.config.enabled
          and node_area(node) != 'reporting' and node.sources and (node.meta or {}).get('dq') -%}
      {#- The feed a model reads is the source that is not another project's published table. -#}
      {%- set feed_sources = [] -%}
      {%- for s in node.sources if not s[0].startswith('pub_') -%}{%- do feed_sources.append(s) -%}{%- endfor -%}
      {%- set src = graph.sources.get('source.' ~ project_name ~ '.' ~ feed_sources[0][0] ~ '.' ~ feed_sources[0][1]) if feed_sources else none -%}
      {%- if src -%}
        {%- set rules = node.meta.dq -%}
        {%- set required = rules.get('required', []) -%}
        {%- set ids = required[1:] -%}
        {%- do entries.append({'node': node, 'source': src, 'ids': ids, 'required': required,
                               'order': (rules.freshness.column ~ ' DESC') if rules.get('freshness') else ''}) -%}
      {%- endif -%}
    {%- endfor -%}
  {%- endif -%}
  {{ return(entries) }}
{% endmacro %}

{# The rows of normalization_model for these entries (an empty table of the same shape when there are none).
   Each project writes the rows of its own models, by record_normalization below; the table is in the metadata project. #}
{% macro normalization_model_select(entries) %}
{% if entries %}
{% for e in entries -%}
select
    {{ sql_text(e.node.name) }} as model_name,
    {{ sql_text(e.source.database) }} as source_database,
    {{ sql_text(e.source.schema) }} as source_schema,
    {{ sql_text(e.source.identifier) }} as source_table,
    {{ sql_text(e.node.database) }} as target_database,
    {{ sql_text(e.node.schema) }} as target_schema,
    {{ sql_text(e.node.alias) }} as target_table,
    cast(null as varchar) as source_filter_condition,
    {{ sql_text(e.ids | join(', ')) }} as partition_by_expression,
    {{ sql_text(e.order) }} as order_by_expression,
    true as is_active,
    {{ sql_text('Latest row per ' ~ (e.ids | join(', ')) ~ ' from ' ~ e.source.identifier) }} as model_description,
    'dbt' as created_by,
    'dbt' as updated_by,
    cast(current_timestamp as timestamp) as record_created_timestamp,
    cast(current_timestamp as timestamp) as record_updated_timestamp
{{ 'union all' if not loop.last }}
{% endfor %}
{% else %}
select
    cast(null as varchar) as model_name,
    cast(null as varchar) as source_database,
    cast(null as varchar) as source_schema,
    cast(null as varchar) as source_table,
    cast(null as varchar) as target_database,
    cast(null as varchar) as target_schema,
    cast(null as varchar) as target_table,
    cast(null as varchar) as source_filter_condition,
    cast(null as varchar) as partition_by_expression,
    cast(null as varchar) as order_by_expression,
    cast(null as boolean) as is_active,
    cast(null as varchar) as model_description,
    cast(null as varchar) as created_by,
    cast(null as varchar) as updated_by,
    cast(null as timestamp) as record_created_timestamp,
    cast(null as timestamp) as record_updated_timestamp
where 1 = 0
{% endif %}
{% endmacro %}

{# The same for normalization_model_column. #}
{% macro normalization_column_select(entries) %}
{% if entries %}
{%- set parts = [] -%}
{%- for e in entries -%}
  {%- for name, column in e.source.columns.items() -%}
    {%- do parts.append(
        "select " ~ sql_text(e.node.name) ~ " as model_name, " ~ sql_text(name) ~ " as column_name, "
        ~ sql_text(name) ~ " as source_expression, " ~ sql_text(complete_type(column.data_type)) ~ " as target_data_type, "
        ~ loop.index ~ " as ordinal_position, " ~ ('true' if name in e.ids else 'false') ~ " as is_business_key, "
        ~ ('true' if name in e.required else 'false') ~ " as is_required, cast(null as varchar) as default_expression, "
        ~ "cast(null as varchar) as column_description, 'dbt' as created_by, 'dbt' as updated_by, "
        ~ "cast(current_timestamp as timestamp) as record_created_timestamp, "
        ~ "cast(current_timestamp as timestamp) as record_updated_timestamp") -%}
  {%- endfor -%}
{%- endfor -%}
{{ parts | join('
union all
') }}
{% else %}
select
    cast(null as varchar) as model_name,
    cast(null as varchar) as column_name,
    cast(null as varchar) as source_expression,
    cast(null as varchar) as target_data_type,
    cast(null as integer) as ordinal_position,
    cast(null as boolean) as is_business_key,
    cast(null as boolean) as is_required,
    cast(null as varchar) as default_expression,
    cast(null as varchar) as column_description,
    cast(null as varchar) as created_by,
    cast(null as varchar) as updated_by,
    cast(null as timestamp) as record_created_timestamp,
    cast(null as timestamp) as record_updated_timestamp
where 1 = 0
{% endif %}
{% endmacro %}

{# on-run-end hook of every project: record what this project's models read from the feeds. The tables are made here
   if they are not there yet, so the order the projects run in does not matter; the models of the same names only
   keep them in place. #}
{% macro record_normalization() %}
  {%- if not execute or flags.WHICH == 'run-operation' or not var('record_normalization', true) -%}{{ return('') }}{%- endif -%}
  {%- set entries = normalization_entries() -%}
  {%- if entries | length == 0 -%}{{ return('') }}{%- endif -%}
  {%- set names = entries | map(attribute='node') | map(attribute='name') | map('string') | list -%}
  {%- set tables = [
        ('normalization_model', normalization_model_select([]), normalization_model_select(entries)),
        ('normalization_model_column', normalization_column_select([]), normalization_column_select(entries)),
  ] -%}
  {%- for table, shape, rows in tables -%}
    {%- do run_query('create schema if not exists ' ~ target.database ~ '.' ~ ops_schema()) if domain_schemas_on() -%}
    {%- set holder = api.Relation.create(database=target.database, schema=ops_schema(), identifier=table) -%}
    {%- do run_query('create table if not exists ' ~ holder ~ ' as select * from (' ~ shape ~ ') as shape') -%}
    {%- do run_query("delete from " ~ holder ~ " where model_name in ('" ~ (names | join("', '")) ~ "')") -%}
    {%- if rows | trim != '' -%}
      {%- do run_query('insert into ' ~ holder ~ ' select * from (' ~ rows ~ ') as written') -%}
    {%- endif -%}
  {%- endfor -%}
  {{ return('') }}
{% endmacro %}
