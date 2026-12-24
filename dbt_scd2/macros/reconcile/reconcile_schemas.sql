{#- From the dbt macro library reference (Claude Doc), added 2026-12-01. Cases: run_reusable_checks.py. -#}
{% macro reconcile_schemas(left_db, left_schema, right_db, right_schema, exclude=[], fail_on_mismatch=true) %}
  {% if not execute %}{{ return('') }}{% endif %}

  {% set common_tables_sql %}
    select l.table_name
    from {{ left_db }}.information_schema.tables l
    join {{ right_db }}.information_schema.tables r
      on l.table_name = r.table_name
    where l.table_schema = upper('{{ left_schema }}')
      and r.table_schema = upper('{{ right_schema }}')
      and l.table_type = 'BASE TABLE'
      and r.table_type = 'BASE TABLE'
    order by 1
  {% endset %}

  {% set skip = exclude | map('upper') | list %}
  {% set mismatches = [] %}

  {% set tables = run_query(common_tables_sql).rows | map(attribute=0) | reject('in', skip) | list %}
  {#- A mistyped schema shares no tables, which must not read as "they agree". -#}
  {% if not tables %}
    {% do exceptions.raise_compiler_error(
      'no tables in common between ' ~ left_db ~ '.' ~ left_schema ~ ' and ' ~ right_db ~ '.' ~ right_schema) %}
  {% endif %}

  {% for t in tables %}
    {% set l_n = run_query('select count(*) from ' ~ left_db ~ '.' ~ left_schema ~ '.' ~ t).rows[0][0] %}
    {% set r_n = run_query('select count(*) from ' ~ right_db ~ '.' ~ right_schema ~ '.' ~ t).rows[0][0] %}
    {% if l_n != r_n %}{% do mismatches.append(t) %}{% endif %}
    {{ log(('OK        ' if l_n == r_n else 'MISMATCH  ') ~ t ~ '  left=' ~ l_n ~ '  right=' ~ r_n, info=true) }}
  {% endfor %}

  {% if mismatches | length > 0 and fail_on_mismatch %}
    {% do exceptions.raise_compiler_error(mismatches | length ~ ' table(s) differ: ' ~ mismatches | join(', ')) %}
  {% endif %}
{% endmacro %}
