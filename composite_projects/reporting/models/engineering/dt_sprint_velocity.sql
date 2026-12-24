-- From sql_scripts/30_MODELS_DB/ENGINEERING/V033__dynamic_tables_wave1/V01607__DT_SPRINT_VELOCITY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('engineering' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH sprint_issues AS (
    SELECT
        fi.sprint_id,
        fi.sprint_name,
        fi.source_system,
        dr.team_name,
        COUNT(*)                                                AS total_issues,
        SUM(fi.story_points)                                    AS committed_points,
        SUM(CASE WHEN fi.is_resolved THEN fi.story_points ELSE 0 END) AS completed_points,
        COUNT(CASE WHEN fi.is_resolved THEN 1 END) AS resolved_count,
        COUNT(CASE WHEN fi.is_bug THEN 1 END) AS bug_count,
        COUNT(CASE WHEN fi.is_bug AND fi.is_resolved THEN 1 END) AS bugs_resolved,
        AVG(CASE WHEN fi.is_resolved THEN fi.cycle_time_days END) AS avg_cycle_time_days,
        AVG(CASE WHEN fi.is_bug AND fi.is_resolved THEN fi.cycle_time_days END) AS avg_bug_cycle_time_days,
        MIN(fi.created_at::DATE)                                AS sprint_start_date,
        MAX(fi.resolved_at::DATE)                               AS sprint_end_date,
        MAX(fi.record_updated_timestamp) AS record_updated_timestamp
    FROM {{ current_keys('fact_issue') }} AS fi
    LEFT JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr
        ON fi.repo_key = dr.repo_key
    WHERE
        fi.sprint_id IS NOT NULL
        AND fi.created_at::DATE >= {{ history_start('day') }}
    GROUP BY ALL
)

SELECT
    sprint_id,
    sprint_name,
    source_system,
    team_name,
    sprint_start_date,
    sprint_end_date,
    total_issues,
    committed_points,
    completed_points,
    resolved_count,
    bug_count,
    bugs_resolved,
    DIV0(completed_points, committed_points) * 100              AS completion_rate_pct,
    DIV0(bug_count, total_issues) * 100                         AS bug_ratio_pct,
    avg_cycle_time_days,
    avg_bug_cycle_time_days,
    record_updated_timestamp
FROM sprint_issues
WHERE team_name IS NOT NULL
