-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01622__DT_INCIDENT_METRICS_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('engineering' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH incident_base AS (
    SELECT
        DATE_TRUNC('month', fi.created_at::DATE)                AS report_month,
        dr.team_name,
        fi.source_system,
        fi.incident_severity,
        fi.is_resolved,
        fi.cycle_time_days * 24                                 AS resolution_hours,
        fi.issue_key_display
    FROM {{ current_keys('fact_issue') }} AS fi
    LEFT JOIN {{ source('pub_engineering', 'dim_repository') }} AS dr ON fi.repo_key = dr.repo_key
    WHERE
        fi.is_incident = TRUE
        AND fi.created_at::DATE >= {{ history_start('month') }}
),

monthly_summary AS (
    SELECT
        report_month,
        team_name,
        source_system,
        COUNT(*)                                                AS total_incidents,
        COUNT(CASE WHEN incident_severity = 'P1' THEN 1 END) AS p1_count,
        COUNT(CASE WHEN incident_severity = 'P2' THEN 1 END) AS p2_count,
        COUNT(CASE WHEN incident_severity = 'P3' THEN 1 END) AS p3_count,
        COUNT(CASE WHEN incident_severity = 'P4' THEN 1 END) AS p4_count,
        COUNT(CASE WHEN is_resolved THEN 1 END) AS resolved_count,
        AVG(CASE WHEN is_resolved THEN resolution_hours END)   AS mttr_hours,
        AVG(CASE
            WHEN is_resolved AND incident_severity IN ('P1', 'P2')
                THEN resolution_hours
        END)                    AS mttr_p1p2_hours
    FROM incident_base
    GROUP BY ALL
)

SELECT
    m.report_month,
    m.team_name,
    m.source_system,
    m.total_incidents,
    m.p1_count,
    m.p2_count,
    m.p3_count,
    m.p4_count,
    m.resolved_count,
    m.total_incidents - m.resolved_count                        AS open_incidents,
    DIV0(m.resolved_count, m.total_incidents) * 100             AS resolution_rate_pct,
    m.mttr_hours,
    m.mttr_p1p2_hours,
    p.total_incidents                                           AS prior_month_incidents,
    DIV0(m.total_incidents - p.total_incidents, p.total_incidents) * 100 AS incident_growth_pct,
    CURRENT_TIMESTAMP()                                         AS record_updated_timestamp
FROM monthly_summary AS m
-- the calendar month before, which has no row if it had no incidents
LEFT JOIN monthly_summary AS p
    ON
        p.report_month = DATEADD('month', -1, m.report_month)
        AND p.team_name IS NOT DISTINCT FROM m.team_name
        AND p.source_system = m.source_system
