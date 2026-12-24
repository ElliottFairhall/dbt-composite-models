{#-
    Decide which dbt tables are worth handing to Snowflake's automatic clustering.

    Report only (default):   dbt run-operation auto_cluster_review
    Apply to candidates:     dbt run-operation auto_cluster_review --args '{apply: true}'

    Looks at persistent models (not views or full-rebuild tables) and judges each on
    size, how often it is queried, how well queries already skip partitions, how
    selective they are, and how much of the table changes each day.

    The account bootstrap grants DBT_ROLE the history views it reads
    (SNOWFLAKE.USAGE_VIEWER). Those views lag by up to 6 hours, so run this daily or weekly, not after a build.
    The limits are starting judgements, not Snowflake guidance; override with the
    auto_clustering var, e.g. {auto_clustering: {min_gb: 1000}}.
-#}

{% macro cluster_limits() %}
    {%- set limits = {
        'days': 14,
        'min_gb': 500,
        'min_queries': 100,
        'min_scanned_share': 0.5,
        'max_matched_share': 0.1,
        'max_daily_churn': 0.2,
    } -%}
    {%- do limits.update(var('auto_clustering', {})) -%}
    {{ return(limits) }}
{% endmacro %}


{% macro cluster_verdict(stats, limits) %}
    {#- The first test a table fails explains why it is left alone. -#}
    {%- set partitions = stats.partitions_scanned + stats.partitions_pruned -%}
    {%- set gb = stats.bytes / 1073741824 -%}
    {%- if stats.is_auto == 'YES' -%}
        {{ return(['on auto', 'spent ' ~ (stats.credits | round(2)) ~ ' credits in the window']) }}
    {%- elif stats.clustering_key -%}
        {{ return(['manual key', 'left as chosen']) }}
    {%- elif gb < limits.min_gb -%}
        {{ return(['skip', 'small: ' ~ (gb | round(1)) ~ ' GB']) }}
    {%- elif stats.queries < limits.min_queries or partitions == 0 -%}
        {{ return(['skip', 'rarely queried: ' ~ stats.queries ~ ' queries']) }}
    {%- elif stats.partitions_scanned / partitions < limits.min_scanned_share -%}
        {{ return(['skip', 'queries already skip most partitions']) }}
    {%- elif stats.rows_scanned and stats.rows_matched / stats.rows_scanned > limits.max_matched_share -%}
        {{ return(['skip', 'queries need most of the rows they read']) }}
    {%- elif stats.row_count and stats.rows_changed / stats.row_count / limits.days > limits.max_daily_churn -%}
        {{ return(['skip', 'changes too much: reclustering would be costly']) }}
    {%- endif -%}
    {{ return(['candidate', (gb | round(1)) ~ ' GB, ' ~ stats.queries ~ ' queries, scans '
        ~ ((100 * stats.partitions_scanned / partitions) | round | int) ~ '% of partitions']) }}
{% endmacro %}


{% macro cluster_stats_sql(database, schemas, days) %}
    {#- One row per table. Each history view is summed first so the joins cannot fan out. -#}
    {%- set names = "'" ~ schemas | map('upper') | join("', '") ~ "'" -%}
    {%- set since = 'dateadd(day, -' ~ days ~ ', current_timestamp())' -%}
    with pruning as (
        select
            schema_name,
            table_name,
            sum(num_queries) as queries,
            sum(partitions_scanned) as partitions_scanned,
            sum(partitions_pruned) as partitions_pruned,
            sum(rows_scanned) as rows_scanned,
            sum(rows_matched) as rows_matched
        from snowflake.account_usage.table_query_pruning_history
        where database_name = '{{ database | upper }}'
          and schema_name in ({{ names }})
          and interval_start_time >= {{ since }}
        group by schema_name, table_name
    ),

    changes as (
        select
            schema_name,
            table_name,
            sum(rows_added + rows_removed + rows_updated) as rows_changed
        from snowflake.account_usage.table_dml_history
        where database_name = '{{ database | upper }}'
          and schema_name in ({{ names }})
          and start_time >= {{ since }}
        group by schema_name, table_name
    ),

    spend as (
        select
            schema_name,
            table_name,
            sum(credits_used) as credits
        from snowflake.account_usage.automatic_clustering_history
        where database_name = '{{ database | upper }}'
          and schema_name in ({{ names }})
          and start_time >= {{ since }}
        group by schema_name, table_name
    )

    select
        t.table_schema,
        t.table_name,
        coalesce(t.bytes, 0) as bytes,
        coalesce(t.row_count, 0) as row_count,
        t.clustering_key,
        t.is_cluster_by_auto as is_auto,
        coalesce(p.queries, 0) as queries,
        coalesce(p.partitions_scanned, 0) as partitions_scanned,
        coalesce(p.partitions_pruned, 0) as partitions_pruned,
        coalesce(p.rows_scanned, 0) as rows_scanned,
        coalesce(p.rows_matched, 0) as rows_matched,
        coalesce(c.rows_changed, 0) as rows_changed,
        coalesce(s.credits, 0) as credits
    from {{ database }}.information_schema.tables as t
    left join pruning as p
        on t.table_schema = p.schema_name and t.table_name = p.table_name
    left join changes as c
        on t.table_schema = c.schema_name and t.table_name = c.table_name
    left join spend as s
        on t.table_schema = s.schema_name and t.table_name = s.table_name
    where t.table_schema in ({{ names }})
{% endmacro %}


{% macro persistent_models() %}
    {#- Models that keep their table between runs, keyed DATABASE.SCHEMA.NAME. -#}
    {%- set found = {} -%}
    {%- for node in graph.nodes.values() -%}
        {%- if node.resource_type == 'model'
              and node.config.materialized not in ['view', 'table', 'dynamic_table', 'ephemeral'] -%}
            {%- set key = (node.database ~ '.' ~ node.schema ~ '.' ~ node.alias) | upper -%}
            {%- do found.update({key: node}) -%}
        {%- endif -%}
    {%- endfor -%}
    {{ return(found) }}
{% endmacro %}


{% macro auto_cluster_review(apply=false) %}
    {%- if target.type != 'snowflake' -%}
        {%- do log('auto_cluster_review needs a Snowflake target; nothing to do.', info=true) -%}
        {{ return('') }}
    {%- endif -%}

    {%- set limits = cluster_limits() -%}
    {%- set models = persistent_models() -%}
    {%- set places = {} -%}
    {%- for node in models.values() -%}
        {%- set schemas = places.setdefault(node.database, []) -%}
        {%- if node.schema not in schemas -%}{%- do schemas.append(node.schema) -%}{%- endif -%}
    {%- endfor -%}

    {%- for database, schemas in places.items() -%}
        {%- for row in run_query(cluster_stats_sql(database, schemas, limits.days)).rows -%}
            {%- set name = (database ~ '.' ~ row[0] ~ '.' ~ row[1]) | upper -%}
            {%- if name in models -%}
                {%- set verdict = cluster_verdict({
                    'bytes': row[2], 'row_count': row[3], 'clustering_key': row[4],
                    'is_auto': row[5], 'queries': row[6], 'partitions_scanned': row[7],
                    'partitions_pruned': row[8], 'rows_scanned': row[9],
                    'rows_matched': row[10], 'rows_changed': row[11], 'credits': row[12],
                }, limits) -%}
                {%- do log(verdict[0] ~ ' | ' ~ name ~ ' | ' ~ verdict[1], info=true) -%}
                {%- if apply and verdict[0] == 'candidate' -%}
                    {%- do run_query('alter table ' ~ name ~ ' cluster by auto') -%}
                    {%- do log('applied | ' ~ name, info=true) -%}
                {%- endif -%}
            {%- endif -%}
        {%- endfor -%}
    {%- endfor -%}
{% endmacro %}
