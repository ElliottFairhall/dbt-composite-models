-- From sql_scripts/30_MODELS_DB/METADATA/V033__dynamic_tables_wave1/V00296__DT_ALERT_SUMMARY.sql
{{ config(
    enabled=var('reporting', true),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='15 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    FA.ALERT_TYPE,
    FA.SEVERITY,
    FA.STATUS,
    FA.OWNER_TEAM,
    DATE_TRUNC('DAY', FA.RECORD_CREATED_TIMESTAMP) AS ALERT_DATE,
    COUNT(*) AS ALERT_COUNT,
    SUM(CASE WHEN FA.STATUS = 'Resolved' THEN 1 ELSE 0 END) AS RESOLVED_COUNT,
    SUM(CASE WHEN FA.STATUS NOT IN ('Resolved', 'Suppressed') THEN 1 ELSE 0 END)
        AS OPEN_COUNT,
    SUM(CASE WHEN FA.SEVERITY = 'Critical' THEN 1 ELSE 0 END) AS CRITICAL_COUNT,
    COUNT(DISTINCT FA.RELATED_PIPELINE_RUN_KEY) AS DISTINCT_PIPELINES_IMPACTED
FROM {{ source('pub_metadata', 'fact_alert') }} AS FA
GROUP BY
    DATE_TRUNC('DAY', FA.RECORD_CREATED_TIMESTAMP),
    FA.ALERT_TYPE,
    FA.SEVERITY,
    FA.STATUS,
    FA.OWNER_TEAM
