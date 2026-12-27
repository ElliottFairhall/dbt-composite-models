{#-
  Run audit: one row per scd2 model per run, in a central observability location.

    vars (dbt_project.yml):  scd2_audit_database  (default ADMIN_DB)
                             scd2_audit_schema    (default OBSERVABILITY)
                             scd2_audit_table     (default SCD2_RUN_LOG)
                             scd2_audit_enabled   (default true)

  The schema and table are created only when the table is missing. Where they are pre-created (by dbt_composite/deploy/bootstrap.sql) the dbt role needs no CREATE privilege on the audit database.
-#}
{% macro scd2_audit_relation() %}
  {{- return(api.Relation.create(
        database=var('scd2_audit_database', target.database),
        schema=var('scd2_audit_schema', 'OBSERVABILITY'),
        identifier=var('scd2_audit_table', 'SCD2_RUN_LOG'))) -}}
{% endmacro %}

{% macro scd2_table_exists_sql(rel) %}{{ return(adapter.dispatch('scd2_table_exists_sql')(rel)) }}{% endmacro %}

{% macro default__scd2_table_exists_sql(rel) %}
  {{- return("select count(*) from " ~ rel.database ~ ".information_schema.tables where lower(table_schema) = lower('"
             ~ rel.schema ~ "') and lower(table_name) = lower('" ~ rel.identifier ~ "')") -}}
{% endmacro %}

{% macro duckdb__scd2_table_exists_sql(rel) %}
  {{- return("select count(*) from information_schema.tables where lower(table_catalog) = lower('" ~ rel.database
             ~ "') and lower(table_schema) = lower('" ~ rel.schema ~ "') and lower(table_name) = lower('"
             ~ rel.identifier ~ "')") -}}
{% endmacro %}

{% macro scd2_schema_exists_sql(rel) %}{{ return(adapter.dispatch('scd2_schema_exists_sql')(rel)) }}{% endmacro %}

{% macro default__scd2_schema_exists_sql(rel) %}
  {{- return("select count(*) from " ~ rel.database ~ ".information_schema.schemata where lower(schema_name) = lower('"
             ~ rel.schema ~ "')") -}}
{% endmacro %}

{% macro duckdb__scd2_schema_exists_sql(rel) %}
  {{- return("select count(*) from information_schema.schemata where lower(catalog_name) = lower('" ~ rel.database
             ~ "') and lower(schema_name) = lower('" ~ rel.schema ~ "')") -}}
{% endmacro %}

{% macro scd2_ensure_table(rel, columns) %}
  {#- not adapter.get_relation: it opens a transaction, so a row written by on-run-end would roll back -#}
  {%- if execute and run_query(scd2_table_exists_sql(rel)).rows[0][0] | int == 0 -%}
    {#- only when missing: Snowflake wants CREATE SCHEMA even for IF NOT EXISTS -#}
    {%- if run_query(scd2_schema_exists_sql(rel)).rows[0][0] | int == 0 -%}
      {% do run_query('create schema if not exists ' ~ rel.database ~ '.' ~ rel.schema) %}
    {%- endif -%}
    {% do run_query('create table if not exists ' ~ rel ~ ' (' ~ columns ~ ')') %}
  {%- endif -%}
{% endmacro %}

{% macro scd2_ensure_audit_table() %}
  {{ scd2_ensure_table(scd2_audit_relation(),
    'run_ts timestamp, invocation_id varchar, model varchar, target_relation varchar, status varchar,'
    ~ ' history_mode varchar, stage_rows bigint, new_rows bigint, changed_rows bigint, unchanged_rows bigint,'
    ~ ' deleted_rows bigint, stale_rows bigint, type1_updates bigint, duplicates_collapsed bigint,'
    ~ ' ambiguous_keys bigint, message varchar') }}
{% endmacro %}

{% macro scd2_ensure_lock_table() %}
  {{ scd2_ensure_table(scd2_lock_relation(), 'model varchar, invocation_id varchar, acquired_at timestamp') }}
{% endmacro %}

{# fields: dict with the column names above (missing numeric fields default to 0) #}
{% macro scd2_audit_write(fields) %}
  {%- if var('scd2_audit_enabled', true) -%}
    {%- set rel = scd2_audit_relation() -%}
    {{ scd2_ensure_audit_table() }}
    {%- set msg = (fields.get('message', '') or '') | string | replace("'", "''") -%}
    {%- set nums = ['stage_rows', 'new_rows', 'changed_rows', 'unchanged_rows', 'deleted_rows', 'stale_rows',
                    'type1_updates', 'duplicates_collapsed', 'ambiguous_keys'] -%}
    {%- set vals = [] -%}
    {%- for n in nums -%}{%- do vals.append((fields.get(n, 0) or 0) | string) -%}{%- endfor -%}
    {% do run_query(
      'insert into ' ~ rel ~ ' select cast(' ~ dbt.current_timestamp() ~ " as timestamp), '" ~ invocation_id ~ "', '"
      ~ fields.get('model', '') ~ "', '" ~ fields.get('target_relation', '') ~ "', '" ~ fields.get('status', '') ~ "', '"
      ~ fields.get('history_mode', '') ~ "', "
      ~ (vals | join(', ')) ~ ", '" ~ msg[:2000] ~ "'") %}
  {%- endif -%}
{% endmacro %}

{# on-run-end: record a failure row for every scd2 model that errored (the materialization cannot log its own failure) #}
{% macro scd2_audit_failures(results) %}
  {%- for r in results if r.status == 'error' and r.node.config.materialized == 'scd2' -%}
    {{ scd2_audit_write({
        'model': r.node.name, 'target_relation': r.node.relation_name or r.node.name, 'status': 'error',
        'history_mode': scd2_node_setting(r.node, 'history_mode', ''), 'message': r.message}) }}
    {%- if scd2_node_setting(r.node, 'lock', var('scd2_lock', false)) -%}
      {{ scd2_ensure_lock_table() }}
      {{ scd2_lock_release(scd2_lock_key(r.node.name)) }}
    {%- endif -%}
  {%- endfor -%}
{% endmacro %}

{#- Scratch table names end in the invocation id (first 8 characters), so by default a run only drops its OWN leftovers
    and can never touch a concurrent run's tables. Sweep older orphans by hand:
      dbt run-operation scd2_cleanup_stages --args '{all: true}'
-#}
{% macro scd2_cleanup_stages(results=[], all=false) %}
  {%- set schemas = [] -%}
  {%- for r in results if r.node.resource_type == 'model' and r.node.config.materialized == 'scd2' -%}
    {%- do schemas.append([r.node.database, r.node.schema]) -%}
  {%- endfor -%}
  {%- if all and execute -%}
    {%- for n in graph.nodes.values() if n.resource_type == 'model' and n.config.materialized == 'scd2' -%}
      {%- do schemas.append([n.database, n.schema]) -%}
    {%- endfor -%}
  {%- endif -%}
  {%- set seen = [] -%}
  {%- for ds in schemas if ds not in seen -%}
    {%- do seen.append(ds) -%}
    {%- for row in run_query(scd2_list_scratch_sql(ds[0], ds[1])).rows -%}
      {#- dbt 1.x names a scratch table <model>__scd2_stage_<run>; dbt v2's make_temp_relation adds a random
          suffix after it, so match the prefix and the run id, not the end of the name. -#}
      {%- set name = row[0] | lower -%}
      {%- set rid = invocation_id[:8] -%}
      {%- if all or ('__scd2_stage_' ~ rid) in name or ('__scd2_rewrite_' ~ rid) in name -%}
        {%- do run_query('drop table if exists ' ~ ds[0] ~ '.' ~ ds[1] ~ '.' ~ adapter.quote(row[0])) -%}
        {{ log('[scd2] dropped leftover scratch table ' ~ ds[1] ~ '.' ~ row[0], info=True) }}
      {%- endif -%}
    {%- endfor -%}
  {%- endfor -%}
{% endmacro %}

{#- Claim-and-verify lock: every run inserts a claim row, then reads all claims for the model; the oldest claim
    (ties broken by invocation id) holds the lock, any other run removes its claim and fails. Claims older than
    lock_timeout_minutes (default 120) are treated as abandoned. -#}
{% macro scd2_lock_relation() %}
  {{- return(api.Relation.create(
        database=var('scd2_audit_database', target.database),
        schema=var('scd2_audit_schema', 'OBSERVABILITY'),
        identifier=var('scd2_lock_table', 'SCD2_LOCK'))) -}}
{% endmacro %}

{#- Environments share one lock table, so their claims on a model of the same name must not collide. -#}
{% macro scd2_lock_key(model_name) %}
  {{- return((target.database | lower ~ '.' ~ model_name) if var('scd2_lock_by_database', false) else model_name) -}}
{% endmacro %}

{% macro scd2_lock_acquire(model_name) %}
  {%- set rel = scd2_lock_relation() -%}
  {%- set minutes = scd2_setting('lock_timeout_minutes', 120) | int -%}
  {{ scd2_ensure_lock_table() }}
  {% do scd2_dml("delete from " ~ rel ~ " where model = '" ~ model_name ~ "' and acquired_at < cast(" ~ dbt.current_timestamp() ~ " as timestamp) - interval '" ~ minutes ~ " minutes'") %}
  {% do scd2_dml("insert into " ~ rel ~ " select '" ~ model_name ~ "', '" ~ invocation_id ~ "', cast(" ~ dbt.current_timestamp() ~ " as timestamp)") %}
  {% do adapter.commit() %}
  {%- set holder = run_query("select invocation_id, acquired_at from " ~ rel ~ " where model = '" ~ model_name ~ "' order by acquired_at, invocation_id limit 1").rows[0] -%}
  {%- if holder[0] != invocation_id -%}
    {% do scd2_dml("delete from " ~ rel ~ " where model = '" ~ model_name ~ "' and invocation_id = '" ~ invocation_id ~ "'") %}
    {% do adapter.commit() %}
    {{ scd2_fail(model_name ~ ' is locked by run ' ~ holder[0] ~ ' since ' ~ holder[1] ~ ' (claims expire after ' ~ minutes ~ ' minutes)') }}
  {%- endif -%}
{% endmacro %}

{% macro scd2_lock_release(model_name=none) %}
  {%- set rel = scd2_lock_relation() -%}
  {% do scd2_dml("delete from " ~ rel ~ " where invocation_id = '" ~ invocation_id ~ "'" ~ ((" and model = '" ~ model_name ~ "'") if model_name else '')) %}
  {% do adapter.commit() %}
{% endmacro %}

{% macro scd2_list_scratch_sql(database, schema) %}{{ return(adapter.dispatch('scd2_list_scratch_sql')(database, schema)) }}{% endmacro %}

{% macro default__scd2_list_scratch_sql(database, schema) %}
  {{- return("select table_name from " ~ database ~ ".information_schema.tables where lower(table_schema) = lower('" ~ schema
             ~ "') and lower(table_name) like '%!_!_scd2!_%' escape '!'") -}}
{% endmacro %}

{% macro duckdb__scd2_list_scratch_sql(database, schema) %}
  {{- return("select table_name from information_schema.tables where lower(table_catalog) = lower('" ~ database
             ~ "') and lower(table_schema) = lower('" ~ schema ~ "') and lower(table_name) like '%!_!_scd2!_%' escape '!'") -}}
{% endmacro %}
