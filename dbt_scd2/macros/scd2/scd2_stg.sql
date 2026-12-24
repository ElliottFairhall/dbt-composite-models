{#-
  scd2_stg(relation) generates the STG view SQL from model config (the metadata):

    key_columns        list   business key columns (empty/absent => full_row_hash)
    key_strategy       str    natural | composite_hash | full_row_hash (derived from key_columns if absent)
    load_ts_column     str    version timestamp; becomes valid_from and orders duplicates
    order_by           str    custom dedupe order (a tie-breaker on hash_diff is always appended)
    exclude_cols       list   columns kept but ignored by change detection (audit columns)
    clean_rules        list   default rules for string columns: strip_invisible, trim, collapse_ws, upper, lower,
                              empty_to_null (default: strip_invisible, trim, empty_to_null)
    type1_cols         list   columns overwritten in place in the ODS (Type 1); ignored by change detection
    tracked_cols       list   if set, ONLY these columns take part in change detection
    history_mode       str    latest (default: one row per key) | rebuild (every distinct version, with _scd2_valid_to)
    clean_overrides    dict   column -> rules list ([] = leave the column untouched)

  Order of operations (the important part):
    1. clean string columns     2. compute row_key and hash_diff on CLEANED values
    3. deduplicate per row_key  4. expose data-quality counters
-#}
{% macro scd2_stg(relation) %}
{%- if not execute -%}
select 1 as _scd2_placeholder
{%- else -%}

  {%- set key_cols = scd2_setting('key_columns', []) | list -%}
  {%- set load_ts = scd2_setting('load_ts_column', none) -%}
  {%- set exclude = scd2_setting('exclude_cols', []) | list -%}
  {%- set default_rules = scd2_setting('clean_rules', ['strip_invisible', 'trim', 'empty_to_null']) | list -%}
  {%- set raw_overrides = scd2_setting('clean_overrides', {}) -%}
  {%- set overrides = {} -%}
  {%- for k, v in raw_overrides.items() -%}{%- do overrides.update({k | lower: v}) -%}{%- endfor -%}
  {%- set strategy = scd2_setting('key_strategy', none) -%}
  {%- set type1 = scd2_setting('type1_cols', []) | list -%}
  {%- set history_mode = scd2_setting('history_mode', 'latest') -%}

  {%- if strategy is none -%}
    {%- if key_cols | length == 0 -%}{%- set strategy = 'full_row_hash' -%}
    {%- elif key_cols | length == 1 -%}{%- set strategy = 'natural' -%}
    {%- else -%}{%- set strategy = 'composite_hash' -%}{%- endif -%}
  {%- endif -%}

  {%- if strategy not in ['natural', 'composite_hash', 'full_row_hash'] -%}
    {{ scd2_fail('key_strategy must be natural, composite_hash or full_row_hash, got ' ~ strategy) }}
  {%- endif -%}
  {%- if strategy != 'full_row_hash' and key_cols | length == 0 -%}
    {{ scd2_fail('key_strategy ' ~ strategy ~ ' needs key_columns') }}
  {%- endif -%}
  {%- if strategy == 'natural' and key_cols | length != 1 -%}
    {{ scd2_fail('natural key_strategy needs exactly one key column; use composite_hash for several') }}
  {%- endif -%}
  {%- for r in default_rules if r not in ['strip_invisible', 'trim', 'collapse_ws', 'upper', 'lower', 'empty_to_null'] -%}
    {{ scd2_fail('unknown clean rule ' ~ r) }}
  {%- endfor -%}

  {%- if history_mode not in ['latest', 'rebuild'] -%}
    {{ scd2_fail('history_mode must be latest or rebuild, got ' ~ history_mode) }}
  {%- endif -%}
  {%- if history_mode == 'rebuild' and (not load_ts or strategy == 'full_row_hash') -%}
    {{ scd2_fail('history_mode=rebuild needs load_ts_column and a business key (not full_row_hash)') }}
  {%- endif -%}

  {%- set cols = adapter.get_columns_in_relation(relation) -%}
  {%- set col_names = cols | map(attribute='name') | list -%}
  {%- set lower_names = col_names | map('lower') | list -%}

  {%- for reserved in ['row_key', 'hash_diff', 'valid_from', 'valid_to', 'is_current'] if reserved in lower_names -%}
    {{ scd2_fail(relation ~ ' already has a column named ' ~ reserved) }}
  {%- endfor -%}
  {%- for k in key_cols + ([load_ts] if load_ts else []) + exclude + type1 if k | lower not in lower_names -%}
    {{ scd2_fail('configured column ' ~ k ~ ' does not exist in ' ~ relation) }}
  {%- endfor -%}

  {%- for k in type1 if k | lower in (key_cols + ([load_ts] if load_ts else [])) | map('lower') | list -%}
    {{ scd2_fail('type1_cols cannot include a key or the load timestamp column: ' ~ k) }}
  {%- endfor -%}
  {%- set type1_l = type1 | map('lower') | list -%}

  {#- Configured names are quoted below, so use each column's real name: Snowflake stores them in upper case -#}
  {%- set actual = {} -%}
  {%- for c in col_names -%}{%- do actual.update({c | lower: c}) -%}{%- endfor -%}
  {%- set configured_keys, key_cols, configured_type1, type1 = key_cols, [], type1, [] -%}
  {%- for k in configured_keys -%}{%- do key_cols.append(actual[k | lower]) -%}{%- endfor -%}
  {%- for k in configured_type1 -%}{%- do type1.append(actual[k | lower]) -%}{%- endfor -%}
  {%- if load_ts -%}{%- set load_ts = actual[load_ts | lower] -%}{%- endif -%}

  {#- columns that take part in change detection (type 1 columns are overwritten, not versioned) -#}
  {%- set skip = (key_cols + exclude + type1 + ([load_ts] if load_ts else [])) | map('lower') | list -%}
  {%- set tracked = [] -%}
  {%- for c in col_names if c | lower not in skip -%}{%- do tracked.append(c) -%}{%- endfor -%}
  {%- set only = scd2_setting('tracked_cols', []) | list | map('lower') | list -%}
  {%- for k in only if k not in lower_names -%}
    {{ scd2_fail('tracked column ' ~ k ~ ' does not exist in ' ~ relation) }}
  {%- endfor -%}
  {%- if only -%}
    {%- set chosen = [] -%}
    {%- for c in tracked if c | lower in only -%}{%- do chosen.append(c) -%}{%- endfor -%}
    {%- set tracked = chosen -%}
  {%- endif -%}

  {%- set diff_hash = scd2_hash_expr(tracked) -%}
  {%- set tie_part = (', ' ~ adapter.quote(load_ts)) if load_ts else '' -%}
  {%- set cfg_order = scd2_setting('order_by', none) -%}
  {%- if cfg_order -%}
    {%- set dedupe_order = cfg_order ~ ', hash_diff' -%}
  {%- elif load_ts -%}
    {%- set dedupe_order = adapter.quote(load_ts) ~ ' desc, hash_diff' -%}
  {%- else -%}
    {%- set dedupe_order = 'hash_diff' -%}
  {%- endif -%}
  {%- set valid_from_expr = ('cast(' ~ adapter.quote(load_ts) ~ ' as timestamp)') if load_ts else ('cast(' ~ dbt.current_timestamp() ~ ' as timestamp)') -%}

with cleaned as (
    -- 1. clean string columns BEFORE keys and hashes are computed
    select
    {%- for c in cols %}
        {%- if c.is_string() %}
            {%- set rules = overrides.get(c.name | lower, default_rules) %}
        {{ scd2_clean_expr(c.name, rules) }} as {{ adapter.quote(c.name) }}
        {%- else %}
        {{ adapter.quote(c.name) }}
        {%- endif %}{{ ',' if not loop.last }}
    {%- endfor %}
    from {{ relation }}
),

{% if strategy == 'full_row_hash' -%}
base as (
    select cleaned.*, {{ diff_hash }} as hash_diff
    from cleaned
),

keyed as (
    -- identical rows are legitimate duplicates: number them so each is its own key
    select
        base.*,
        hash_diff || '-' || cast(row_number() over (partition by hash_diff order by hash_diff) as varchar) as row_key
    from base
),
{%- else -%}
keyed as (
    -- 2. key and change-detection hash on cleaned values
    select
        cleaned.*,
        {{ scd2_hash_expr(key_cols) }} as row_key,
        {{ diff_hash }} as hash_diff
    from cleaned
),
{%- endif %}

{% if history_mode == 'rebuild' -%}
ranked as (
    -- rebuild: keep every version; type 1 columns carry the LATEST value on every version
    select
        {%- for c in col_names %}
        {%- if c | lower in type1_l %}
        first_value({{ adapter.quote(c) }}) over (partition by row_key order by {{ dedupe_order }}) as {{ adapter.quote(c) }},
        {%- else %}
        {{ adapter.quote(c) }},
        {%- endif %}
        {%- endfor %}
        row_key,
        hash_diff,
        {{ valid_from_expr }} as _scd2_valid_from,
        count(*) over (partition by row_key, {{ adapter.quote(load_ts) }}) as _scd2_dup_rows,
        (min(hash_diff) over (partition by row_key, {{ adapter.quote(load_ts) }})
            <> max(hash_diff) over (partition by row_key, {{ adapter.quote(load_ts) }})) as _scd2_conflict,
        row_number() over (partition by row_key, {{ adapter.quote(load_ts) }} order by hash_diff) as _scd2_rn
    from keyed
),

per_ts as (
    select ranked.*,
        lag(hash_diff) over (partition by row_key order by _scd2_valid_from) as _scd2_prev_hash
    from ranked
    where _scd2_rn = 1
),

versions as (
    -- drop versions that repeat the previous content, then close each one at the next version's start
    select per_ts.*,
        coalesce(lead(_scd2_valid_from) over (partition by row_key order by _scd2_valid_from),
                 cast('9999-12-31 00:00:00' as timestamp)) as _scd2_valid_to
    from per_ts
    where _scd2_prev_hash is null or _scd2_prev_hash <> hash_diff
)

select
    {%- for c in col_names %}
    {{ adapter.quote(c) }},
    {%- endfor %}
    row_key,
    hash_diff,
    _scd2_valid_from,
    _scd2_valid_to,
    _scd2_dup_rows,
    _scd2_conflict
from versions
{%- else -%}
ranked as (
    select
        keyed.*,
        {{ valid_from_expr }} as _scd2_valid_from,
        {% if strategy == 'full_row_hash' -%}
        1 as _scd2_dup_rows,
        false as _scd2_conflict,
        1 as _scd2_rn
        {%- else -%}
        count(*) over (partition by row_key) as _scd2_dup_rows,
        -- ambiguous: rows sharing the winning timestamp (or, with none, the key) disagree on content
        (min(hash_diff) over (partition by row_key{{ tie_part }})
            <> max(hash_diff) over (partition by row_key{{ tie_part }})) as _scd2_conflict,
        row_number() over (partition by row_key order by {{ dedupe_order }}) as _scd2_rn
        {%- endif %}
    from keyed
)

-- 3. one row per key
select
    {%- for c in col_names %}
    {{ adapter.quote(c) }},
    {%- endfor %}
    row_key,
    hash_diff,
    _scd2_valid_from,
    _scd2_dup_rows,
    _scd2_conflict
from ranked
where _scd2_rn = 1
{%- endif %}

{%- endif -%}
{% endmacro %}
