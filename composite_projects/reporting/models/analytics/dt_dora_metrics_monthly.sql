-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01621__DT_DORA_METRICS_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('engineering' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH monthly_deploys AS (
    SELECT
        DATE_TRUNC('month', fd.deployed_at::DATE)               AS report_month,
        dr.team_name,
        fd.source_system,
        COUNT(CASE WHEN fd.is_production THEN 1 END) AS prod_deployments,
        COUNT(CASE WHEN fd.is_production AND fd.is_success THEN 1 END) AS prod_success,
        COUNT(CASE WHEN fd.is_production AND NOT fd.is_success THEN 1 END) AS prod_failures,
        COUNT(CASE WHEN fd.rollback_flag THEN 1 END) AS rollbacks
    FROM {{ live('fact_deployment') }} AS fd
    LEFT JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr ON fd.repo_key = dr.repo_key
    WHERE fd.deployed_at::DATE >= {{ history_start('month') }}
    GROUP BY ALL
),

monthly_lead_time AS (
    SELECT
        DATE_TRUNC('month', fp.merged_at::DATE)                 AS report_month,
        dr.team_name,
        fp.source_system,
        PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY fp.cycle_time_hours) AS lead_time_p50_hours,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY fp.cycle_time_hours) AS lead_time_p75_hours,
        PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY fp.cycle_time_hours) AS lead_time_p90_hours,
        COUNT(*)                                                AS prs_merged
    FROM {{ current_keys('fact_pull_request') }} AS fp
    LEFT JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr ON fp.repo_key = dr.repo_key
    WHERE
        fp.status = 'merged'
        AND fp.merged_at::DATE >= {{ history_start('month') }}
    GROUP BY ALL
),

monthly_mttr AS (
    SELECT
        DATE_TRUNC('month', fi.resolved_at::DATE)               AS report_month,
        dr.team_name,
        fi.source_system,
        COUNT(*)                                                AS incidents_resolved,
        AVG(fi.cycle_time_days * 24)                            AS mttr_hours
    FROM {{ current_keys('fact_issue') }} AS fi
    LEFT JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr ON fi.repo_key = dr.repo_key
    WHERE
        fi.is_incident = TRUE
        AND fi.is_resolved = TRUE
        AND fi.resolved_at::DATE >= {{ history_start('month') }}
    GROUP BY ALL
),

keys AS (
    SELECT
        report_month,
        team_name,
        source_system
    FROM monthly_deploys
    UNION DISTINCT
    SELECT
        report_month,
        team_name,
        source_system
    FROM monthly_lead_time
    UNION DISTINCT
    SELECT
        report_month,
        team_name,
        source_system
    FROM monthly_mttr
)

SELECT
    k.report_month,
    k.team_name,
    k.source_system,
    COALESCE(md.prod_deployments, 0)                            AS prod_deployments,
    COALESCE(md.prod_success, 0)                                AS prod_success,
    COALESCE(md.prod_failures, 0)                               AS prod_failures,
    COALESCE(md.rollbacks, 0)                                   AS rollbacks,
    DIV0(md.prod_failures, md.prod_deployments) * 100           AS change_failure_rate_pct,
    lt.lead_time_p50_hours,
    lt.lead_time_p75_hours,
    lt.lead_time_p90_hours,
    COALESCE(lt.prs_merged, 0)                                  AS prs_merged,
    COALESCE(mt.incidents_resolved, 0)                          AS incidents_resolved,
    mt.mttr_hours,
    CURRENT_TIMESTAMP()                                         AS record_updated_timestamp
FROM keys AS k
LEFT JOIN monthly_deploys AS md
    ON
        md.report_month = k.report_month
        AND md.team_name IS NOT DISTINCT FROM k.team_name
        AND md.source_system = k.source_system
LEFT JOIN monthly_lead_time AS lt
    ON
        lt.report_month = k.report_month
        AND lt.team_name IS NOT DISTINCT FROM k.team_name
        AND lt.source_system = k.source_system
LEFT JOIN monthly_mttr AS mt
    ON
        mt.report_month = k.report_month
        AND mt.team_name IS NOT DISTINCT FROM k.team_name
        AND mt.source_system = k.source_system
