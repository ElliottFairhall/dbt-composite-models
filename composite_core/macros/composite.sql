{#- Shared building blocks: where feeds come from, how keys are made, and the three model shapes.

    A "link" describes one foreign key column:
      column   name of the key column to produce
      model    dimension (or fact) it points to; none when nothing supplies it
      domain   domain of that model; links into a switched-off domain are unknown
      ids      feed columns holding the target's business key, in the target's key order
      history  true when the target keeps versions
      key      the target's key column
      fact     true when the target is a fact, whose key is built from its grain
      match    (target column, feed column) pairs, when events do not carry the target's business key

    `codes` is a list of (column, code set) pairs. Each column is replaced by the standard value that
    the code_map seed gives for it; a value with no mapping passes through unchanged.
-#}

{# The staging feed: sample data locally, the INTEGRATED_DB staging table otherwise. #}
{# The six feeds that have sample data. #}
{% macro sample_feeds() -%}
  {{ return(['stg_dim_agent', 'stg_dim_customer', 'stg_dim_ticket_category',
             'stg_fact_support_ticket', 'stg_fact_ticket_message', 'stg_fact_customer_interaction']) }}
{%- endmacro %}

{% macro feed(domain, name) %}
  {%- if var('demo_feeds', true) and name in sample_feeds() -%}
    {{ return(pub('demo_' ~ name)) }}
  {%- else -%}
    {{ return(source(domain, name)) }}
  {%- endif -%}
{% endmacro %}

{# The key of a dimension record, from its business key columns. '-1' when any part is missing.
   A dimension and everything pointing at it call this with the same values in the same order. #}
{% macro business_key(columns) -%}
  case when {% for c in columns %}{{ c }} is null{{ ' or ' if not loop.last }}{% endfor %} then '-1'
       else md5(concat({% for c in columns %}cast({{ c }} as varchar){{ ', chr(31), ' if not loop.last }}{% endfor %}{{ ", ''" if columns | length == 1 }})) end
{%- endmacro %}

{# The key of a fact row, from its grain columns. Parts may be empty. #}
{% macro grain_key(columns) -%}
  md5(concat({% for c in columns %}coalesce(cast({{ c }} as varchar), ''), chr(31){{ ', ' if not loop.last }}{% endfor %}))
{%- endmacro %}

{% macro date_key(ts) -%}
  cast(extract(year from {{ ts }}) * 10000 + extract(month from {{ ts }}) * 100 + extract(day from {{ ts }}) as integer)
{%- endmacro %}

{% macro time_key(ts) -%}
  cast(extract(hour from {{ ts }}) * 10000 + extract(minute from {{ ts }}) * 100
       + floor(extract(second from {{ ts }})) as integer)
{%- endmacro %}

{# The date a YYYYMMDD key stands for. #}
{% macro date_from_key(key) -%}
  cast(substr(cast({{ key }} as varchar), 1, 4) || '-' || substr(cast({{ key }} as varchar), 5, 2)
       || '-' || substr(cast({{ key }} as varchar), 7, 2) as date)
{%- endmacro %}

{# 0 when the divisor is 0, like Snowflake's DIV0. #}
{% macro safe_divide(top, bottom) -%}
  case when {{ bottom }} = 0 then 0 else {{ top }} / {{ bottom }} end
{%- endmacro %}

{# `calculated` is a list of (column, expression) pairs worked out from the feed row. #}
{% macro calculated_columns(calculated) %}
  {%- for column, expression in calculated %}
    {{ expression }} as {{ column }},
  {%- endfor %}
{% endmacro %}

{# One row per key from an append-only feed, cleaned with the same rules the history staging uses,
   so a dimension and a fact always derive the same key from the same ID. #}
{% macro latest_rows(relation, keys, order_by) %}
  {%- if not execute -%}
    select 1 as placeholder
  {%- else -%}
    select * from (
        select
        {%- for c in adapter.get_columns_in_relation(relation) %}
            {% if c.is_string() -%}
              {{ scd2_clean_expr(c.name, ['strip_invisible', 'trim', 'empty_to_null']) }} as {{ adapter.quote(c.name) }}
            {%- else -%}
              {{ adapter.quote(c.name) }}
            {%- endif %}{{ ',' if not loop.last }}
        {%- endfor %}
        from {{ relation }}
    ) as cleaned
    {# Two rows with the same key and the same times would come in either order from one run to the next, so the
        last tie-break is a hash of the whole row: the same row wins every time. #}
    qualify row_number() over (
        partition by {{ keys | join(', ') }}
        order by {{ order_by }},
            md5(concat_ws('|'
            {%- for c in adapter.get_columns_in_relation(relation) %}, cast({{ adapter.quote(c.name) }} as varchar){% endfor -%}
            ))
    ) = 1
  {%- endif -%}
{% endmacro %}

{# Business columns of a feed, each prefixed with an alias. A column named in `codes` gives its standard value. #}
{% macro feed_columns(relation, alias, codes=[], exclude=[]) %}
  {%- set mapped = {} -%}
  {%- for column, code_set in codes -%}{%- do mapped.update({column | lower: loop.index}) -%}{%- endfor -%}
  {%- if execute -%}
    {%- for c in adapter.get_columns_in_relation(relation) | rejectattr('name', 'in', exclude_names(relation, exclude)) -%}
      {%- if c.name | lower in mapped -%}
      coalesce(cm{{ mapped[c.name | lower] }}.standard_value, {{ alias }}.{{ adapter.quote(c.name) }}) as {{ adapter.quote(c.name) }}
      {%- else -%}
      {{ alias }}.{{ adapter.quote(c.name) }}
      {%- endif -%}{{ ', ' if not loop.last }}
    {%- endfor -%}
  {%- else -%}
    1 as placeholder
  {%- endif -%}
{% endmacro %}

{# The feed's own spelling of the columns named in `exclude`. #}
{% macro exclude_names(relation, exclude) %}
  {%- set names = [] -%}
  {%- for c in adapter.get_columns_in_relation(relation) -%}
    {%- if c.name | lower in exclude -%}{%- do names.append(c.name) -%}{%- endif -%}
  {%- endfor -%}
  {{ return(names) }}
{% endmacro %}

{# Whether a feed marks deleted rows. A feed without the column has none. #}
{% macro has_deleted_flag(relation) %}
  {%- if execute -%}
    {%- for c in adapter.get_columns_in_relation(relation) if c.name | lower == 'is_deleted' -%}
      {{ return(true) }}
    {%- endfor -%}
  {%- endif -%}
  {{ return(false) }}
{% endmacro %}

{# The is_deleted column of a dimension or fact row. A deleted row is kept and flagged, never removed. #}
{% macro deleted_flag(relation, alias) -%}
  {%- if has_deleted_flag(relation) -%}coalesce({{ alias }}.is_deleted, false){%- else -%}false{%- endif %} as is_deleted
{%- endmacro %}

{# A fact, bridge or dimension without its deleted rows: what totals and current lists read.
   A history dimension keeps the versions from before the deletion. #}
{% macro live(model) -%}
  (select * from {{ pub(model) }} where not coalesce(is_deleted, false))
{%- endmacro %}

{# Order lines that are sales. A cancelled order stays in the fact and is not one. #}
{% macro not_cancelled(relation) -%}
  (select * from {{ relation }}
   where coalesce(order_status, '') <> 'Cancelled' and not coalesce(is_cancelled, false))
{%- endmacro %}

{# A history dimension as it is now, reachable from the key a fact holds. A fact keeps the key of
   the version in force at the time, so joining that to the current version alone loses the row
   once the record changes. Join on `version_key`; the other columns are today's. #}
{% macro as_now(model, key) -%}
  (select today.*, held.{{ key }} as version_key
   from {{ pub(model) }} as held
   inner join {{ pub(model) }} as today
     on today.{{ key[:-4] }}_durable_key = held.{{ key[:-4] }}_durable_key and today.is_current)
{%- endmacro %}

{# A fact's (or any relation's) `column` restated as the record's current key, so that totals
   grouped by it meet the current version. `model` is the history dimension it points to. #}
{% macro keyed_today(source, column, model, key) -%}
  (select held_rows.* replace (coalesce(moved.now_key, held_rows.{{ column }}) as {{ column }})
   from {{ source }} as held_rows
   left join (
     select version_key, {{ key }} as now_key from {{ as_now(model, key) }} as versions
   ) as moved on moved.version_key = held_rows.{{ column }})
{%- endmacro %}

{# Each subscription's recurring revenue over time, from its events: it holds `mrr` from from_date up
   to, not including, to_date. Record versions cannot answer this: they start when first loaded.
   Deleted subscriptions are left out. #}
{% macro subscription_periods() -%}
(select subscription_id, currency, from_date, mrr,
     coalesce(lead(from_date) over (partition by subscription_id order by from_date),
         cast('9999-12-31' as date)) as to_date
 from (
   -- the last event of each day
   select f.subscription_id, f.currency, cast(f.event_timestamp as date) as from_date,
       coalesce(f.new_mrr, 0) as mrr
   from {{ live('fact_subscription_mrr_movement') }} as f
   where f.subscription_id not in (
     select d.subscription_id from {{ pub('dim_subscription') }} as d
     where d.is_current and d.is_deleted and d.subscription_id is not null)
   qualify row_number() over (
     partition by f.subscription_id, cast(f.event_timestamp as date)
     order by f.event_timestamp desc, f.mrr_movement_key desc) = 1
 ) as last_of_day)
{%- endmacro %}

{# What a report reads: a fact, bridge or dimension without deleted rows, each link to a history
   dimension pointing at the record as it is today. A record's rows then total as one record, whichever
   version they were filed under. The links are read from the model's own declaration. #}
{% macro current_keys(model) -%}
  {%- set rows = live(model) -%}
  {%- set links = [] -%}
  {%- if execute -%}
    {%- set pattern = "'column': '([a-z_0-9]+)', 'model': '(dim_[a-z_0-9]+)'[^}]*'history': true, 'key': '([a-z_0-9]+)'" -%}
    {%- set nodes = graph.nodes.values() | selectattr('resource_type', 'equalto', 'model') | list -%}
    {%- set declared = [] -%}
    {%- for node in nodes | selectattr('name', 'equalto', model) -%}
      {%- do declared.extend(modules.re.findall(pattern, node.raw_code)) -%}
    {%- endfor -%}
    {#- A model of another project is not in this graph, but its source is: generate_projects.py copies its links there. -#}
    {%- for published in graph.sources.values() | selectattr('name', 'equalto', model) -%}
      {%- for link in (published.meta or {}).get('history_links', []) -%}
        {%- do declared.append((link[0], link[1], link[2])) -%}
      {%- endfor -%}
    {%- endfor -%}
    {%- for column, dim, key in declared -%}
      {%- set found = nodes | selectattr('name', 'equalto', dim) | list -%}
      {%- if found -%}
        {%- do links.append((column, found[0].relation_name, key)) -%}
      {%- elif dim in var('published_by', {}) and project_name != var('published_by')[dim] and project_is_on(var('published_by')[dim]) -%}
        {%- do links.append((column, pub(dim) | string, key)) -%}
      {%- endif -%}
    {%- endfor -%}
  {%- endif -%}
  {%- if not links -%}
    {{ rows }}
  {%- else -%}
  (select held_rows.* replace (
     {%- for column, dim, key in links %}
     coalesce(moved{{ loop.index }}.now_key, held_rows.{{ column }}) as {{ column }}{{ ',' if not loop.last }}
     {%- endfor %})
   from {{ rows }} as held_rows
   {%- for column, dim, key in links %}
   left join (
     select held.{{ key }} as version_key, today.{{ key }} as now_key
     from {{ dim }} as held
     inner join {{ dim }} as today
       on today.{{ key[:-4] }}_durable_key = held.{{ key[:-4] }}_durable_key and today.is_current
   ) as moved{{ loop.index }} on moved{{ loop.index }}.version_key = held_rows.{{ column }}
   {%- endfor %})
  {%- endif -%}
{%- endmacro %}

{# One row for each invoice or bill, for amounts that belong to the whole document and are repeated on
   every line (totals, amount paid, amount due). Adding those up line by line overstates them. #}
{% macro document_heads(model, id) -%}
(select * from {{ current_keys(model) }} as document_lines
 qualify row_number() over (
     partition by legal_entity_id, {{ id }} order by line_number) = 1)
{%- endmacro %}

{# `domains` picks what to build, e.g. [orders, reference_data, customer]. Unset builds everything. #}
{% macro domain_enabled(domain) %}
  {{ return(var('domains', none) is none or domain in var('domains')) }}
{% endmacro %}

{# Links that can be looked up: they have a target, and its domain is switched on. #}
{% macro live_links(links) %}
  {%- set live = [] -%}
  {%- for link in links -%}
    {%- if link.model and domain_enabled(link.domain) -%}{%- do live.append(link) -%}{%- endif -%}
  {%- endfor -%}
  {{ return(live) }}
{% endmacro %}

{% macro prefixed(columns, alias) %}
  {%- set out = [] -%}
  {%- for c in columns -%}{%- do out.append(alias ~ '.' ~ c) -%}{%- endfor -%}
  {{ return(out) }}
{% endmacro %}

{# Key columns of a row: the looked-up key, or the unknown member. #}
{% macro link_columns(links, live) %}
  {%- for link in links %}
    {%- if link in live %}
    coalesce(l{{ loop.index }}.{{ link.key }}, '-1') as {{ link.column }},
    {%- else %}
    '-1' as {{ link.column }},
    {%- endif %}
  {%- endfor %}
{% endmacro %}

{# Joins for the live links. History targets give the version that applied at event_ts,
   or the current version when there is no event time. #}
{% macro link_joins(links, live, alias, event_ts=none) %}
  {%- for link in links %}
    {%- if link in live %}
left join {{ pub(link.model) }} as l{{ loop.index }}
      {%- if link.history %}
    on l{{ loop.index }}.{{ link.key[:-4] }}_durable_key = {{ business_key(prefixed(link.ids, alias)) }}
    and l{{ loop.index }}.{{ link.key[:-4] }}_durable_key <> '-1'
        {%- if event_ts %}
    and {{ event_ts }} >= l{{ loop.index }}.effective_from
    and {{ event_ts }} < l{{ loop.index }}.effective_to
        {%- else %}
    and l{{ loop.index }}.is_current
        {%- endif %}
      {%- elif link.match %}
        {%- set outer = loop.index %}
    on {% for target, column in link.match %}l{{ outer }}.{{ target }} = {{ alias }}.{{ column }}{{ ' and ' if not loop.last }}{% endfor %}
    and l{{ loop.index }}.{{ link.key }} <> '-1'
      {%- else %}
    on l{{ loop.index }}.{{ link.key }} = {{ grain_key(prefixed(link.ids, alias)) if link.fact else business_key(prefixed(link.ids, alias)) }}
    and l{{ loop.index }}.{{ link.key }} <> '-1'
      {%- endif %}
    {%- endif %}
  {%- endfor %}
{% endmacro %}

{# The (column, code set) pairs whose column the feed has: a feed may leave a column out. #}
{% macro present_codes(relation, codes) %}
  {%- set found = [] -%}
  {#- a ref outside the execute branch, so dbt records the dependency when it parses the model -#}
  {%- if codes -%}{%- set code_map = pub('code_map') -%}{%- endif -%}
  {%- if execute and codes -%}
    {%- set names = [] -%}
    {%- for c in adapter.get_columns_in_relation(relation) -%}{%- do names.append(c.name | lower) -%}{%- endfor -%}
    {%- for column, code_set in codes -%}
      {%- if column | lower in names -%}{%- do found.append((column, code_set)) -%}{%- endif -%}
    {%- endfor -%}
  {%- endif -%}
  {{ return(found) }}
{% endmacro %}

{# Joins to the client's code map, one per (column, code set) pair. Matching ignores case and outer spaces. #}
{% macro code_joins(codes, alias) %}
  {%- for column, code_set in codes %}
left join {{ pub('code_map') }} as cm{{ loop.index }}
    on cm{{ loop.index }}.code_set = '{{ code_set }}'
    and lower(trim(cm{{ loop.index }}.source_value)) = lower(trim(cast({{ alias }}.{{ column }} as varchar)))
  {%- endfor %}
{% endmacro %}

{# The member facts point to when a link is empty or its record has not arrived.
   `literals` gives the key and flag values; every feed column is a typed NULL. #}
{% macro unknown_member(source_cte, relation, literals) %}
  select
    {%- for name, value in literals %}
    {{ value }} as {{ name }},
    {%- endfor %}
    {{ feed_columns(relation, 'd', exclude=['is_deleted']) }}
  from (select 1 as one) as u
  left join {{ source_cte }} as d on 1 = 0
{% endmacro %}

{# Type 1 dimension: overwritten in place. Incremental, so records survive if the feed is purged.
   self_links are (column, ids) pairs pointing at another row of the same dimension. #}
{% macro type1_dimension(source_feed, key, id_columns, order_by, links=[], self_links=[], calculated=[], codes=[]) %}
{%- set codes = present_codes(source_feed, codes) %}
{%- set live = live_links(links) %}
with newest as (
    {{ latest_rows(source_feed, id_columns, order_by) }}
),

latest as (
    {%- if codes %}
    select {{ feed_columns(source_feed, 'c', codes) }}
    from newest as c
    {{ code_joins(codes, 'c') }}
    {%- else %}
    select * from newest
    {%- endif %}
),

members as (
    select
        {{ business_key(prefixed(id_columns, 'c')) }} as {{ key }},
        {{ link_columns(links, live) }}
        {%- for column, ids in self_links %}
        case when p{{ loop.index }}.{{ id_columns[0] }} is null then '-1'
             else {{ business_key(prefixed(id_columns, 'p' ~ loop.index)) }} end as {{ column }},
        {%- endfor %}
        {{ calculated_columns(calculated) }}
        {{ deleted_flag(source_feed, 'c') }},
        {{ feed_columns(source_feed, 'c', exclude=['is_deleted']) }}
    from latest as c
    {{ link_joins(links, live, 'c') }}
    {%- for column, ids in self_links %}
    {%- set outer = loop.index %}
    left join latest as p{{ outer }}
        on {% for id in id_columns %}p{{ outer }}.{{ id }} = c.{{ ids[loop.index0] }}{{ ' and ' if not loop.last }}{% endfor %}
    {%- endfor %}
)

select * from members
{%- if not is_incremental() %}
union all
{%- set literals = [(key, "'-1'")] %}
{%- for link in links %}{% do literals.append((link.column, "'-1'")) %}{% endfor %}
{%- for column, ids in self_links %}{% do literals.append((column, "'-1'")) %}{% endfor %}
{%- for column, expression in calculated %}{% do literals.append((column, 'null')) %}{% endfor %}
{%- do literals.append(('is_deleted', 'false')) %}
{{ unknown_member('members', source_feed, literals) }}
{%- endif %}
{% endmacro %}

{# Type 2 dimension as facts use it: a key per version, a durable key per record, and the first
   version open back to 1900 so that earlier events still find it. #}
{# self_links are (column, ids) pairs holding the durable key of another record of this dimension: a parent or
   manager. It is the stable key, not a version key, so it does not change when the parent is edited. #}
{% macro history_dimension(history, source_feed, key, id_columns, links=[], self_links=[], codes=[]) %}
{%- set codes = present_codes(source_feed, codes) %}
{%- set entity = key[:-4] %}
{%- set live = live_links(links) %}
with versions as (
    select h.*, min(h.valid_from) over (partition by h.row_key) as first_from
    from {{ history }} as h
),

members as (
    select
        md5(concat(v.row_key, chr(31), cast(v.valid_from as varchar))) as {{ key }},
        {{ business_key(prefixed(id_columns, 'v')) }} as {{ entity }}_durable_key,
        case when v.valid_from = v.first_from then cast('1900-01-01' as timestamp) else v.valid_from end
            as effective_from,
        v.valid_to as effective_to,
        v.is_current,
        cast(v.valid_from as date) as effective_from_date,
        case when v.is_current then null else {{ dbt.dateadd('day', -1, 'cast(v.valid_to as date)') }} end
            as effective_to_date,
        v.hash_diff as md5_hash,
        {{ link_columns(links, live) }}
        {%- for column, ids in self_links %}
        {{ business_key(prefixed(ids, 'v')) }} as {{ column }},
        {%- endfor %}
        {{ deleted_flag(source_feed, 'v') }},
        {{ feed_columns(source_feed, 'v', codes, exclude=['is_deleted']) }}
    from versions as v
    {{ link_joins(links, live, 'v') }}
    {{ code_joins(codes, 'v') }}
)

select * from members
union all
{%- set literals = [
    (key, "'-1'"),
    (entity ~ '_durable_key', "'-1'"),
    ('effective_from', "cast('1900-01-01' as timestamp)"),
    ('effective_to', "cast('9999-12-31' as timestamp)"),
    ('is_current', 'true'),
    ('effective_from_date', 'null'),
    ('effective_to_date', 'null'),
    ('md5_hash', 'null'),
] %}
{%- for link in links %}{% do literals.append((link.column, "'-1'")) %}{% endfor %}
{%- for column, ids in self_links %}{% do literals.append((column, "'-1'")) %}{% endfor %}
{%- do literals.append(('is_deleted', 'false')) %}
{{ unknown_member('members', source_feed, literals) }}
{% endmacro %}

{# Fact: one row per grain, merged on its key. Rows waiting for a record that had not arrived
   are read again until it does.
   date_keys / time_keys are (column, source timestamp) pairs derived here.
   load_column is when the row reached staging. #}
{% macro fact_model(source_feed, key, grain, order_by, links=[], event_ts=none, date_keys=[], time_keys=[], load_column='load_timestamp', calculated=[], codes=[]) %}
{%- set codes = present_codes(source_feed, codes) %}
{%- set live = live_links(links) %}
{#- a key worked out here replaces the feed column of the same name, which is only the fallback -#}
{%- set in_feed = [] -%}
{%- if execute -%}
  {%- for c in adapter.get_columns_in_relation(source_feed) -%}{%- do in_feed.append(c.name | lower) -%}{%- endfor -%}
{%- endif -%}
{%- set derived = ['is_deleted'] -%}
{%- for column, source in date_keys + time_keys -%}{%- do derived.append(column) -%}{%- endfor %}
with latest as (
    {{ latest_rows(source_feed, grain, order_by) }}
),

keyed as (
    select {{ grain_key(prefixed(grain, 'l')) }} as {{ key }}, l.*
    from latest as l
),

arrived as (
    select * from keyed as f
    {%- if is_incremental() %}
    {# coalesce: a fact first built while its feed was empty has no maximum, and must still take every row #}
    where f.{{ load_column }} >= coalesce((select max(t.{{ load_column }}) from {{ this }} as t), f.{{ load_column }})
       or f.{{ key }} in (select t.{{ key }} from {{ this }} as t where t.has_unresolved_link)
    {%- endif %}
),

f as (
    {%- if codes %}
    select f.{{ key }}, {{ feed_columns(source_feed, 'f', codes) }}
    from arrived as f
    {{ code_joins(codes, 'f') }}
    {%- else %}
    select * from arrived
    {%- endif %}
)

select
    f.{{ key }},
    {{ link_columns(links, live) }}
    {%- for column, source in date_keys %}
    {% if column in in_feed %}coalesce({{ date_key('f.' ~ source) }}, f.{{ column }}){% else %}{{ date_key('f.' ~ source) }}{% endif %} as {{ column }},
    {%- endfor %}
    {%- for column, source in time_keys %}
    {% if column in in_feed %}coalesce({{ time_key('f.' ~ source) }}, f.{{ column }}){% else %}{{ time_key('f.' ~ source) }}{% endif %} as {{ column }},
    {%- endfor %}
    {{ calculated_columns(calculated) }}
    (
        false
        {%- for link in links %}
        {%- if link in live %}
        or (l{{ loop.index }}.{{ link.key }} is null{% for id in link.ids %} and f.{{ id }} is not null{% endfor %})
        {%- endif %}
        {%- endfor %}
    ) as has_unresolved_link,
    {{ deleted_flag(source_feed, 'f') }},
    {{ feed_columns(source_feed, 'f', exclude=derived) }}
from f
{{ link_joins(links, live, 'f', event_ts) }}
{% endmacro %}
