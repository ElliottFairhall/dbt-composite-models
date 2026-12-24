{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('workforce' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.START_DATE) AS DATE) AS MONTH_START_DATE,
    E.DEPARTMENT,
    LOWER(F.LEAVE_CATEGORY)                         AS LEAVE_CATEGORY,
    COUNT(*)                                        AS REQUEST_COUNT,
    COUNT(DISTINCT F.EMPLOYEE_KEY)                  AS PEOPLE_COUNT,
    SUM(F.DAYS_REQUESTED)                           AS DAYS_AWAY
FROM {{ current_keys('fact_leave_request') }} AS F
LEFT JOIN {{ as_now('dim_employee', 'employee_key') }} AS E
    ON F.EMPLOYEE_KEY = E.VERSION_KEY
WHERE LOWER(F.REQUEST_STATUS) = 'approved'
GROUP BY 1, 2, 3
