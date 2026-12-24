-- From sql_scripts/30_MODELS_DB/ORDERS/V033__dynamic_tables_wave1/V00231__DT_DAILY_LOCATION_SALES.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('orders' in var('domains') and 'products' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='30 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    FO.DATE_KEY,
    DD.FULL_DATE AS ORDER_DATE,
    FO.LOCATION_KEY,
    LOC.LOCATION_NAME,
    LOC.REGION AS LOCATION_REGION,
    FO.ORDER_CHANNEL,
    DP.CATEGORY_LEVEL_1,
    COUNT(DISTINCT FO.ORDER_ID) AS ORDER_COUNT,
    COUNT(*) AS ORDER_LINE_COUNT,
    SUM(FO.QUANTITY) AS UNITS_SOLD,
    SUM(FO.SALES_AMOUNT) AS GROSS_SALES_AMOUNT,
    SUM(FO.LINE_DISCOUNT_AMOUNT) AS DISCOUNT_AMOUNT,
    SUM(FO.LINE_TAX_AMOUNT) AS TAX_AMOUNT,
    SUM(FO.LINE_COST_AMOUNT) AS COGS_AMOUNT,
    SUM(FO.SALES_AMOUNT - FO.LINE_COST_AMOUNT) AS GROSS_PROFIT_AMOUNT,
    AVG(NULLIF(FO.SALES_AMOUNT, 0)) AS AVG_LINE_REVENUE,
    SUM(CASE WHEN FO.IS_RETURNED THEN 1 ELSE 0 END) AS RETURNED_LINE_COUNT,
    SUM(CASE WHEN FO.IS_RETURNED THEN FO.SALES_AMOUNT ELSE 0 END)
        AS RETURNED_LINE_REVENUE,
    SUM(FO.LOYALTY_POINTS_EARNED) AS LOYALTY_POINTS_EARNED,
    SUM(FO.LOYALTY_POINTS_REDEEMED) AS LOYALTY_POINTS_REDEEMED,
    SUM(CASE WHEN FO.HAS_MODIFICATIONS THEN 1 ELSE 0 END) AS CUSTOMIZED_LINE_COUNT
FROM {{ sales_lines(not_cancelled(current_keys('fact_order'))) }} AS FO
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS DD
    ON FO.DATE_KEY = DD.DATE_KEY
INNER JOIN {{ current_keys('dim_location') }} AS LOC
    ON FO.LOCATION_KEY = LOC.LOCATION_KEY
LEFT JOIN {{ source('pub_products', 'dim_product') }} AS DP
    ON FO.PRODUCT_KEY = DP.PRODUCT_KEY
GROUP BY
    FO.DATE_KEY,
    DD.FULL_DATE,
    FO.LOCATION_KEY,
    LOC.LOCATION_NAME,
    LOC.REGION,
    FO.ORDER_CHANNEL,
    DP.CATEGORY_LEVEL_1
