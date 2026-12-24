-- From sql_scripts/30_MODELS_DB/SUPPLY_CHAIN/V033__dynamic_tables_wave1/V00711__DT_INVENTORY_TURNOVER_WEEKLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('products' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Turnover is units sold over the average stock held, and days of stock is the average stock over the
-- daily sales rate, both over the days counted in the week (a part week is not scaled to seven days).
-- Nothing sold gives no days of stock, and no stock gives no turnover, rather than a false zero.
WITH WEEKLY_INVENTORY AS (
    SELECT
        DATE_TRUNC('WEEK', SNAPSHOT_DATE) AS REPORT_WEEK,
        PRODUCT_KEY,
        LOCATION_KEY,
        AVG(ENDING_INVENTORY_QTY) AS AVG_INVENTORY_QTY,
        SUM(SOLD_QTY) AS TOTAL_SOLD_QTY,
        COUNT(*) AS SNAPSHOT_DAYS,
        COUNT(CASE WHEN IS_OUT_OF_STOCK = TRUE THEN 1 END) AS DAYS_OUT_OF_STOCK
    FROM {{ current_keys('fact_inventory') }}
    GROUP BY 1, 2, 3
)
SELECT
    I.REPORT_WEEK,
    COALESCE(P.PRODUCT_NAME, 'Unknown product') AS PRODUCT_NAME,
    P.PRODUCT_ID,
    COALESCE(L.LOCATION_NAME, 'Unknown location') AS LOCATION_NAME,
    I.AVG_INVENTORY_QTY,
    I.TOTAL_SOLD_QTY,
    I.TOTAL_SOLD_QTY / NULLIF(I.AVG_INVENTORY_QTY, 0) AS TURNOVER_RATE,
    I.AVG_INVENTORY_QTY / NULLIF(I.TOTAL_SOLD_QTY / I.SNAPSHOT_DAYS, 0) AS DSI,
    I.SNAPSHOT_DAYS,
    I.DAYS_OUT_OF_STOCK,
    I.DAYS_OUT_OF_STOCK / I.SNAPSHOT_DAYS AS STOCKOUT_RATE
FROM WEEKLY_INVENTORY AS I
LEFT JOIN {{ source('pub_products', 'dim_product') }} AS P ON I.PRODUCT_KEY = P.PRODUCT_KEY
LEFT JOIN {{ current_keys('dim_location') }} AS L ON I.LOCATION_KEY = L.LOCATION_KEY
