{#- From the dbt macro library reference (Claude Doc), added 2026-12-01. Cases: run_reusable_checks.py. -#}
{% macro audit_stale_tables(database, schema, max_age_hours=48) %}
  {% if execute %}
    {% set count_sql %}
      select count(*)
      from {{ database }}.information_schema.tables
      where table_schema = upper('{{ schema }}') and table_type = 'BASE TABLE'
    {% endset %}
    {#- A mistyped schema has no tables, which must not read as "all fresh". -#}
    {% if run_query(count_sql).rows[0][0] == 0 %}
      {% do exceptions.raise_compiler_error('no tables found in ' ~ database ~ '.' ~ schema) %}
    {% endif %}

    {% set sql %}
      select table_name, row_count, last_altered
      from {{ database }}.information_schema.tables
      where table_schema = upper('{{ schema }}')
        and table_type = 'BASE TABLE'
        and (row_count = 0
             or last_altered < dateadd('hour', -{{ max_age_hours }}, current_timestamp()))
      order by last_altered
    {% endset %}
    {% set res = run_query(sql) %}
    {% for r in res.rows %}
      {{ log(r[0] ~ '  rows=' ~ r[1] ~ '  last_altered=' ~ r[2], info=true) }}
    {% endfor %}
    {% if res.rows | length > 0 %}
      {% do exceptions.raise_compiler_error(res.rows | length ~ ' empty or stale table(s) in ' ~ database ~ '.' ~ schema) %}
    {% endif %}
  {% endif %}
{% endmacro %}
