-- From sql_scripts/30_MODELS_DB/ENGINEERING/V039__views_wave1/V01608__VW_ENGINEERING_TEAM_SCORECARD.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('engineering' in var('domains'))),
    materialized='view'
) }}

WITH teams AS (
    SELECT DISTINCT
        team_name,
        source_system
    FROM {{ live('dim_repository') }}
    WHERE
        team_name IS NOT NULL
        AND is_active = TRUE
),

pr_metrics AS (
    SELECT
        dr.team_name,
        fp.source_system,
        COUNT(*)                                                AS total_prs,
        COUNT(CASE WHEN fp.status = 'merged' THEN 1 END) AS prs_merged,
        AVG(fp.cycle_time_hours)                                AS avg_cycle_time_hours,
        AVG(fp.time_to_first_review_hours)                      AS avg_time_to_first_review_hours
    FROM {{ current_keys('fact_pull_request') }} AS fp
    INNER JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr ON fp.repo_key = dr.repo_key
    WHERE fp.created_at::DATE >= DATEADD('day', -30, CURRENT_DATE())
    GROUP BY dr.team_name, fp.source_system
),

deploy_metrics AS (
    SELECT
        dr.team_name,
        fd.source_system,
        COUNT(CASE WHEN fd.is_production THEN 1 END) AS prod_deployments,
        COUNT(CASE WHEN fd.is_production AND NOT fd.is_success THEN 1 END) AS prod_failures,
        COUNT(CASE WHEN fd.rollback_flag THEN 1 END) AS rollbacks
    FROM {{ live('fact_deployment') }} AS fd
    INNER JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr ON fd.repo_key = dr.repo_key
    WHERE fd.deployed_at::DATE >= DATEADD('day', -30, CURRENT_DATE())
    GROUP BY dr.team_name, fd.source_system
),

issue_metrics AS (
    SELECT
        dr.team_name,
        fi.source_system,
        COUNT(CASE WHEN NOT fi.is_resolved AND fi.is_bug THEN 1 END) AS open_bugs,
        COUNT(CASE WHEN fi.is_incident THEN 1 END) AS incidents,
        AVG(CASE
            WHEN fi.is_incident AND fi.is_resolved
                THEN fi.cycle_time_days * 24
        END)              AS avg_mttr_hours
    FROM {{ current_keys('fact_issue') }} AS fi
    INNER JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr ON fi.repo_key = dr.repo_key
    WHERE fi.created_at::DATE >= DATEADD('day', -30, CURRENT_DATE())
    GROUP BY dr.team_name, fi.source_system
)

SELECT
    t.team_name,
    t.source_system,
    COALESCE(pm.total_prs, 0)                                   AS total_prs,
    COALESCE(pm.prs_merged, 0)                                  AS prs_merged,
    pm.avg_cycle_time_hours,
    pm.avg_time_to_first_review_hours,
    COALESCE(dm.prod_deployments, 0)                            AS prod_deployments,
    DIV0(dm.prod_failures, dm.prod_deployments) * 100           AS change_failure_rate_pct,
    COALESCE(dm.rollbacks, 0)                                   AS rollbacks,
    COALESCE(im.open_bugs, 0)                                   AS open_bugs,
    COALESCE(im.incidents, 0)                                   AS incidents,
    im.avg_mttr_hours,
    CURRENT_TIMESTAMP()                                         AS record_updated_timestamp
FROM teams AS t
LEFT JOIN pr_metrics AS pm
    ON
        pm.team_name = t.team_name
        AND pm.source_system = t.source_system
LEFT JOIN deploy_metrics AS dm
    ON
        dm.team_name = t.team_name
        AND dm.source_system = t.source_system
LEFT JOIN issue_metrics AS im
    ON
        im.team_name = t.team_name
        AND im.source_system = t.source_system
