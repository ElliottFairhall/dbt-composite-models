{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('sales_crm' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.PERIOD_START_DATE) AS DATE)  AS MONTH_START_DATE,
    F.COMMISSION_STATUS,
    C.CURRENCY_CODE,
    COUNT(*)                    AS COMMISSION_COUNT,
    SUM(F.BASE_AMOUNT)          AS BASE_AMOUNT,
    SUM(F.COMMISSION_AMOUNT)    AS COMMISSION_AMOUNT
FROM {{ current_keys('fact_commission') }} AS F
LEFT JOIN {{ as_now('dim_currency', 'currency_key') }} AS C
    ON F.CURRENCY_KEY = C.VERSION_KEY
GROUP BY 1, 2, 3
