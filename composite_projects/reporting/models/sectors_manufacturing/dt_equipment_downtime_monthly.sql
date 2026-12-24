{{ config(
    enabled=var('reporting', true)
        and (var('sectors', none) is none or 'manufacturing' in var('sectors'))
        and (var('domains', none) is none or ('supply_chain' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.OPENED_DATE) AS DATE) AS MONTH_START_DATE,
    D0.EQUIPMENT_NAME,
    D1.CURRENCY_CODE,
    F.JOB_TYPE,
    COUNT(*) AS JOB_COUNT,
    SUM(F.DOWNTIME_HOURS) AS DOWNTIME_HOURS,
    SUM(F.PARTS_COST) AS PARTS_COST
FROM {{ current_keys('fact_maintenance_job') }} AS F
LEFT JOIN {{ as_now('dim_equipment', 'equipment_key') }} AS D0
    ON F.EQUIPMENT_KEY = D0.VERSION_KEY
LEFT JOIN {{ as_now('dim_currency', 'currency_key') }} AS D1
    ON F.CURRENCY_KEY = D1.VERSION_KEY
GROUP BY 1, 2, 3, 4
