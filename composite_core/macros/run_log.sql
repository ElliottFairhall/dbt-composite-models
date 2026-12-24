{#- on-run-end hook: append this invocation's results to dbt_run_log, one row per model, seed, snapshot and test.
    Skipped until dbt_run_log exists (build it once with `dbt run --select dbt_run_log`), and for run-operations. -#}
{% macro log_run_results(results) %}
  {%- if not execute or flags.WHICH == 'run-operation' or results | length == 0 -%}{{ return('') }}{%- endif -%}
  {%- set target_table = adapter.get_relation(database=target.database, schema=ops_schema(), identifier='dbt_run_log') -%}
  {%- if target_table is none -%}{{ return('') }}{%- endif -%}
  {%- set rows = [] -%}
  {%- for r in results if r.node.resource_type in ['model', 'seed', 'snapshot', 'test'] and r.node.name != 'dbt_run_log' -%}
    {%- set stamps = r.timing | selectattr('name', 'equalto', 'execute') | list -%}
    {%- set started = stamps[0].started_at if stamps else none -%}
    {%- set finished = stamps[0].completed_at if stamps else none -%}
    {%- set affected = r.adapter_response.get('rows_affected') if r.adapter_response else none -%}
    {%- set text = ((r.message or '') | string | replace("'", "''") | replace('\n', ' '))[:400] -%}
    {%- do rows.append(
        "select '" ~ invocation_id ~ "', '" ~ r.node.unique_id ~ "', '" ~ r.node.name ~ "', '" ~ r.node.resource_type
        ~ "', '" ~ (r.status | string | lower) ~ "', "
        ~ (("cast('" ~ started.strftime('%Y-%m-%d %H:%M:%S.%f') ~ "' as timestamp)") if started else 'cast(null as timestamp)') ~ ", "
        ~ (("cast('" ~ finished.strftime('%Y-%m-%d %H:%M:%S.%f') ~ "' as timestamp)") if finished else 'cast(null as timestamp)') ~ ", "
        ~ (r.execution_time | round(3) | string) ~ ", "
        ~ ((affected | int | string) if affected is number and affected >= 0 else 'cast(null as bigint)') ~ ", '"
        ~ text ~ "', '" ~ var('trigger_type', 'manual') ~ "', '" ~ target.name ~ "'") -%}
  {%- endfor -%}
  {%- if rows | length == 0 -%}{{ return('') }}{%- endif -%}
  {#- Written and committed here, not returned for the hook to run: a run of tests only opens no transaction of its
      own, and every project writes to this one table. -#}
  {%- set insert_sql -%}
  insert into {{ target_table }} (
      invocation_id, node_id, node_name, resource_type, status, started_at, completed_at, execution_seconds,
      rows_affected, message, trigger_type, target_name
  )
  {{ rows | join('\nunion all\n') }}
  {%- endset -%}
  {%- do run_query(insert_sql) -%}
  {%- do adapter.commit() -%}
  {{ return('') }}
{% endmacro %}
