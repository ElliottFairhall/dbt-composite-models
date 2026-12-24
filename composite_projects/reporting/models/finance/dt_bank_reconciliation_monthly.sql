{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    CAST(DATE_TRUNC('MONTH', F.TRANSACTION_DATE) AS DATE)               AS MONTH_START_DATE,
    A.BANK_ACCOUNT_ID,
    A.ACCOUNT_NAME,
    A.BANK_NAME,
    A.CURRENCY_CODE,
    COUNT(*)                                                            AS LINE_COUNT,
    SUM(CASE WHEN F.IS_RECONCILED THEN 0 ELSE 1 END)                    AS UNMATCHED_COUNT,
    SUM(CASE WHEN F.TRANSACTION_AMOUNT > 0 THEN F.TRANSACTION_AMOUNT ELSE 0 END) AS MONEY_IN,
    SUM(CASE WHEN F.TRANSACTION_AMOUNT < 0 THEN -F.TRANSACTION_AMOUNT ELSE 0 END) AS MONEY_OUT,
    SUM(CASE WHEN F.IS_RECONCILED THEN 0 ELSE F.TRANSACTION_AMOUNT END) AS UNMATCHED_NET_AMOUNT
FROM {{ current_keys('fact_bank_transaction') }} AS F
LEFT JOIN {{ as_now('dim_bank_account', 'bank_account_key') }} AS A
    ON F.BANK_ACCOUNT_KEY = A.VERSION_KEY
GROUP BY 1, 2, 3, 4, 5
