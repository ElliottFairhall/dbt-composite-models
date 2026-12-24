-- From sql_scripts/30_MODELS_DB/METADATA/V033__dynamic_tables_wave1/V00297__DT_PIPELINE_HEALTH.sql
{{ config(
    enabled=var('reporting', true),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='15 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    FPR.PIPELINE_NAME,
    FPR.TRIGGER_TYPE,
    DATE_TRUNC('DAY', FPR.START_TIMESTAMP) AS RUN_DATE,
    COUNT(*) AS RUN_COUNT,
    SUM(CASE WHEN FPR.STATUS = 'Success' THEN 1 ELSE 0 END) AS SUCCESS_COUNT,
    SUM(CASE WHEN FPR.STATUS = 'Failed' THEN 1 ELSE 0 END) AS FAILURE_COUNT,
    SUM(CASE WHEN FPR.STATUS = 'Skipped' THEN 1 ELSE 0 END) AS SKIPPED_COUNT,
    SUM(CASE WHEN FPR.STATUS = 'Success' THEN 1 ELSE 0 END)
    / NULLIF(SUM(CASE WHEN FPR.STATUS IN ('Success', 'Failed') THEN 1 ELSE 0 END), 0) AS SUCCESS_RATE,
    AVG(DATEDIFF('second', FPR.START_TIMESTAMP, FPR.END_TIMESTAMP)) AS AVG_DURATION_SECONDS,
    MAX(DATEDIFF('second', FPR.START_TIMESTAMP, FPR.END_TIMESTAMP)) AS MAX_DURATION_SECONDS,
    SUM(FPR.ROWS_PROCESSED) AS ROWS_PROCESSED,
    AVG(FPR.ROWS_PROCESSED) AS AVG_ROWS_PROCESSED,
    SUM(FPR.ROWS_INSERTED) AS ROWS_INSERTED,
    SUM(FPR.ROWS_UPDATED) AS ROWS_UPDATED,
    SUM(FPR.ROWS_DELETED) AS ROWS_DELETED
FROM {{ source('pub_metadata', 'fact_pipeline_run') }} AS FPR
GROUP BY
    DATE_TRUNC('DAY', FPR.START_TIMESTAMP),
    FPR.PIPELINE_NAME,
    FPR.TRIGGER_TYPE
