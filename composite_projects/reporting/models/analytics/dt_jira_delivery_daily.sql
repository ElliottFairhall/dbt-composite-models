-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01620__DT_JIRA_DELIVERY_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('engineering' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH daily_issues AS (
    SELECT
        fi.created_at::DATE                                     AS activity_date,
        dr.team_name,
        fi.source_system,
        COUNT(*)                                                AS issues_created,
        COUNT(CASE
            WHEN
                fi.is_resolved
                AND fi.resolved_at::DATE = fi.created_at::DATE THEN 1
        END) AS issues_resolved_same_day,
        SUM(fi.story_points)                                    AS story_points_created,
        SUM(CASE WHEN fi.is_bug THEN 1 ELSE 0 END) AS bugs_created,
        AVG(CASE WHEN fi.is_resolved THEN fi.cycle_time_days END) AS avg_cycle_time_days,
        AVG(CASE
            WHEN fi.is_resolved AND fi.priority = 'critical'
                THEN fi.cycle_time_days
        END)                   AS avg_critical_cycle_time_days
    FROM {{ current_keys('fact_issue') }} AS fi
    LEFT JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr ON fi.repo_key = dr.repo_key
    WHERE fi.created_at::DATE >= {{ history_start('day') }}
    GROUP BY ALL
),

daily_resolved AS (
    SELECT
        fi.resolved_at::DATE                                    AS activity_date,
        dr.team_name,
        fi.source_system,
        COUNT(*)                                                AS issues_resolved,
        SUM(fi.story_points)                                    AS story_points_completed,
        COUNT(CASE WHEN fi.is_bug THEN 1 END) AS bugs_resolved
    FROM {{ current_keys('fact_issue') }} AS fi
    LEFT JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr ON fi.repo_key = dr.repo_key
    WHERE
        fi.is_resolved = TRUE
        AND fi.resolved_at::DATE >= {{ history_start('day') }}
    GROUP BY ALL
),

keys AS (
    SELECT
        activity_date,
        team_name,
        source_system
    FROM daily_issues
    UNION DISTINCT
    SELECT
        activity_date,
        team_name,
        source_system
    FROM daily_resolved
)

SELECT
    k.activity_date,
    k.team_name,
    k.source_system,
    COALESCE(di.issues_created, 0)                              AS issues_created,
    COALESCE(dr.issues_resolved, 0)                             AS issues_resolved,
    COALESCE(di.story_points_created, 0)                        AS story_points_created,
    COALESCE(dr.story_points_completed, 0)                      AS story_points_completed,
    COALESCE(di.bugs_created, 0)                                AS bugs_created,
    COALESCE(dr.bugs_resolved, 0)                               AS bugs_resolved,
    di.avg_cycle_time_days,
    di.avg_critical_cycle_time_days,
    COALESCE(di.issues_created, 0) - COALESCE(dr.issues_resolved, 0) AS net_backlog_change,
    CURRENT_TIMESTAMP()                                         AS record_updated_timestamp
FROM keys AS k
LEFT JOIN daily_issues AS di
    ON
        di.activity_date = k.activity_date
        AND di.team_name IS NOT DISTINCT FROM k.team_name
        AND di.source_system = k.source_system
LEFT JOIN daily_resolved AS dr
    ON
        dr.activity_date = k.activity_date
        AND dr.team_name IS NOT DISTINCT FROM k.team_name
        AND dr.source_system = k.source_system
