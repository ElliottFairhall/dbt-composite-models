{#-
  scd2_backfill: prepend history that is OLDER than the first load of an existing SCD2 table.

    dbt run-operation scd2_backfill --args '{model: ods_account_t1, history: stg_account_hist}'

  `history` is an STG model built with history_mode=rebuild over a source that still holds the older rows (an archive,
  earlier snapshots, or a Time Travel extract loaded into RAW). For every key already in the target, versions that start
  BEFORE the target's earliest valid_from are added, and the last of them is closed exactly where the target's first
  version begins. If that last older version has the same content as the target's first version, the first version is
  extended backwards instead of adding a repeated row. Nothing existing is deleted or rewritten except that start date.
  Keys that are not in the target yet are reported and left for the normal load. Idempotent: a second run finds
  nothing older and changes nothing. One row is written to the audit table with history_mode = 'backfill'.
-#}
{% macro scd2_backfill(model, history) %}
  {%- if execute -%}
    {%- set target = ref(model) -%}
    {%- set hist = ref(history) -%}
    {%- set tn = target.identifier -%}
    {%- set existing = adapter.get_relation(database=target.database, schema=target.schema, identifier=target.identifier) -%}
    {%- if existing is none -%}{{ scd2_fail(model ~ ' does not exist yet; run it first (backfill only prepends to existing history)') }}{%- endif -%}
    {%- if run_query('select count(*) from ' ~ target).rows[0][0] | int == 0 -%}{{ scd2_fail(model ~ ' is empty; nothing to backfill onto') }}{%- endif -%}

    {%- set tcols = adapter.get_columns_in_relation(target) | map(attribute='name') | list -%}
    {%- set hcols = adapter.get_columns_in_relation(hist) | map(attribute='name') | list -%}
    {%- set hl = hcols | map('lower') | list -%}
    {%- for req in ['row_key', 'hash_diff', '_scd2_valid_from', '_scd2_valid_to'] if req not in hl -%}
      {{ scd2_fail(history ~ ' must be a history_mode=rebuild STG model (missing ' ~ req ~ ')') }}
    {%- endfor -%}
    {%- set skip = ['valid_from', 'valid_to', 'is_current'] -%}
    {%- set shared = [] -%}
    {%- for c in tcols if c | lower not in skip and c | lower in hl -%}{%- do shared.append(c) -%}{%- endfor -%}
    {%- set h_list = [] -%}
    {%- set t_list = [] -%}
    {%- for c in shared -%}
      {%- do h_list.append('h.' ~ adapter.quote(c)) -%}
      {%- do t_list.append(adapter.quote(c)) -%}
    {%- endfor -%}

    {%- set work = target.incorporate(path={'identifier': tn ~ '__scd2_backfill_' ~ invocation_id[:8]}) -%}
    {% do run_query('drop table if exists ' ~ work) %}
    {% do run_query('create table ' ~ work ~ ' as select ' ~ (h_list | join(', ')) ~ ', h._scd2_valid_from as bf_from,'
        ~ ' least(h._scd2_valid_to, t.minvf) as bf_to,'
        ~ ' row_number() over (partition by h.row_key order by h._scd2_valid_from desc) as rn_desc, f.hash_diff as first_hash'
        ~ ' from ' ~ hist ~ ' as h'
        ~ ' join (select row_key, min(valid_from) as minvf from ' ~ target ~ ' group by row_key) as t on t.row_key = h.row_key'
        ~ ' join ' ~ target ~ ' as f on f.row_key = t.row_key and f.valid_from = t.minvf'
        ~ ' where h._scd2_valid_from < t.minvf') %}
    {% do adapter.commit() %}

    {%- set ext_cond = 'rn_desc = 1 and hash_diff = first_hash' -%}
    {%- set st = run_query('select count(*), coalesce(sum(case when ' ~ ext_cond ~ ' then 1 else 0 end), 0),'
        ~ ' count(distinct row_key) from ' ~ work).rows[0] -%}
    {%- set total = st[0] | int -%}
    {%- set extended = st[1] | int -%}
    {%- set inserted = total - extended -%}
    {%- set missing = run_query('select count(distinct h.row_key) from ' ~ hist ~ ' as h where not exists (select 1 from ' ~ target ~ ' t where t.row_key = h.row_key)').rows[0][0] | int -%}

    {% if total > 0 %}
      {#- the two writes and the check run as one unit, so a failed check leaves the target untouched -#}
      {{ scd2_apply_atomic([
          'update ' ~ target ~ ' set valid_from = b.bf_from from ' ~ work ~ ' as b'
            ~ ' where ' ~ tn ~ '.row_key = b.row_key and b.rn_desc = 1 and b.hash_diff = b.first_hash'
            ~ ' and ' ~ tn ~ '.hash_diff = b.first_hash and ' ~ tn ~ '.valid_from = b.bf_to',
          'insert into ' ~ target ~ ' (' ~ (t_list | join(', ')) ~ ', valid_from, valid_to, is_current)'
            ~ ' select ' ~ (t_list | join(', ')) ~ ', bf_from, bf_to, false from ' ~ work
            ~ ' where not (rn_desc = 1 and hash_diff = first_hash)'],
          'select count(*) from ' ~ target ~ ' where valid_from >= valid_to',
          'backfill would create row(s) with valid_from >= valid_to; rolled back') }}
      {% do adapter.commit() %}
    {% endif %}
    {% do run_query('drop table if exists ' ~ work) %}

    {{ scd2_audit_write({'model': model, 'target_relation': target | string, 'status': 'success', 'history_mode': 'backfill',
        'stage_rows': total, 'new_rows': inserted, 'changed_rows': extended,
        'message': 'history=' ~ history ~ '; keys in history but not in target: ' ~ missing}) }}
    {{ adapter.commit() }}
    {{ log('[scd2] backfill ' ~ target ~ ': versions_added=' ~ inserted ~ ' first_versions_extended=' ~ extended ~ ' keys_not_in_target=' ~ missing, info=True) }}
  {%- endif -%}
{% endmacro %}
