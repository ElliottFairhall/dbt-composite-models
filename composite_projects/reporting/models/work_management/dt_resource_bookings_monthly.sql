{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('work_management' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.PERIOD_START_DATE) AS DATE) AS MONTH_START_DATE,
    D0.PROJECT_NAME,
    F.BOOKING_STATUS,
    SUM(F.BOOKED_HOURS) AS BOOKED_HOURS
FROM {{ current_keys('fact_resource_booking') }} AS F
LEFT JOIN {{ pub('dim_project') }} AS D0
    ON F.PROJECT_KEY = D0.PROJECT_KEY
GROUP BY 1, 2, 3
