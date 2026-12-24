-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V00701__DT_ECOMMERCE_SALES_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('marketing' in var('domains') and 'orders' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH DAILY_SALES AS (
    SELECT
        TO_DATE(ORDER_TIMESTAMP) AS REPORT_DATE,
        COUNT(DISTINCT ORDER_ID) AS TOTAL_ORDERS,
        SUM(SALES_AMOUNT) AS GROSS_SALES
    FROM {{ sales_lines(not_cancelled(current_keys('fact_order'))) }}
    WHERE ORDER_CHANNEL = 'Online'
    GROUP BY 1
),

DAILY_SESSIONS AS (
    SELECT
        TO_DATE(SESSION_START_TIMESTAMP) AS REPORT_DATE,
        COUNT(DISTINCT SESSION_KEY) AS TOTAL_SESSIONS
    FROM {{ current_keys('fact_web_session') }}
    GROUP BY 1
),

DAILY_CARTS AS (
    SELECT
        TO_DATE(ABANDONED_TIMESTAMP) AS REPORT_DATE,
        COUNT(DISTINCT CART_ID) AS ABANDONED_CARTS
    FROM {{ current_keys('fact_abandoned_cart') }}
    GROUP BY 1
)

SELECT
    COALESCE(S.REPORT_DATE, G.REPORT_DATE, C.REPORT_DATE) AS REPORT_DATE,

    ZEROIFNULL(S.GROSS_SALES) AS GROSS_SALES,
    ZEROIFNULL(S.TOTAL_ORDERS) AS TOTAL_ORDERS,
    DIV0(S.GROSS_SALES, S.TOTAL_ORDERS) AS AOV,

    ZEROIFNULL(G.TOTAL_SESSIONS) AS TOTAL_SESSIONS,

    DIV0(S.TOTAL_ORDERS, G.TOTAL_SESSIONS) AS CONVERSION_RATE,

    ZEROIFNULL(C.ABANDONED_CARTS) AS ABANDONED_CARTS,
    DIV0(C.ABANDONED_CARTS, (C.ABANDONED_CARTS + ZEROIFNULL(S.TOTAL_ORDERS))) AS CART_ABANDONMENT_RATE

FROM DAILY_SALES AS S
FULL OUTER JOIN DAILY_SESSIONS AS G ON S.REPORT_DATE = G.REPORT_DATE
FULL OUTER JOIN DAILY_CARTS AS C ON S.REPORT_DATE = C.REPORT_DATE
