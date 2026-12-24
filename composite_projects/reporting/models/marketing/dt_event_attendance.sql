{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('marketing' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.EVENT_DATE) AS DATE) AS MONTH_START_DATE,
    F.EVENT_NAME,
    F.EVENT_FORMAT,
    COUNT(*) AS REGISTERED_COUNT,
    SUM(CASE WHEN F.HAS_ATTENDED THEN 1 ELSE 0 END) AS ATTENDED_COUNT
FROM {{ current_keys('fact_event_registration') }} AS F
GROUP BY 1, 2, 3
