-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V00704__DT_FINANCE_PL_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- The ledger holds debits less credits, so income is negative: it is shown as a positive figure here.
WITH MONTHLY_GL AS (
    SELECT
        DATE_TRUNC('MONTH', F.TRANSACTION_TIMESTAMP) AS REPORT_MONTH,
        D.ACCOUNT_TYPE,
        D.ACCOUNT_SUB_TYPE,
        SUM(F.BASE_CURRENCY_NET) AS TOTAL_AMOUNT
    FROM {{ current_keys('fact_general_ledger') }} AS F
    INNER JOIN {{ as_now('dim_gl_account', 'gl_account_key') }} AS D
        ON
            F.GL_ACCOUNT_KEY = D.VERSION_KEY
            AND D.IS_CURRENT = TRUE
    -- closing entries move the year's result to equity and would cancel it out
    WHERE NOT COALESCE(F.IS_CLOSING_ENTRY, FALSE)
    GROUP BY 1, 2, 3
),

MONTHLY AS (
    SELECT
        REPORT_MONTH,
        -SUM(CASE WHEN ACCOUNT_TYPE = 'Revenue' THEN TOTAL_AMOUNT ELSE 0 END)  AS TOTAL_REVENUE,
        SUM(CASE
            WHEN ACCOUNT_TYPE = 'Cost of Sales' OR ACCOUNT_SUB_TYPE = 'COGS'
                THEN TOTAL_AMOUNT
            ELSE 0
        END)                                 AS TOTAL_COGS,
        SUM(CASE
            WHEN ACCOUNT_TYPE = 'Expense' AND ACCOUNT_SUB_TYPE IS DISTINCT FROM 'COGS'
                THEN TOTAL_AMOUNT
            ELSE 0
        END)                                 AS TOTAL_OPEX,
        -SUM(CASE WHEN ACCOUNT_TYPE = 'Income' THEN TOTAL_AMOUNT ELSE 0 END)   AS OTHER_INCOME
    FROM MONTHLY_GL
    GROUP BY 1
)

SELECT
    REPORT_MONTH,
    TOTAL_REVENUE,
    TOTAL_COGS,
    TOTAL_REVENUE - TOTAL_COGS                                  AS GROSS_PROFIT,
    TOTAL_OPEX,
    OTHER_INCOME,
    TOTAL_REVENUE - TOTAL_COGS - TOTAL_OPEX + OTHER_INCOME      AS NET_INCOME,
    DIV0(TOTAL_REVENUE - TOTAL_COGS, TOTAL_REVENUE)             AS GROSS_MARGIN_PCT
FROM MONTHLY
