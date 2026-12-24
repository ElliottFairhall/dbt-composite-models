{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('workforce' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.INCIDENT_DATE) AS DATE) AS MONTH_START_DATE,
    D0.LOCATION_NAME,
    F.SEVERITY,
    COUNT(*) AS INCIDENT_COUNT,
    SUM(CASE WHEN F.IS_REPORTABLE THEN 1 ELSE 0 END) AS REPORTABLE_COUNT,
    SUM(F.DAYS_LOST) AS DAYS_LOST
FROM {{ current_keys('fact_safety_incident') }} AS F
LEFT JOIN {{ as_now('dim_location', 'location_key') }} AS D0
    ON F.LOCATION_KEY = D0.VERSION_KEY
GROUP BY 1, 2, 3
