{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('sales_crm' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.QUOTE_DATE) AS DATE) AS MONTH_START_DATE,
    LOWER(F.QUOTE_STATUS)                           AS QUOTE_STATUS,
    C.CURRENCY_CODE,
    COUNT(DISTINCT F.QUOTE_ID)                      AS QUOTE_COUNT,
    SUM(F.LINE_TOTAL_AMOUNT)                        AS QUOTED_AMOUNT
FROM {{ current_keys('fact_quote') }} AS F
LEFT JOIN {{ as_now('dim_currency', 'currency_key') }} AS C
    ON F.CURRENCY_KEY = C.VERSION_KEY
GROUP BY 1, 2, 3
