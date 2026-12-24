-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01283__DT_INVENTORY_HEALTH_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('products' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH DAILY_PRODUCT_SUMMARY AS (
    SELECT
        INV.SNAPSHOT_DATE                                                   AS REPORT_DATE,
        INV.PRODUCT_KEY,
        DP.PRODUCT_NAME,
        DP.PRODUCT_TYPE,
        DP.CATEGORY_LEVEL_1,
        DP.PRICE_TIER,
        DP.IS_ACTIVE                                                        AS PRODUCT_IS_ACTIVE,

        COUNT(INV.INVENTORY_KEY)                                            AS LOCATION_COUNT,
        SUM(INV.ENDING_INVENTORY_QTY)                                       AS TOTAL_ENDING_QTY,
        SUM(INV.ENDING_INVENTORY_VALUE)                                     AS TOTAL_ENDING_VALUE,
        SUM(INV.SOLD_QTY)                                                   AS TOTAL_SOLD_QTY,
        SUM(INV.RECEIVED_QTY)                                               AS TOTAL_RECEIVED_QTY,
        SUM(INV.WASTE_QTY)                                                  AS TOTAL_WASTE_QTY,
        COUNT_IF(INV.IS_OUT_OF_STOCK = TRUE)                           AS OUT_OF_STOCK_LOCATIONS,
        COUNT_IF(
            INV.IS_BELOW_REORDER_POINT = TRUE
            AND INV.IS_OUT_OF_STOCK = FALSE
        )                          AS BELOW_REORDER_LOCATIONS,
        COUNT_IF(INV.STOCK_STATUS = 'Low Stock')                            AS LOW_STOCK_LOCATIONS,
        COUNT_IF(INV.STOCK_STATUS = 'Overstock')                            AS OVERSTOCK_LOCATIONS,
        AVG(INV.DAYS_OF_SUPPLY)                                             AS AVG_DAYS_OF_SUPPLY,
        MIN(INV.DAYS_OF_SUPPLY)                                             AS MIN_DAYS_OF_SUPPLY
    FROM {{ current_keys('fact_inventory') }} AS INV
    LEFT JOIN {{ as_now('dim_product', 'product_key') }} AS DP
        ON
            INV.PRODUCT_KEY = DP.VERSION_KEY
            AND DP.IS_CURRENT = TRUE
    GROUP BY 1, 2, 3, 4, 5, 6, 7
)

SELECT
    REPORT_DATE,
    PRODUCT_KEY,
    PRODUCT_NAME,
    PRODUCT_TYPE,
    CATEGORY_LEVEL_1,
    PRICE_TIER,
    PRODUCT_IS_ACTIVE,
    LOCATION_COUNT,
    TOTAL_ENDING_QTY,
    TOTAL_ENDING_VALUE,
    TOTAL_SOLD_QTY,
    TOTAL_RECEIVED_QTY,
    TOTAL_WASTE_QTY,
    OUT_OF_STOCK_LOCATIONS,
    BELOW_REORDER_LOCATIONS,
    LOW_STOCK_LOCATIONS,
    OVERSTOCK_LOCATIONS,
    AVG_DAYS_OF_SUPPLY,
    MIN_DAYS_OF_SUPPLY,

    DIV0(OUT_OF_STOCK_LOCATIONS, LOCATION_COUNT)                         AS OUT_OF_STOCK_RATE,
    DIV0(BELOW_REORDER_LOCATIONS, LOCATION_COUNT)                         AS REORDER_ALERT_RATE,
    DIV0(OVERSTOCK_LOCATIONS, LOCATION_COUNT)                         AS OVERSTOCK_RATE,
    DIV0(TOTAL_WASTE_QTY, ZEROIFNULL(TOTAL_SOLD_QTY) + ZEROIFNULL(TOTAL_WASTE_QTY))
        AS WASTE_RATE,
    DIV0(TOTAL_SOLD_QTY, ZEROIFNULL(TOTAL_ENDING_QTY) + ZEROIFNULL(TOTAL_SOLD_QTY))
        AS SELL_THROUGH_RATE

FROM DAILY_PRODUCT_SUMMARY
