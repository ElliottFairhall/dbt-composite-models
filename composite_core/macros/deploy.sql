{#- dbt compares a dynamic table's settings with the one deployed, but not its query, so a changed
    report would keep its old logic until someone ran a full refresh. This override of dbt's
    should_full_refresh also replaces a dynamic table whose compiled query is not the one Snowflake
    holds for it. Whitespace is ignored; anything else, comments included, counts as a change. -#}
{% macro should_full_refresh() %}
  {%- set asked = config.get('full_refresh') -%}
  {%- if asked is none -%}{%- set asked = flags.FULL_REFRESH -%}{%- endif -%}
  {%- if not asked and execute and target.type == 'snowflake'
        and config.get('materialized') == 'dynamic_table' and dynamic_table_query_changed() -%}
    {%- set asked = true -%}
  {%- endif -%}
  {% do return(asked) %}
{% endmacro %}

{% macro dynamic_table_query_changed() %}
  {%- set existing = load_cached_relation(this) -%}
  {%- if existing is none or not existing.is_dynamic_table -%}
    {% do return(false) %}
  {%- endif -%}
  {%- set found = run_query("show dynamic tables like '" ~ existing.identifier ~ "' in schema "
        ~ existing.database ~ "." ~ existing.schema) -%}
  {%- for row in found.rows if row['name'] | upper == existing.identifier | upper -%}
    {%- set held = modules.re.sub('\\s+', '', row['text']) -%}
    {%- set wanted = modules.re.sub('\\s+', '', compiled_code) -%}
    {%- if wanted not in held -%}
      {{ log("Query changed, replacing: " ~ existing, info=true) }}
      {% do return(true) %}
    {%- endif -%}
  {%- endfor -%}
  {% do return(false) %}
{% endmacro %}
