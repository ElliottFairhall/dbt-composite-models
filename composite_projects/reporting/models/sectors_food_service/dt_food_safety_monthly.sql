{{ config(
    enabled=var('reporting', true)
        and (var('sectors', none) is none or 'food_service' in var('sectors'))
        and (var('domains', none) is none or ('orders' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.CHECKED_AT) AS DATE) AS MONTH_START_DATE,
    D0.LOCATION_NAME,
    F.CHECK_TYPE,
    COUNT(*) AS CHECK_COUNT,
    SUM(CASE WHEN NOT F.IS_PASSED THEN 1 ELSE 0 END) AS FAILED_COUNT
FROM {{ current_keys('fact_food_safety_check') }} AS F
LEFT JOIN {{ as_now('dim_location', 'location_key') }} AS D0
    ON F.LOCATION_KEY = D0.VERSION_KEY
GROUP BY 1, 2, 3
