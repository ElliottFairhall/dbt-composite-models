{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('workforce' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.PERIOD_START_DATE) AS DATE) AS MONTH_START_DATE,
    D0.ORG_UNIT_NAME,
    D1.CURRENCY_CODE,
    F.PLAN_VERSION,
    SUM(F.PLANNED_HEADCOUNT) AS PLANNED_HEADCOUNT,
    SUM(F.PLANNED_SALARY_COST) AS PLANNED_SALARY_COST
FROM {{ current_keys('fact_headcount_plan') }} AS F
LEFT JOIN {{ as_now('dim_org_unit', 'org_unit_key') }} AS D0
    ON F.ORG_UNIT_KEY = D0.VERSION_KEY
LEFT JOIN {{ as_now('dim_currency', 'currency_key') }} AS D1
    ON F.CURRENCY_KEY = D1.VERSION_KEY
GROUP BY 1, 2, 3, 4
