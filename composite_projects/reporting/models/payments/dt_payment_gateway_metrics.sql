-- From sql_scripts/30_MODELS_DB/PAYMENTS/V033__dynamic_tables_wave1/V00717__DT_PAYMENT_GATEWAY_METRICS.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('payments' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH DAILY_TRANSACTIONS AS (
    SELECT
        TO_DATE(TRANSACTION_TIMESTAMP) AS REPORT_DATE,
        PAYMENT_GATEWAY,
        CURRENCY_CODE,
        -- an attempt asks the card for money: an authorisation or a sale
        COUNT(CASE WHEN IS_AUTHORIZATION OR IS_SALE THEN 1 END) AS TOTAL_ATTEMPTS,
        COUNT(CASE WHEN (IS_AUTHORIZATION OR IS_SALE) AND IS_SUCCESS THEN 1 END) AS SUCCESSFUL_TRANSACTIONS,
        -- money taken: successful sales and captures, so an authorisation is not counted twice
        COUNT(CASE WHEN (IS_SALE OR IS_CAPTURE) AND IS_SUCCESS THEN 1 END) AS PAYMENT_COUNT,
        SUM(CASE WHEN (IS_SALE OR IS_CAPTURE) AND IS_SUCCESS THEN TRANSACTION_AMOUNT ELSE 0 END) AS TOTAL_VOLUME,
        SUM(CASE WHEN IS_REFUND AND IS_SUCCESS THEN ABS(TRANSACTION_AMOUNT) ELSE 0 END) AS REFUND_VOLUME,
        SUM(TOTAL_FEES) AS TOTAL_FEES
    FROM {{ current_keys('fact_payment_transaction') }}
    GROUP BY 1, 2, 3
),

-- by the day the dispute was raised, in the currency of the disputed transaction
DAILY_DISPUTES AS (
    SELECT
        D.FULL_DATE AS REPORT_DATE,
        PD.PAYMENT_GATEWAY,
        PT.CURRENCY_CODE,
        COUNT(*) AS DISPUTE_COUNT
    FROM {{ current_keys('fact_payment_dispute') }} AS PD
    INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS D
        ON PD.DISPUTE_DATE_KEY = D.DATE_KEY
    LEFT JOIN {{ current_keys('fact_payment_transaction') }} AS PT
        ON PD.PAYMENT_TRANSACTION_KEY = PT.PAYMENT_TRANSACTION_KEY
    GROUP BY 1, 2, 3
)

SELECT
    COALESCE(T.REPORT_DATE, D.REPORT_DATE) AS REPORT_DATE,
    COALESCE(T.PAYMENT_GATEWAY, D.PAYMENT_GATEWAY) AS PAYMENT_GATEWAY,
    COALESCE(T.CURRENCY_CODE, D.CURRENCY_CODE) AS CURRENCY_CODE,
    ZEROIFNULL(T.TOTAL_ATTEMPTS) AS TOTAL_ATTEMPTS,
    ZEROIFNULL(T.SUCCESSFUL_TRANSACTIONS) AS SUCCESSFUL_TRANSACTIONS,
    ZEROIFNULL(T.PAYMENT_COUNT) AS PAYMENT_COUNT,
    ZEROIFNULL(T.TOTAL_VOLUME) AS TOTAL_VOLUME,
    ZEROIFNULL(T.REFUND_VOLUME) AS REFUND_VOLUME,
    DIV0(T.SUCCESSFUL_TRANSACTIONS, T.TOTAL_ATTEMPTS) AS AUTH_RATE,
    ZEROIFNULL(T.TOTAL_FEES) AS TOTAL_FEES,
    DIV0(T.TOTAL_FEES, T.TOTAL_VOLUME) AS EFFECTIVE_FEE_RATE,
    ZEROIFNULL(D.DISPUTE_COUNT) AS DISPUTE_COUNT,
    DIV0(ZEROIFNULL(D.DISPUTE_COUNT), T.PAYMENT_COUNT) AS DISPUTE_RATE
FROM DAILY_TRANSACTIONS AS T
FULL OUTER JOIN DAILY_DISPUTES AS D
    ON
        T.REPORT_DATE = D.REPORT_DATE
        AND T.PAYMENT_GATEWAY = D.PAYMENT_GATEWAY
        AND T.CURRENCY_CODE = D.CURRENCY_CODE
