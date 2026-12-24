{#-
  scd2 materialization: builds and maintains a Type 2 history table from a deduplicated, cleaned stage.

  The model SQL must return: business columns, row_key, hash_diff, _scd2_valid_from,
  and (optionally) _scd2_dup_rows / _scd2_conflict counters; in history_mode=rebuild also _scd2_valid_to
  (see scd2_stg).

  Config (own config, or inherited from the upstream STG model):
    history_mode                 latest (default) | rebuild
                                 latest  = one new version per key per run (incremental)
                                 rebuild = the stage holds EVERY version; keys whose history differs are rewritten
                                           (repairs late/stale rows and intermediate versions lost within a load)
    type1_cols                   columns overwritten in place on all versions of a key (not versioned)
    type1_change_log             write old/new values of type 1 overwrites to <model>_type1_log
    delete_handling              ignore (default) | close   close = rows absent from the stage are closed (full snapshots only)
    max_delete_pct               default 50    refuse to close more than this % of current rows in one run
    allow_empty_stage            default false refuse delete_handling=close against an empty stage
    fail_on_ambiguous_duplicates default false fail when duplicates disagree on the winning timestamp
    protect_history              default true  refuse --full-refresh on an existing history table
    allow_history_loss           default false rebuild may not drop versions older than the stage's earliest version
    allow_type_drift             default false fail when a column's data type differs from the target
    initial_valid_from           optional timestamp literal: valid_from of the FIRST load's rows (e.g. 1900-01-01), so
                                 as-of joins before the first load resolve to the initial version (latest mode only)
    lock                         default false (or var scd2_lock) take a claim-and-verify lock row so overlapping runs of
                                 the same model fail fast instead of queueing; lock_timeout_minutes default 120

  Concurrency: all DDL and reads happen first; the history changes then run as ONE atomic unit (scd2_apply_atomic, so a
  failure rolls back cleanly and concurrent runs queue on Snowflake's table lock), ending with a check that no key has
  two current rows. This holds on dbt 1.x and on dbt v2, which commits after every statement.

  Changing which columns are tracked (type1_cols, exclude_cols, tracked_cols) on a table that holds history does not
  add versions: in latest mode, a current row whose tracked values all match has its hash refreshed.

  Each run: (1) closes current rows whose content changed, (2) optionally closes deleted rows,
  (3) inserts new versions, (4) applies type 1 overwrites. A failed run is self-healing: the next run
  re-inserts any missing version. Every run writes a row to the audit table (see audit.sql).
-#}

{# Scratch tables are TEMPORARY on Snowflake (session scoped, gone on failure); DuckDB keeps ordinary tables
   because temp tables live in a different schema there, and the on-run-end cleanup drops them. #}
{% macro scd2_scratch_is_temporary() %}{{ return(adapter.dispatch('scd2_scratch_is_temporary')()) }}{% endmacro %}
{% macro default__scd2_scratch_is_temporary() %}{{ return(true) }}{% endmacro %}
{% macro duckdb__scd2_scratch_is_temporary() %}{{ return(false) }}{% endmacro %}

{# One DML statement through dbt's statement(), which opens a transaction if none is open. #}
{% macro scd2_dml(sql) %}
  {% call statement('scd2_dml') %}{{ sql }}{% endcall %}
{% endmacro %}

{#- dbt v2 (the Fusion engine) issues no BEGIN/COMMIT and commits after every statement, so dbt's own transaction
    cannot make several writes atomic there, so the unit brings its own BEGIN/COMMIT. On dbt 1.x other adapters run it
    inside the transaction dbt has already opened (not Snowflake, see below). -#}
{% macro scd2_engine_commits_each_statement() %}
  {{ return((dbt_version.split('.')[0] | int) >= 2) }}
{% endmacro %}

{#- Runs the statements and then check_sql (a count; > 0 fails) as ONE submission: either every statement takes
    effect or none does. message is the error raised when the check fails; name is the dbt statement name (a
    materialization passes 'main', which dbt 1.x requires every materialization to run). -#}
{% macro scd2_apply_atomic(statements, check_sql, message, name='scd2_write') %}
  {{ return(adapter.dispatch('scd2_apply_atomic')(statements, check_sql, message, name)) }}
{% endmacro %}

{#- Snowflake: one anonymous Snowflake Scripting block, so the writes and the check are a single statement. It opens
    its own transaction on every dbt version: dbt-snowflake's begin and commit do nothing. -#}
{% macro default__scd2_apply_atomic(statements, check_sql, message, name) %}
  {% call statement(name, auto_begin=False) %}
execute immediate $$
declare
  scd2_integrity exception (-20001, '{{ message | replace("'", "''") }}');
  bad integer;
begin
  begin transaction;
  {% for stmt in statements %}{{ stmt }};
  {% endfor %}
  bad := ({{ check_sql }});
  if (bad > 0) then
    raise scd2_integrity;
  end if;
  commit;
exception
  when other then
    rollback;
    raise;
end;
$$
  {% endcall %}
{% endmacro %}

{#- DuckDB: a multi-statement batch; error() aborts the transaction, so nothing after it (the commit) runs. -#}
{% macro duckdb__scd2_apply_atomic(statements, check_sql, message, name) %}
  {%- set own_tx = scd2_engine_commits_each_statement() -%}
  {% call statement(name, auto_begin=not own_tx) %}
{% if own_tx %}begin transaction;{% endif %}
{% for stmt in statements %}{{ stmt }};
{% endfor %}
select case when ({{ check_sql }}) > 0 then error('{{ message | replace("'", "''") }}') end;
{% if own_tx %}commit;{% endif %}
  {% endcall %}
{% endmacro %}

{% materialization scd2, default %}

  {%- set target = this.incorporate(type='table') -%}
  {%- set existing = load_cached_relation(this) -%}
  {%- set tn = target.identifier -%}
  {%- set delete_handling = scd2_setting('delete_handling', 'ignore') -%}
  {%- set max_delete_pct = scd2_setting('max_delete_pct', 50) -%}
  {%- set allow_empty_stage = scd2_setting('allow_empty_stage', false) -%}
  {%- set fail_on_ambiguous = scd2_setting('fail_on_ambiguous_duplicates', false) -%}
  {%- set protect_history = scd2_setting('protect_history', true) -%}
  {%- set allow_history_loss = scd2_setting('allow_history_loss', false) -%}
  {%- set allow_type_drift = scd2_setting('allow_type_drift', false) -%}
  {%- set history_mode = scd2_cfg('history_mode', 'latest') -%}
  {%- set rebuild = (history_mode == 'rebuild') -%}
  {%- set type1_cfg = scd2_cfg('type1_cols', []) | list | map('lower') | list -%}
  {%- set type1_log = scd2_cfg('type1_change_log', false) -%}
  {%- set far_future = "cast('9999-12-31 00:00:00' as timestamp)" -%}
  {%- set run_ts = "cast(" ~ dbt.current_timestamp() ~ " as timestamp)" -%}
  {%- set rid = invocation_id[:8] -%}
  {%- set stage = make_temp_relation(target, '__scd2_stage_' ~ rid) -%}
  {%- set rewrite = make_temp_relation(target, '__scd2_rewrite_' ~ rid) -%}
  {%- set use_lock = scd2_setting('lock', var('scd2_lock', false)) -%}
  {%- set initial_vf = scd2_setting('initial_valid_from', none) -%}
  {%- set initial_vf_expr = ("cast('" ~ initial_vf ~ "' as timestamp)") if initial_vf else '_scd2_valid_from' -%}
  {%- set tmp = scd2_scratch_is_temporary() -%}
  {%- set s = {'stage_rows': 0, 'new_rows': 0, 'changed_rows': 0, 'unchanged_rows': 0, 'deleted_rows': 0,
               'stale_rows': 0, 'rehashed_rows': 0, 'type1_updates': 0, 'duplicates_collapsed': 0, 'ambiguous_keys': 0,
               'message': ''} -%}

  {%- if delete_handling not in ['ignore', 'close'] -%}
    {{ scd2_fail('delete_handling must be ignore or close, got ' ~ delete_handling) }}
  {%- endif -%}

  {%- if rebuild and initial_vf -%}
    {{ scd2_fail('initial_valid_from is only supported with history_mode=latest') }}
  {%- endif -%}

  {{ run_hooks(pre_hooks, inside_transaction=False) }}
  {%- if use_lock -%}{{ scd2_lock_acquire(scd2_lock_key(model.name)) }}{%- endif -%}
  {{ run_hooks(pre_hooks, inside_transaction=True) }}

  {#- 1. materialise the stage once so every later step sees the same snapshot -#}
  {% do adapter.drop_relation(stage) %}
  {% do adapter.drop_relation(rewrite) %}
  {% call statement('create_stage') %}
    {{ create_table_as(tmp, stage, sql) }}
  {% endcall %}

  {%- set stage_cols = adapter.get_columns_in_relation(stage) -%}
  {%- set stage_lower = stage_cols | map(attribute='name') | map('lower') | list -%}
  {%- for required in ['row_key', 'hash_diff', '_scd2_valid_from'] + (['_scd2_valid_to'] if rebuild else []) if required not in stage_lower -%}
    {{ scd2_fail('model SQL must return a ' ~ required ~ ' column (use scd2_stg' ~ (' with history_mode=rebuild' if rebuild else '') ~ ')') }}
  {%- endfor -%}

  {#- business columns = everything except internal _scd2_ counters -#}
  {%- set data_cols = [] -%}
  {%- for c in stage_cols if not c.name.lower().startswith('_scd2_') -%}{%- do data_cols.append(c) -%}{%- endfor -%}
  {%- set quoted_cols = [] -%}
  {%- set quoted_s_cols = [] -%}
  {%- set type1_cols = [] -%}
  {%- for c in data_cols -%}
    {%- do quoted_cols.append(adapter.quote(c.name)) -%}
    {%- do quoted_s_cols.append('s.' ~ adapter.quote(c.name)) -%}
    {%- if c.name | lower in type1_cfg -%}{%- do type1_cols.append(c.name) -%}{%- endif -%}
  {%- endfor -%}
  {%- set col_list = quoted_cols | join(', ') -%}
  {%- set s_col_list = quoted_s_cols | join(', ') -%}
  {%- set has_counters = '_scd2_dup_rows' in stage_lower and '_scd2_conflict' in stage_lower -%}
  {%- set vt_expr = '_scd2_valid_to' if rebuild else far_future -%}
  {%- set vt_expr_s = 's._scd2_valid_to' if rebuild else far_future -%}
  {%- set cur_expr = ('(_scd2_valid_to = ' ~ far_future ~ ')') if rebuild else 'true' -%}
  {%- set cur_expr_s = ('(s._scd2_valid_to = ' ~ far_future ~ ')') if rebuild else 'true' -%}

  {#- data-quality counters of the stage, common to both modes -#}
  {%- if has_counters -%}
    {%- set cr = run_query('select count(*), coalesce(sum(_scd2_dup_rows - 1), 0), coalesce(sum(case when _scd2_conflict then 1 else 0 end), 0) from ' ~ stage).rows[0] -%}
    {%- do s.update({'stage_rows': cr[0] | int, 'duplicates_collapsed': cr[1] | int, 'ambiguous_keys': cr[2] | int}) -%}
  {%- else -%}
    {%- do s.update({'stage_rows': run_query('select count(*) from ' ~ stage).rows[0][0] | int}) -%}
  {%- endif -%}
  {%- if s.ambiguous_keys > 0 and fail_on_ambiguous -%}
    {{ scd2_fail(s.ambiguous_keys ~ ' key(s) have duplicates that disagree on the winning timestamp') }}
  {%- endif -%}

  {% if existing is none or existing.is_view %}

    {% if existing is not none %}{% do adapter.drop_relation(existing) %}{% endif %}
    {% call statement('main') %}
      create table {{ target }} as
      select {{ col_list }},
             {{ initial_vf_expr }} as valid_from,
             {{ vt_expr }} as valid_to,
             {{ cur_expr }} as is_current
      from {{ stage }}
    {% endcall %}
    {%- do s.update({'new_rows': s.stage_rows, 'message': 'initial load'}) -%}
    {{ log('[scd2] ' ~ target ~ ': initial load, ' ~ s.stage_rows ~ ' row(s)', info=True) }}

  {% else %}

    {% if should_full_refresh() and protect_history %}
      {{ scd2_fail(target ~ ' holds history; --full-refresh would destroy it. Set protect_history=false to allow.') }}
    {% endif %}
    {% if should_full_refresh() %}
      {% do adapter.drop_relation(existing) %}
      {% call statement('main') %}
        create table {{ target }} as
        select {{ col_list }}, {{ initial_vf_expr }} as valid_from, {{ vt_expr }} as valid_to, {{ cur_expr }} as is_current
        from {{ stage }}
      {% endcall %}
      {%- do s.update({'new_rows': s.stage_rows, 'message': 'full refresh'}) -%}
    {% else %}

      {#- 2. schema drift: append new columns, fail on type changes, tolerate dropped columns -#}
      {%- set target_cols = adapter.get_columns_in_relation(target) -%}
      {%- set target_types = {} -%}
      {%- for tc in target_cols -%}{%- do target_types.update({tc.name | lower: tc.data_type | lower}) -%}{%- endfor -%}
      {%- for req in ['valid_from', 'valid_to', 'is_current', 'row_key', 'hash_diff'] if req not in target_types -%}
        {{ scd2_fail(target ~ ' is missing required column ' ~ req) }}
      {%- endfor -%}
      {%- for c in data_cols -%}
        {%- if c.name | lower not in target_types -%}
          {% do run_query('alter table ' ~ target ~ ' add column ' ~ adapter.quote(c.name) ~ ' ' ~ c.data_type) %}
          {{ log('[scd2] ' ~ target ~ ': added column ' ~ c.name ~ ' ' ~ c.data_type, info=True) }}
        {%- elif target_types[c.name | lower] != c.data_type | lower and not allow_type_drift -%}
          {{ scd2_fail('column ' ~ c.name ~ ' changed type ' ~ target_types[c.name | lower] ~ ' -> ' ~ c.data_type | lower ~ ' (set allow_type_drift=true to accept)') }}
        {%- endif -%}
      {%- endfor -%}

      {#- The tracked columns, to tell a changed record from a changed hash definition (a column moved to type1_cols,
          exclude_cols or tracked_cols): where every one of them is the same, the version is the same -#}
      {%- set not_tracked = ['row_key', 'hash_diff'] + type1_cfg -%}
      {%- for k in (scd2_cfg('key_columns', []) | list) + (scd2_cfg('exclude_cols', []) | list) -%}
        {%- do not_tracked.append(k | lower) -%}
      {%- endfor -%}
      {%- if scd2_cfg('load_ts_column', none) -%}{%- do not_tracked.append(scd2_cfg('load_ts_column') | lower) -%}{%- endif -%}
      {%- set only_tracked = scd2_cfg('tracked_cols', []) | list | map('lower') | list -%}
      {%- set same_t = ['true'] -%}
      {%- set same_tn = ['true'] -%}
      {%- for c in data_cols if c.name | lower not in not_tracked and (not only_tracked or c.name | lower in only_tracked) -%}
        {%- do same_t.append('t.' ~ adapter.quote(c.name) ~ ' is not distinct from s.' ~ adapter.quote(c.name)) -%}
        {%- do same_tn.append(tn ~ '.' ~ adapter.quote(c.name) ~ ' is not distinct from s.' ~ adapter.quote(c.name)) -%}
      {%- endfor -%}
      {%- set same_t = '(' ~ (same_t | join(' and ')) ~ ')' -%}
      {%- set same_tn = '(' ~ (same_tn | join(' and ')) ~ ')' -%}

      {#- 3. classify the stage against the target -#}
      {%- if not rebuild -%}
        {% set stats_sql %}
          select
            sum(case when t.row_key is null then 1 else 0 end) as new_rows,
            sum(case when t.row_key is not null and t.hash_diff <> s.hash_diff and not {{ same_t }}
                      and s._scd2_valid_from > t.valid_from then 1 else 0 end) as changed_rows,
            sum(case when t.row_key is not null and t.hash_diff <> s.hash_diff and not {{ same_t }}
                      and s._scd2_valid_from <= t.valid_from then 1 else 0 end) as stale_rows,
            sum(case when t.row_key is not null and (t.hash_diff = s.hash_diff or {{ same_t }}) then 1 else 0 end)
              as unchanged_rows,
            sum(case when t.row_key is not null and t.hash_diff <> s.hash_diff and {{ same_t }} then 1 else 0 end)
              as rehashed_rows
          from {{ stage }} as s
          left join {{ target }} as t on t.row_key = s.row_key and t.is_current
        {% endset %}
        {%- set st = run_query(stats_sql).rows[0] -%}
        {%- do s.update({'new_rows': (st[0] or 0) | int, 'changed_rows': (st[1] or 0) | int,
                         'stale_rows': (st[2] or 0) | int, 'unchanged_rows': (st[3] or 0) | int,
                         'rehashed_rows': (st[4] or 0) | int}) -%}
      {%- else -%}
        {#- keys whose stored history differs from the stage's full history (either direction) -#}
        {% call statement('create_rewrite') %}
          {{ create_table_as(tmp, rewrite, "
            select distinct row_key from (
              (select row_key, hash_diff, valid_from, valid_to from " ~ target ~ "
                 where row_key in (select row_key from " ~ stage ~ ")
               except
               select row_key, hash_diff, _scd2_valid_from, _scd2_valid_to from " ~ stage ~ ")
              union all
              (select row_key, hash_diff, _scd2_valid_from, _scd2_valid_to from " ~ stage ~ "
               except
               select row_key, hash_diff, valid_from, valid_to from " ~ target ~ ")
            ) d") }}
        {% endcall %}
        {%- set rb = run_query(
            'select count(*), coalesce(sum(case when exists (select 1 from ' ~ target ~ ' t where t.row_key = r.row_key) then 0 else 1 end), 0) from ' ~ rewrite ~ ' r').rows[0] -%}
        {%- set stage_keys = run_query('select count(distinct row_key) from ' ~ stage).rows[0][0] | int -%}
        {%- do s.update({'new_rows': rb[1] | int, 'changed_rows': (rb[0] | int) - (rb[1] | int),
                         'unchanged_rows': stage_keys - (rb[0] | int)}) -%}
        {#- refuse to rewrite history that is older than anything the stage still holds -#}
        {%- set loss = run_query(
            'select count(*) from (select row_key, min(valid_from) as mf from ' ~ target
            ~ ' where row_key in (select row_key from ' ~ rewrite ~ ') group by row_key) t'
            ~ ' join (select row_key, min(_scd2_valid_from) as mf from ' ~ stage ~ ' group by row_key) n on n.row_key = t.row_key'
            ~ ' where t.mf < n.mf').rows[0][0] | int -%}
        {%- if loss > 0 and not allow_history_loss -%}
          {{ scd2_fail('rebuild would drop history older than the stage for ' ~ loss ~ ' key(s) (the source no longer holds it); set allow_history_loss=true to accept') }}
        {%- endif -%}
      {%- endif -%}

      {%- if delete_handling == 'close' -%}
        {%- set del_sql -%}
          select
            sum(case when not exists (select 1 from {{ stage }} as s where s.row_key = t.row_key) then 1 else 0 end),
            count(*)
          from {{ target }} as t
          where t.is_current
        {%- endset -%}
        {%- set dr = run_query(del_sql).rows[0] -%}
        {%- do s.update({'deleted_rows': (dr[0] or 0) | int}) -%}
        {%- set current_rows = (dr[1] or 0) | int -%}
        {%- if s.stage_rows == 0 and not allow_empty_stage -%}
          {{ scd2_fail('stage is empty and delete_handling=close would close every current row; set allow_empty_stage=true if intended') }}
        {%- endif -%}
        {%- if current_rows > 0 and (s.deleted_rows * 100.0 / current_rows) > max_delete_pct -%}
          {{ scd2_fail('refusing to close ' ~ s.deleted_rows ~ ' of ' ~ current_rows ~ ' current rows (max_delete_pct=' ~ max_delete_pct ~ ')') }}
        {%- endif -%}
      {%- endif -%}

      {#- DDL for the type 1 change log must precede the transaction (Snowflake DDL commits implicitly) -#}
      {%- if type1_cols | length > 0 and type1_log -%}
        {%- set log_rel = target.incorporate(path={'identifier': tn ~ '_type1_log'}) -%}
        {{ scd2_ensure_table(log_rel, 'row_key varchar, column_name varchar, old_value varchar,'
            ~ ' new_value varchar, changed_at timestamp, invocation_id varchar') }}
      {%- endif -%}

      {#- commit point: everything above was DDL and reads; everything below is one atomic unit -#}
      {% do adapter.commit() %}

      {#- 4. collect the history writes; scd2_apply_atomic runs them as ONE unit with the integrity check -#}
      {%- set writes = [] -%}
      {%- if rebuild -%}
        {%- do writes.append('delete from ' ~ target ~ ' where row_key in (select row_key from ' ~ rewrite ~ ')') -%}
        {%- do writes.append('insert into ' ~ target ~ ' (' ~ col_list ~ ', valid_from, valid_to, is_current)'
            ~ ' select ' ~ s_col_list ~ ', s._scd2_valid_from, ' ~ vt_expr_s ~ ', ' ~ cur_expr_s
            ~ ' from ' ~ stage ~ ' as s where s.row_key in (select row_key from ' ~ rewrite ~ ')') -%}
      {%- else -%}
        {#- first bring stored hashes up to the current definition, so the writes below see no change in them -#}
        {%- if s.rehashed_rows > 0 -%}
          {%- do writes.append('update ' ~ target ~ ' set hash_diff = s.hash_diff from ' ~ stage ~ ' as s'
              ~ ' where ' ~ tn ~ '.row_key = s.row_key and ' ~ tn ~ '.is_current'
              ~ ' and ' ~ tn ~ '.hash_diff <> s.hash_diff and ' ~ same_tn) -%}
        {%- endif -%}
        {#- close changed versions -#}
        {%- do writes.append('update ' ~ target ~ ' set valid_to = s._scd2_valid_from, is_current = false from ' ~ stage ~ ' as s'
            ~ ' where ' ~ tn ~ '.row_key = s.row_key and ' ~ tn ~ '.is_current'
            ~ ' and ' ~ tn ~ '.hash_diff <> s.hash_diff and s._scd2_valid_from > ' ~ tn ~ '.valid_from') -%}
      {%- endif -%}

      {#- close rows that disappeared from a full-snapshot stage -#}
      {%- if delete_handling == 'close' and s.deleted_rows > 0 -%}
        {%- do writes.append('update ' ~ target ~ ' set valid_to = ' ~ run_ts ~ ', is_current = false'
            ~ ' where is_current and not exists (select 1 from ' ~ stage ~ ' as s where s.row_key = ' ~ tn ~ '.row_key)') -%}
      {%- endif -%}

      {%- if not rebuild -%}
        {#- insert new keys and the new version of closed keys -#}
        {%- do writes.append('insert into ' ~ target ~ ' (' ~ col_list ~ ', valid_from, valid_to, is_current)'
            ~ ' select ' ~ s_col_list ~ ', s._scd2_valid_from, ' ~ far_future ~ ', true'
            ~ ' from ' ~ stage ~ ' as s where not exists ('
            ~ 'select 1 from ' ~ target ~ ' as t where t.row_key = s.row_key and t.is_current)') -%}
      {%- endif -%}

      {#- 5. type 1 columns: overwrite in place on every version of the key, ignoring stale stage rows -#}
      {%- if type1_cols | length > 0 -%}
        {%- set latest = [] -%}
        {%- for c in type1_cols -%}{%- do latest.append('any_value(' ~ adapter.quote(c) ~ ') as ' ~ adapter.quote(c)) -%}{%- endfor -%}
        {%- set differs = [] -%}
        {%- for c in type1_cols -%}{%- do differs.append(tn ~ '.' ~ adapter.quote(c) ~ ' is distinct from u.' ~ adapter.quote(c)) -%}{%- endfor -%}
        {%- set differs_t = [] -%}
        {%- for c in type1_cols -%}{%- do differs_t.append('t.' ~ adapter.quote(c) ~ ' is distinct from u.' ~ adapter.quote(c)) -%}{%- endfor -%}
        {%- set upd_src = '(select row_key, max(_scd2_valid_from) as _sv, ' ~ (latest | join(', ')) ~ ' from ' ~ stage ~ ' group by row_key)' -%}
        {%- set fresh = 'u._sv >= (select max(c.valid_from) from ' ~ target ~ ' as c where c.row_key = u.row_key)' -%}

        {#- count before writing, against the rows the writes above will leave (closing and deleting never change
            type 1 columns; latest mode's new versions carry the stage's values; rebuild replaces the rewritten keys) -#}
        {%- set t1_cols = [] -%}
        {%- for c in type1_cols -%}{%- do t1_cols.append(adapter.quote(c)) -%}{%- endfor -%}
        {%- if rebuild -%}
          {%- set after = '(select row_key, valid_from, ' ~ (t1_cols | join(', ')) ~ ' from ' ~ target
              ~ ' where row_key not in (select row_key from ' ~ rewrite ~ ') union all select row_key, _scd2_valid_from, '
              ~ (t1_cols | join(', ')) ~ ' from ' ~ stage ~ ' where row_key in (select row_key from ' ~ rewrite ~ '))' -%}
        {%- else -%}
          {%- set after = target -%}
        {%- endif -%}
        {%- set fresh_after = 'u._sv >= (select max(c.valid_from) from ' ~ after ~ ' as c where c.row_key = u.row_key)' -%}
        {%- set n1 = run_query('select count(*) from ' ~ after ~ ' as t join ' ~ upd_src ~ ' as u on u.row_key = t.row_key'
            ~ ' where (' ~ (differs_t | join(' or ')) ~ ') and ' ~ fresh_after).rows[0][0] | int -%}
        {%- do s.update({'type1_updates': n1}) -%}

        {%- if n1 > 0 -%}
          {%- if type1_log -%}
            {%- for c in type1_cols -%}
              {%- do writes.append('insert into ' ~ log_rel ~ " select t.row_key, '" ~ (c | lower) ~ "', cast(t." ~ adapter.quote(c)
                  ~ ' as varchar), cast(u.' ~ adapter.quote(c) ~ ' as varchar), ' ~ run_ts ~ ", '" ~ invocation_id ~ "'"
                  ~ ' from ' ~ target ~ ' as t join ' ~ upd_src ~ ' as u on u.row_key = t.row_key'
                  ~ ' where t.is_current and t.' ~ adapter.quote(c) ~ ' is distinct from u.' ~ adapter.quote(c) ~ ' and ' ~ fresh) -%}
            {%- endfor -%}
          {%- endif -%}
          {%- set sets = [] -%}
          {%- for c in type1_cols -%}{%- do sets.append(adapter.quote(c) ~ ' = u.' ~ adapter.quote(c)) -%}{%- endfor -%}
          {%- do writes.append('update ' ~ target ~ ' set ' ~ (sets | join(', ')) ~ ' from ' ~ upd_src ~ ' as u'
              ~ ' where ' ~ tn ~ '.row_key = u.row_key and (' ~ (differs | join(' or ')) ~ ') and ' ~ fresh) -%}
        {%- endif -%}
      {%- endif -%}

      {#- integrity: a key with two current rows means a race or a bug; the check runs inside the same unit as the
          writes, so a failure undoes all of them -#}
      {{ scd2_apply_atomic(writes,
          'select count(*) from (select row_key from ' ~ target ~ ' where is_current group by row_key having count(*) > 1) d',
          target ~ ': key(s) would have more than one current row after this run; rolled back', name='main') }}

{{ log('[scd2] ' ~ target ~ ' (' ~ history_mode ~ '): stage=' ~ s.stage_rows ~ ' new=' ~ s.new_rows ~ ' changed=' ~ s.changed_rows
             ~ ' unchanged=' ~ s.unchanged_rows ~ ' deleted=' ~ s.deleted_rows ~ ' stale_ignored=' ~ s.stale_rows
             ~ ' type1_updates=' ~ s.type1_updates
             ~ ' duplicates_collapsed=' ~ s.duplicates_collapsed ~ ' ambiguous_keys=' ~ s.ambiguous_keys, info=True) }}
      {%- if s.rehashed_rows > 0 -%}
        {{ log('[scd2] ' ~ target ~ ': ' ~ s.rehashed_rows ~ ' stored hash(es) brought up to the current change definition, no new version', info=True) }}
      {%- endif -%}
      {%- if s.stale_rows > 0 -%}
        {{ log('[scd2] WARNING ' ~ target ~ ': ' ~ s.stale_rows ~ ' changed row(s) were older than the current version and were ignored (use history_mode=rebuild to apply them)', info=True) }}
      {%- endif -%}
      {%- if s.ambiguous_keys > 0 -%}
        {{ log('[scd2] WARNING ' ~ target ~ ': ' ~ s.ambiguous_keys ~ ' key(s) had ambiguous duplicates; winner chosen deterministically by hash', info=True) }}
      {%- endif -%}

    {% endif %}
  {% endif %}

  {% do persist_docs(target, model) %}
  {{ run_hooks(post_hooks, inside_transaction=True) }}
  {{ adapter.commit() }}
  {#- audit AFTER the commit: the audit table lives in another database (ADMIN_DB) -#}
  {{ scd2_audit_write({
      'model': model.name, 'target_relation': target | string, 'status': 'success', 'history_mode': history_mode,
      'stage_rows': s.stage_rows, 'new_rows': s.new_rows, 'changed_rows': s.changed_rows,
      'unchanged_rows': s.unchanged_rows, 'deleted_rows': s.deleted_rows, 'stale_rows': s.stale_rows,
      'type1_updates': s.type1_updates, 'duplicates_collapsed': s.duplicates_collapsed,
      'ambiguous_keys': s.ambiguous_keys, 'message': s.message}) }}
  {{ adapter.commit() }}
  {% do adapter.drop_relation(stage) %}
  {% do adapter.drop_relation(rewrite) %}
  {{ run_hooks(post_hooks, inside_transaction=False) }}
  {%- if use_lock -%}{{ scd2_lock_release(scd2_lock_key(model.name)) }}{%- endif -%}

  {{ return({'relations': [target]}) }}

{% endmaterialization %}
