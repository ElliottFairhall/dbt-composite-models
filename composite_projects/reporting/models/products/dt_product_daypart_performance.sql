-- From sql_scripts/30_MODELS_DB/PRODUCTS/V033__dynamic_tables_wave1/V00233__DT_PRODUCT_DAYPART_PERFORMANCE.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('orders' in var('domains') and 'products' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='60 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    FO.DATE_KEY,
    DD.FULL_DATE AS ORDER_DATE,
    FO.LOCATION_KEY,
    LOC.LOCATION_NAME,
    LOC.MARKET,
    LOC.REGION,
    FO.PRODUCT_KEY,
    DP.PRODUCT_NAME,
    DP.CATEGORY_LEVEL_1,
    DP.CATEGORY_LEVEL_2,
    DTM.DAYPART,
    SUM(FO.QUANTITY) AS UNITS_SOLD,
    SUM(FO.SALES_AMOUNT) AS GROSS_SALES_AMOUNT,
    SUM(FO.LINE_DISCOUNT_AMOUNT) AS DISCOUNT_AMOUNT,
    SUM(FO.LINE_COST_AMOUNT) AS COGS_AMOUNT,
    SUM(FO.SALES_AMOUNT - FO.LINE_COST_AMOUNT) AS GROSS_PROFIT_AMOUNT,
    AVG(NULLIF(FO.LINE_PROFIT_MARGIN_PCT, 0)) AS AVG_MARGIN_PCT,
    SUM(FO.LOYALTY_POINTS_EARNED) AS LOYALTY_POINTS_EARNED,
    SUM(FO.LOYALTY_POINTS_REDEEMED) AS LOYALTY_POINTS_REDEEMED,
    SUM(CASE WHEN FO.HAS_MODIFICATIONS THEN 1 ELSE 0 END) AS CUSTOMIZED_LINE_COUNT,
    SUM(CASE WHEN FO.IS_RETURNED THEN FO.SALES_AMOUNT ELSE 0 END)
        AS RETURNED_REVENUE,
    SUM(CASE WHEN FO.IS_RETURNED THEN 1 ELSE 0 END) AS RETURNED_LINE_COUNT
FROM {{ sales_lines(not_cancelled(current_keys('fact_order'))) }} AS FO
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS DD
    ON FO.DATE_KEY = DD.DATE_KEY
INNER JOIN {{ current_keys('dim_location') }} AS LOC
    ON FO.LOCATION_KEY = LOC.LOCATION_KEY
INNER JOIN {{ source('pub_products', 'dim_product') }} AS DP
    ON FO.PRODUCT_KEY = DP.PRODUCT_KEY
INNER JOIN {{ source('pub_reference_data', 'dim_time') }} AS DTM
    ON FO.TIME_KEY = DTM.TIME_KEY
GROUP BY
    FO.DATE_KEY,
    DD.FULL_DATE,
    FO.LOCATION_KEY,
    LOC.LOCATION_NAME,
    LOC.MARKET,
    LOC.REGION,
    FO.PRODUCT_KEY,
    DP.PRODUCT_NAME,
    DP.CATEGORY_LEVEL_1,
    DP.CATEGORY_LEVEL_2,
    DTM.DAYPART
