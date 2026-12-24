-- From sql_scripts/30_MODELS_DB/ENGINEERING/V033__dynamic_tables_wave1/V01606__DT_DORA_METRICS_WEEKLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('engineering' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH weekly_deployments AS (
    SELECT
        DATE_TRUNC('week', fd.deployed_at::DATE)                AS week_start,
        dr.team_name,
        fd.source_system,
        COUNT(*)                                                AS total_deployments,
        COUNT(CASE WHEN fd.is_production AND fd.is_success THEN 1 END) AS successful_prod_deploys,
        COUNT(CASE WHEN fd.is_production AND NOT fd.is_success THEN 1 END) AS failed_prod_deploys,
        COUNT(CASE WHEN fd.rollback_flag THEN 1 END) AS rollback_count
    FROM {{ live('fact_deployment') }} AS fd
    LEFT JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr
        ON fd.repo_key = dr.repo_key
    WHERE fd.deployed_at::DATE >= {{ history_start('week') }}
    GROUP BY ALL
),

weekly_prs AS (
    SELECT
        DATE_TRUNC('week', fp.created_at::DATE)                 AS week_start,
        dr.team_name,
        fp.source_system,
        AVG(fp.cycle_time_hours)                                AS avg_pr_cycle_time_hours,
        AVG(fp.time_to_first_review_hours)                      AS avg_time_to_first_review_hours,
        COUNT(CASE WHEN fp.status = 'merged' THEN 1 END) AS prs_merged
    FROM {{ current_keys('fact_pull_request') }} AS fp
    LEFT JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr
        ON fp.repo_key = dr.repo_key
    WHERE fp.created_at::DATE >= {{ history_start('week') }}
    GROUP BY ALL
),

weekly_incidents AS (
    SELECT
        DATE_TRUNC('week', fi.created_at::DATE)                 AS week_start,
        dr.team_name,
        fi.source_system,
        COUNT(CASE WHEN fi.is_incident THEN 1 END) AS incident_count,
        AVG(CASE
            WHEN fi.is_incident AND fi.is_resolved
                THEN fi.cycle_time_days * 24
        END)              AS avg_mttr_hours
    FROM {{ current_keys('fact_issue') }} AS fi
    LEFT JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr
        ON fi.repo_key = dr.repo_key
    WHERE fi.created_at::DATE >= {{ history_start('week') }}
    GROUP BY ALL
),

keys AS (
    SELECT
        week_start,
        team_name,
        source_system
    FROM weekly_deployments
    UNION DISTINCT
    SELECT
        week_start,
        team_name,
        source_system
    FROM weekly_prs
    UNION DISTINCT
    SELECT
        week_start,
        team_name,
        source_system
    FROM weekly_incidents
)

SELECT
    k.week_start,
    k.team_name,
    k.source_system,
    COALESCE(wd.total_deployments, 0)                           AS total_deployments,
    COALESCE(wd.successful_prod_deploys, 0)                     AS successful_prod_deploys,
    COALESCE(wd.failed_prod_deploys, 0)                         AS failed_prod_deploys,
    COALESCE(wd.rollback_count, 0)                              AS rollback_count,
    DIV0(wd.failed_prod_deploys, wd.successful_prod_deploys + wd.failed_prod_deploys) * 100 AS change_failure_rate_pct,
    wp.avg_pr_cycle_time_hours                                  AS avg_lead_time_hours,
    wp.avg_time_to_first_review_hours,
    COALESCE(wp.prs_merged, 0)                                  AS prs_merged,
    COALESCE(wi.incident_count, 0)                              AS incident_count,
    wi.avg_mttr_hours,
    CURRENT_TIMESTAMP()                                         AS record_updated_timestamp
FROM keys AS k
LEFT JOIN weekly_deployments AS wd
    ON
        wd.week_start = k.week_start
        AND wd.team_name IS NOT DISTINCT FROM k.team_name
        AND wd.source_system = k.source_system
LEFT JOIN weekly_prs AS wp
    ON
        wp.week_start = k.week_start
        AND wp.team_name IS NOT DISTINCT FROM k.team_name
        AND wp.source_system = k.source_system
LEFT JOIN weekly_incidents AS wi
    ON
        wi.week_start = k.week_start
        AND wi.team_name IS NOT DISTINCT FROM k.team_name
        AND wi.source_system = k.source_system
