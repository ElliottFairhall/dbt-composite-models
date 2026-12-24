{{ config(materialized='table') }}

{#- Who ran which report, from Snowflake's ACCOUNT_USAGE views. Needs IMPORTED PRIVILEGES on the SNOWFLAKE database for
    the role that runs dbt, and an Enterprise edition account (ACCESS_HISTORY). The views lag by up to three hours.
    DuckDB has no equivalent, so there the table is empty. -#}
{#- The reports are in another project, so their names come from the `reports` variable, which generate_projects.py
    writes from the files. A report that is switched off is listed too; it is simply never used. -#}
{%- set reports = [] -%}
{%- for report in var('reports', []) -%}
    {%- do reports.append({'name': report.name, 'kind': report.kind, 'fqn': (target.database ~ '.' ~ (report.schema if domain_schemas_on() else target.schema) ~ '.' ~ report.name) | upper}) -%}
{%- endfor -%}

{% if target.type == 'snowflake' and reports %}
with report_objects as (
    {% for r in reports -%}
    select '{{ r.fqn }}' as object_name, '{{ r.name }}' as report_name, '{{ r.kind }}' as report_type
    {{ 'union all' if not loop.last }}
    {% endfor %}
),

touched as (
    select
        a.query_id,
        o.report_name,
        o.report_type
    from snowflake.account_usage.access_history as a,
        lateral flatten(input => a.direct_objects_accessed) as f
    inner join report_objects as o on o.object_name = upper(f.value:objectName::string)
    where a.query_start_time >= dateadd('day', -{{ var('report_usage_days', 30) }}, current_timestamp())
)

select
    md5(t.query_id || '|' || t.report_name) as report_usage_key,
    t.report_name,
    t.report_type,
    t.report_name as view_name,
    q.user_name,
    q.role_name as user_role,
    cast(null as varchar) as business_unit_id,
    cast(q.start_time as timestamp_ntz) as execution_timestamp,
    q.rows_produced as rows_returned,
    q.total_elapsed_time as duration_ms,
    case q.execution_status when 'SUCCESS' then 'Success' else 'Failed' end as status,
    q.error_message,
    'snowflake_account_usage' as source_system,
    cast(q.start_time as timestamp_ntz) as record_created_timestamp
from touched as t
inner join snowflake.account_usage.query_history as q on q.query_id = t.query_id
{% else %}
    select
        cast(null as varchar) as report_usage_key,
        cast(null as varchar) as report_name,
        cast(null as varchar) as report_type,
        cast(null as varchar) as view_name,
        cast(null as varchar) as user_name,
        cast(null as varchar) as user_role,
        cast(null as varchar) as business_unit_id,
        cast(null as timestamp) as execution_timestamp,
        cast(null as bigint) as rows_returned,
        cast(null as bigint) as duration_ms,
        cast(null as varchar) as status,
        cast(null as varchar) as error_message,
        cast(null as varchar) as source_system,
        cast(null as timestamp) as record_created_timestamp
    where 1 = 0
{% endif %}
