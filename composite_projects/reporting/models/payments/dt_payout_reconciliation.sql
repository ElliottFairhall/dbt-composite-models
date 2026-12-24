{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('payments' in var('domains') and 'finance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH SETTLED AS (
    SELECT
        SETTLEMENT_BATCH_ID,
        COUNT(*)        AS TRANSACTION_COUNT,
        SUM(NET_AMOUNT) AS TRANSACTION_NET_AMOUNT
    FROM {{ current_keys('fact_payment_transaction') }} AS T
    WHERE SETTLEMENT_BATCH_ID IS NOT NULL
    GROUP BY 1
)

SELECT
    P.PAYOUT_ID,
    P.PAYOUT_DATE,
    P.PAYMENT_GATEWAY,
    C.CURRENCY_CODE,
    P.GROSS_AMOUNT,
    P.FEE_AMOUNT,
    P.REFUND_AMOUNT,
    P.NET_AMOUNT,
    S.TRANSACTION_COUNT,
    S.TRANSACTION_NET_AMOUNT,
    P.NET_AMOUNT - S.TRANSACTION_NET_AMOUNT AS DIFFERENCE_TO_TRANSACTIONS,
    B.TRANSACTION_AMOUNT                    AS BANK_AMOUNT,
    P.NET_AMOUNT - B.TRANSACTION_AMOUNT     AS DIFFERENCE_TO_BANK
FROM {{ current_keys('fact_payout') }} AS P
LEFT JOIN SETTLED AS S
    ON P.SETTLEMENT_BATCH_ID = S.SETTLEMENT_BATCH_ID
LEFT JOIN {{ current_keys('fact_bank_transaction') }} AS B
    ON P.BANK_TRANSACTION_ID = B.BANK_TRANSACTION_ID
LEFT JOIN {{ as_now('dim_currency', 'currency_key') }} AS C
    ON P.CURRENCY_KEY = C.VERSION_KEY
