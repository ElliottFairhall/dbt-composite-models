-- From sql_scripts/30_MODELS_DB/PRODUCTS/V033__dynamic_tables_wave1/V00713__DT_PRODUCT_PERFORMANCE_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('orders' in var('domains') and 'products' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH DAILY_SALES AS (
    SELECT
        TO_DATE(FO.ORDER_TIMESTAMP) AS REPORT_DATE,
        FO.PRODUCT_KEY,
        SUM(FO.QUANTITY) AS UNITS_SOLD,
        SUM(FO.SALES_AMOUNT) AS REVENUE,
        SUM(FO.QUANTITY * FO.UNIT_PRICE) AS GROSS_REVENUE,
        SUM(FO.QUANTITY * SOLD.COST_OF_GOODS) AS COGS,
        COUNT(DISTINCT FO.ORDER_ID) AS ORDER_COUNT
    FROM {{ sales_lines(not_cancelled(current_keys('fact_order'))) }} AS FO
    -- the cost when it was sold, not today's
    LEFT JOIN {{ source('pub_orders', 'fact_order') }} AS HELD ON HELD.ORDER_LINE_KEY = FO.ORDER_LINE_KEY
    LEFT JOIN {{ source('pub_products', 'dim_product') }} AS SOLD ON SOLD.PRODUCT_KEY = HELD.PRODUCT_KEY
    GROUP BY 1, 2
),

DAILY_RETURNS AS (
    SELECT
        REFUND_DATE AS REPORT_DATE,
        PRODUCT_KEY,
        SUM(QUANTITY) AS UNITS_RETURNED,
        -- a refund is the line's price and its tax together; sales are before tax, so the refund is too
        SUM(REFUND_AMOUNT * (1 - COALESCE(LINE_TAX_AMOUNT, 0) / NULLIF(LINE_TOTAL_AMOUNT, 0))) AS REFUND_AMOUNT
    FROM {{ sales_lines(current_keys('fact_order')) }}
    WHERE IS_RETURNED = TRUE
    GROUP BY 1, 2
)

SELECT
    COALESCE(S.REPORT_DATE, R.REPORT_DATE) AS REPORT_DATE,
    P.PRODUCT_NAME,
    P.PRODUCT_ID                        AS PRODUCT_SKU,
    P.CATEGORY_LEVEL_1                     AS CATEGORY,

    ZEROIFNULL(S.UNITS_SOLD) AS UNITS_SOLD,
    ZEROIFNULL(S.REVENUE) AS REVENUE,

    ZEROIFNULL(R.UNITS_RETURNED) AS UNITS_RETURNED,
    ZEROIFNULL(R.REFUND_AMOUNT) AS REFUND_AMOUNT,

    DIV0(R.UNITS_RETURNED, S.UNITS_SOLD) AS RETURN_RATE_UNITS,
    DIV0(R.REFUND_AMOUNT, S.REVENUE) AS RETURN_RATE_VALUE,

    ZEROIFNULL(S.COGS) AS ESTIMATED_COGS,
    (ZEROIFNULL(S.REVENUE) - ZEROIFNULL(S.COGS)) AS ESTIMATED_GROSS_PROFIT,
    DIV0((ZEROIFNULL(S.REVENUE) - ZEROIFNULL(S.COGS)), ZEROIFNULL(S.REVENUE)) AS GROSS_MARGIN_PCT

FROM DAILY_SALES AS S
FULL OUTER JOIN DAILY_RETURNS AS R ON S.REPORT_DATE = R.REPORT_DATE AND S.PRODUCT_KEY = R.PRODUCT_KEY
INNER JOIN {{ source('pub_products', 'dim_product') }} AS P ON COALESCE(S.PRODUCT_KEY, R.PRODUCT_KEY) = P.PRODUCT_KEY
