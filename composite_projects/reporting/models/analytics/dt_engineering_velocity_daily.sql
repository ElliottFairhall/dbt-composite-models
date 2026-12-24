-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01619__DT_ENGINEERING_VELOCITY_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('engineering' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH daily_prs AS (
    SELECT
        fp.created_at::DATE                                     AS activity_date,
        dr.team_name,
        fp.source_system,
        COUNT(*)                                                AS total_prs,
        COUNT(CASE WHEN fp.status = 'merged' THEN 1 END) AS prs_merged,
        AVG(CASE WHEN fp.status = 'merged' THEN fp.cycle_time_hours END) AS avg_merge_cycle_time_hours,
        AVG(fp.time_to_first_review_hours)                      AS avg_time_to_first_review_hours,
        SUM(CASE WHEN fp.status = 'merged' THEN fp.lines_added + fp.lines_removed ELSE 0 END) AS total_lines_changed,
        MAX(fp.record_updated_timestamp) AS record_updated_timestamp
    FROM {{ current_keys('fact_pull_request') }} AS fp
    LEFT JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr ON fp.repo_key = dr.repo_key
    WHERE fp.created_at::DATE >= {{ history_start('day') }}
    GROUP BY ALL
),

daily_deploys AS (
    SELECT
        fd.deployed_at::DATE                                    AS activity_date,
        dr.team_name,
        fd.source_system,
        COUNT(*)                                                AS total_deployments,
        COUNT(CASE WHEN fd.is_production THEN 1 END) AS prod_deployments,
        COUNT(CASE WHEN fd.is_production AND fd.is_success THEN 1 END) AS prod_success,
        COUNT(CASE WHEN fd.is_production AND NOT fd.is_success THEN 1 END) AS prod_failures,
        COUNT(CASE WHEN fd.rollback_flag THEN 1 END) AS rollbacks,
        MAX(fd.record_updated_timestamp) AS record_updated_timestamp
    FROM {{ live('fact_deployment') }} AS fd
    LEFT JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr ON fd.repo_key = dr.repo_key
    WHERE fd.deployed_at::DATE >= {{ history_start('day') }}
    GROUP BY ALL
)

SELECT
    COALESCE(dp.activity_date, dd.activity_date)                AS activity_date,
    COALESCE(dp.team_name, dd.team_name)                        AS team_name,
    COALESCE(dp.source_system, dd.source_system)                AS source_system,
    COALESCE(dp.total_prs, 0)                                   AS total_prs,
    COALESCE(dp.prs_merged, 0)                                  AS prs_merged,
    dp.avg_merge_cycle_time_hours,
    dp.avg_time_to_first_review_hours,
    COALESCE(dp.total_lines_changed, 0)                         AS total_lines_changed,
    COALESCE(dd.total_deployments, 0)                           AS total_deployments,
    COALESCE(dd.prod_deployments, 0)                            AS prod_deployments,
    COALESCE(dd.prod_success, 0)                                AS prod_success,
    COALESCE(dd.prod_failures, 0)                               AS prod_failures,
    DIV0(dd.prod_failures, dd.prod_deployments) * 100           AS change_failure_rate_pct,
    COALESCE(dd.rollbacks, 0)                                   AS rollbacks,
    GREATEST(COALESCE(dp.record_updated_timestamp, dd.record_updated_timestamp), COALESCE(dd.record_updated_timestamp, dp.record_updated_timestamp))                                         AS record_updated_timestamp
FROM daily_prs AS dp
FULL OUTER JOIN daily_deploys AS dd
    ON
        dd.activity_date = dp.activity_date
        AND dd.team_name = dp.team_name
        AND dd.source_system = dp.source_system
