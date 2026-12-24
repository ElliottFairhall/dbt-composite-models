{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('engineering' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.DETECTED_AT) AS DATE)  AS MONTH_START_DATE,
    S.SERVICE_NAME,
    F.SEVERITY,
    COUNT(*)                    AS INCIDENT_COUNT,
    SUM(CASE WHEN F.RESOLVED_AT IS NULL THEN 1 ELSE 0 END) AS OPEN_COUNT,
    AVG(F.MINUTES_TO_RESOLVE)   AS AVG_MINUTES_TO_RESOLVE,
    SUM(CASE WHEN F.MINUTES_TO_RESOLVE <= F.RESOLUTION_TARGET_MINUTES THEN 1 ELSE 0 END) AS WITHIN_TARGET_COUNT
FROM {{ current_keys('fact_incident') }} AS F
LEFT JOIN {{ as_now('dim_service', 'service_key') }} AS S
    ON F.SERVICE_KEY = S.VERSION_KEY
GROUP BY 1, 2, 3
