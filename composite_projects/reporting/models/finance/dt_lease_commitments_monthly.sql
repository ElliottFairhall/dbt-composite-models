{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.PERIOD_DATE) AS DATE)  AS MONTH_START_DATE,
    C.CURRENCY_CODE,
    COUNT(DISTINCT F.LEASE_KEY) AS LEASE_COUNT,
    SUM(F.PAYMENT_AMOUNT)       AS PAYMENT_AMOUNT,
    SUM(F.INTEREST_AMOUNT)      AS INTEREST_AMOUNT,
    SUM(F.DEPRECIATION_AMOUNT)  AS DEPRECIATION_AMOUNT,
    SUM(F.LIABILITY_BALANCE)    AS LIABILITY_BALANCE
FROM {{ current_keys('fact_lease_schedule') }} AS F
LEFT JOIN {{ as_now('dim_currency', 'currency_key') }} AS C
    ON F.CURRENCY_KEY = C.VERSION_KEY
GROUP BY 1, 2
