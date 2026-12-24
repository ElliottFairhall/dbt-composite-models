{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.RECOGNITION_DATE) AS DATE)                   AS MONTH_START_DATE,
    E.LEGAL_ENTITY_NAME,
    C.CURRENCY_CODE,
    SUM(F.SCHEDULED_AMOUNT)                                                 AS SCHEDULED_AMOUNT,
    SUM(CASE WHEN F.IS_RECOGNISED THEN F.SCHEDULED_AMOUNT ELSE 0 END)       AS RECOGNISED_AMOUNT,
    SUM(CASE WHEN F.IS_RECOGNISED THEN 0 ELSE F.SCHEDULED_AMOUNT END)       AS DEFERRED_AMOUNT
FROM {{ current_keys('fact_revenue_schedule') }} AS F
LEFT JOIN {{ as_now('dim_legal_entity', 'legal_entity_key') }} AS E
    ON F.LEGAL_ENTITY_KEY = E.VERSION_KEY
LEFT JOIN {{ as_now('dim_currency', 'currency_key') }} AS C
    ON F.CURRENCY_KEY = C.VERSION_KEY
GROUP BY 1, 2, 3
