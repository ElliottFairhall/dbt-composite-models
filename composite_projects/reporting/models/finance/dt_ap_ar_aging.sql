-- From sql_scripts/30_MODELS_DB/FINANCE/V033__dynamic_tables_wave1/V00715__DT_AP_AR_AGING.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH OUTSTANDING_TRANSACTIONS AS (
    SELECT
        F.GL_TRANSACTION_KEY,
        F.TRANSACTION_DATE_KEY,
        D.FULL_DATE AS TRANSACTION_DATE,
        F.BASE_CURRENCY_NET AS NET_AMOUNT,
        F.CUSTOMER_KEY,
        F.VENDOR_KEY,
        A.ACCOUNT_TYPE,
        A.ACCOUNT_SUB_TYPE,
        DATEDIFF('day', D.FULL_DATE, CURRENT_DATE()) AS DAYS_OUTSTANDING
    FROM {{ current_keys('fact_general_ledger') }} AS F
    INNER JOIN {{ as_now('dim_gl_account', 'gl_account_key') }} AS A
        ON F.GL_ACCOUNT_KEY = A.VERSION_KEY AND A.IS_CURRENT = TRUE
    INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS D ON F.TRANSACTION_DATE_KEY = D.DATE_KEY
    WHERE
        A.ACCOUNT_TYPE IN ('Asset', 'Liability')
        AND A.ACCOUNT_SUB_TYPE IN ('Accounts Receivable', 'Accounts Payable')

)

SELECT
    CURRENT_DATE() AS REPORT_DATE,
    ACCOUNT_SUB_TYPE AS CATEGORY,

    SUM(CASE WHEN DAYS_OUTSTANDING <= 30 THEN NET_AMOUNT ELSE 0 END) AS "0_30_DAYS",
    SUM(CASE WHEN DAYS_OUTSTANDING BETWEEN 31 AND 60 THEN NET_AMOUNT ELSE 0 END) AS "31_60_DAYS",
    SUM(CASE WHEN DAYS_OUTSTANDING BETWEEN 61 AND 90 THEN NET_AMOUNT ELSE 0 END) AS "61_90_DAYS",
    SUM(CASE WHEN DAYS_OUTSTANDING > 90 THEN NET_AMOUNT ELSE 0 END) AS "90_PLUS_DAYS",
    SUM(NET_AMOUNT) AS TOTAL_OUTSTANDING_BALANCE

FROM OUTSTANDING_TRANSACTIONS
GROUP BY 1, 2
