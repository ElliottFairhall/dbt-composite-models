{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.PERIOD_DATE) AS DATE) AS MONTH_START_DATE,
    D0.CURRENCY_CODE,
    SUM(F.REPAYMENT_AMOUNT) AS REPAYMENT_AMOUNT,
    SUM(F.INTEREST_AMOUNT) AS INTEREST_AMOUNT,
    SUM(F.BALANCE_OUTSTANDING) AS BALANCE_OUTSTANDING
FROM {{ current_keys('fact_loan_schedule') }} AS F
LEFT JOIN {{ as_now('dim_currency', 'currency_key') }} AS D0
    ON F.CURRENCY_KEY = D0.VERSION_KEY
GROUP BY 1, 2
