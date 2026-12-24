{#- dbt run-operation record_dq_metrics

    Measures every built dimension and fact (and counts rows of the reports) and writes one row per model and one per
    column to dq_metrics. Today's rows are replaced, so it can run more than once a day. One query per model, each a
    single pass over the table. Run it after `dbt build`. -#}

{% macro dq_quote(name) -%}{{ adapter.quote(name) }}{%- endmacro %}

{% macro record_dq_metrics() %}
  {%- if execute -%}
    {%- set target_table = pub('dq_metrics') -%}
    {%- set today = modules.datetime.date.today().isoformat() -%}
    {#- Each project records its own models, so only its own rows of today are replaced. -#}
    {%- set mine = graph.nodes.values() | selectattr('resource_type', 'equalto', 'model') | map(attribute='name') | list -%}
    {%- if mine -%}
      {%- do run_query('delete from ' ~ target_table ~ " where metric_date = cast('" ~ today ~ "' as date) and table_name in ('" ~ (mine | join("', '")) ~ "')") -%}
    {%- endif -%}
    {%- do adapter.commit() -%}
    {%- set counts = {'tables': 0, 'rows': 0} -%}
    {#- The link columns of each model are the ones with a relationships test. -#}
    {%- set link_map = {} -%}
    {%- for t in graph.nodes.values() if t.resource_type == 'test' and t.test_metadata and t.test_metadata.name == 'relationships' -%}
      {%- if t.attached_node not in link_map -%}{%- do link_map.update({t.attached_node: []}) -%}{%- endif -%}
      {%- do link_map[t.attached_node].append(t.column_name) -%}
    {%- endfor -%}
    {%- for node in graph.nodes.values() if node.resource_type == 'model' and node.config.enabled
          and node_area(node) not in ('demo', 'data_quality', 'metadata')
          and (node.columns or node_area(node) == 'reporting') -%}
      {%- set relation = adapter.get_relation(database=node.database, schema=node.schema, identifier=node.alias) -%}
      {%- if relation is not none -%}
        {%- do run_query(dq_metrics_insert(node, relation, target_table, today, link_map.get(node.unique_id, []))) -%}
        {%- do adapter.commit() -%}
        {%- do counts.update({'tables': counts.tables + 1}) -%}
      {%- endif -%}
    {%- endfor -%}
    {{ log('dq metrics recorded for ' ~ counts.tables ~ ' tables on ' ~ today, info=True) }}
  {%- endif -%}
{% endmacro %}

{# The INSERT for one model. #}
{% macro dq_metrics_insert(node, relation, target_table, today, links) %}
  {%- set is_report = node_area(node) == 'reporting' -%}
  {%- set rules = (node.meta or {}).get('dq') or {} -%}
  {%- set columns = [] -%}
  {%- if not is_report -%}
    {%- for c in adapter.get_columns_in_relation(relation) -%}{%- do columns.append(c.name) -%}{%- endfor -%}
  {%- endif -%}
  {%- set yml = node.columns.keys() | list -%}
  {%- set key = rules.get('key') or (yml[0] if yml else none) -%}
  {%- set required = rules.get('required', []) -%}
  {%- set conditions = dq_rule_conditions(rules) -%}
  {%- set fresh = rules.get('freshness') -%}
  {%- set lower = columns | map('lower') | list -%}
  {%- set has_waiting = 'has_unresolved_link' in lower -%}

  {#- The unknown member ('-1') is a placeholder, not data: leave it out of every measure. -#}
  {%- set has_key = key and key | lower in lower -%}
  {%- set real = (dq_quote(key) ~ " <> '-1'") if has_key else 'true' -%}
  {%- set aggregates = ['sum(case when ' ~ real ~ ' then 1 else 0 end) as total'] -%}
  {%- for c in columns -%}{%- do aggregates.append('count(case when ' ~ real ~ ' then ' ~ dq_quote(c) ~ ' end) as nn' ~ loop.index) -%}{%- endfor -%}
  {%- for r in conditions -%}
    {%- do aggregates.append('coalesce(sum(case when ' ~ real ~ ' and (' ~ r.condition ~ ') then 1 else 0 end), 0) as bad' ~ loop.index) -%}
  {%- endfor -%}
  {%- for l in links if l | lower in lower -%}
    {%- do aggregates.append("coalesce(sum(case when " ~ real ~ " and " ~ dq_quote(l) ~ " = '-1' then 1 else 0 end), 0) as unl" ~ loop.index) -%}
  {%- endfor -%}
  {%- if has_key -%}
    {%- do aggregates.append('count(distinct case when ' ~ real ~ ' then ' ~ dq_quote(key) ~ ' end) as keys_distinct') -%}
  {%- endif -%}
  {%- if has_waiting -%}{%- do aggregates.append('coalesce(sum(case when ' ~ real ~ ' and has_unresolved_link then 1 else 0 end), 0) as waiting') -%}{%- endif -%}
  {%- if fresh -%}{%- do aggregates.append('max(' ~ fresh.column ~ ') as newest') -%}{%- endif -%}
  {%- if rules.get('dup_feed') -%}
    {%- do aggregates.append('(select count(*) from ' ~ source(rules.dup_feed[0], rules.dup_feed[1]) ~ ') as feed_rows') -%}
  {%- endif -%}

  {%- set table_name = "'" ~ node.name ~ "'" -%}
  {#- duplicate_count: feed rows that did not become a row of the model: repeats, or rows with no ID. -#}
  {%- if rules.get('dup_feed') and has_key -%}
    {%- set dups = 'greatest(feed_rows - total, 0)' -%}
  {%- elif has_key -%}
    {%- set dups = '(total - keys_distinct)' -%}
  {%- else -%}
    {%- set dups = 'cast(null as bigint)' -%}
  {%- endif -%}
  {%- set hours = dbt.datediff('newest', 'cast(current_timestamp as timestamp)', 'hour') if fresh else 'cast(null as bigint)' -%}

  {%- set rows = [] -%}
  {%- do rows.append("select " ~ table_name ~ " as table_name, cast(null as varchar) as column_name, total as total_records, "
      ~ "cast(null as bigint) as null_count, cast(null as bigint) as invalid_count, " ~ dups ~ " as duplicate_count, "
      ~ ("waiting" if has_waiting else "cast(null as bigint)") ~ " as orphaned_records, " ~ hours ~ " as freshness_hours, "
      ~ "0 as is_required from a") -%}
  {%- for c in columns -%}
    {%- set bad = [] -%}
    {%- for r in conditions if r.column | lower == c | lower -%}{%- do bad.append('bad' ~ loop.index) -%}{%- endfor -%}
    {%- set bad_expr = [] -%}
    {%- for r in conditions -%}{%- if r.column | lower == c | lower -%}{%- do bad_expr.append('bad' ~ loop.index) -%}{%- endif -%}{%- endfor -%}
    {%- set unl = [] -%}
    {%- for l in links if l | lower in lower -%}{%- if l | lower == c | lower -%}{%- do unl.append('unl' ~ loop.index) -%}{%- endif -%}{%- endfor -%}
    {%- do rows.append("select " ~ table_name ~ ", '" ~ c ~ "', total, total - nn" ~ loop.index ~ ", "
        ~ (bad_expr | join(' + ') if bad_expr else 'cast(null as bigint)') ~ ", cast(null as bigint), "
        ~ (unl | first if unl else 'cast(null as bigint)') ~ ", cast(null as bigint), "
        ~ ('1' if c | lower in required | map('lower') | list else '0') ~ " from a") -%}
  {%- endfor -%}

insert into {{ target_table }} (
    run_id, metric_date, table_name, column_name, total_records, null_count, completeness_pct, invalid_count,
    validity_pct, duplicate_count, uniqueness_pct, orphaned_records, consistency_pct, freshness_hours,
    overall_dq_score, dq_status, load_timestamp
)
with a as (
    select {{ aggregates | join(',\n           ') }}
    from {{ relation }}
),

raw as (
    {{ rows | join('\n    union all\n    ') }}
),

pct as (
    select
        raw.*,
        case when column_name is not null and total_records > 0
             then round(100.0 * (total_records - null_count) / total_records, 2) end as completeness_pct,
        case when invalid_count is not null and total_records > 0
             then round(100.0 * (total_records - invalid_count) / total_records, 2) end as validity_pct,
        case when column_name is null and duplicate_count is not null and total_records > 0
             then round(100.0 * (total_records - duplicate_count) / total_records, 2) end as uniqueness_pct,
        case when column_name is null and orphaned_records is not null and total_records > 0
             then round(100.0 * (total_records - orphaned_records) / total_records, 2) end as consistency_pct
    from raw
),

scored as (
    select
        pct.*,
        case when is_required = 1 then completeness_pct end as scored_completeness,
        (case when is_required = 1 and completeness_pct is not null then 1 else 0 end
         + case when validity_pct is not null then 1 else 0 end
         + case when uniqueness_pct is not null then 1 else 0 end
         + case when consistency_pct is not null then 1 else 0 end) as components
    from pct
)

select
    '{{ invocation_id }}',
    cast('{{ today }}' as date),
    table_name,
    column_name,
    total_records,
    null_count,
    completeness_pct,
    invalid_count,
    validity_pct,
    duplicate_count,
    uniqueness_pct,
    orphaned_records,
    consistency_pct,
    freshness_hours,
    case when components = 0 then null
         else round((coalesce(scored_completeness, 0) + coalesce(validity_pct, 0) + coalesce(uniqueness_pct, 0)
                     + coalesce(consistency_pct, 0)) / components, 2) end as overall_dq_score,
    {{ dq_status("case when components = 0 then null else (coalesce(scored_completeness, 0) + coalesce(validity_pct, 0) + coalesce(uniqueness_pct, 0) + coalesce(consistency_pct, 0)) / components end") }} as dq_status,
    cast(current_timestamp as timestamp)
from scored
{% endmacro %}
