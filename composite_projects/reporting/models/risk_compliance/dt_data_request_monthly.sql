{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('risk_compliance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.RECEIVED_DATE) AS DATE)  AS MONTH_START_DATE,
    F.REQUEST_TYPE,
    COUNT(*)                    AS REQUEST_COUNT,
    SUM(CASE WHEN F.COMPLETED_DATE <= F.DUE_DATE THEN 1 ELSE 0 END) AS ON_TIME_COUNT,
    SUM(CASE WHEN F.COMPLETED_DATE IS NULL AND F.DUE_DATE < CURRENT_DATE() THEN 1 ELSE 0 END) AS OVERDUE_COUNT
FROM {{ current_keys('fact_data_request') }} AS F
GROUP BY 1, 2
