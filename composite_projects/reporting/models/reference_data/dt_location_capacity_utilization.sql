-- From sql_scripts/30_MODELS_DB/REFERENCE_DATA/V033__dynamic_tables_wave1/V00325__DT_LOCATION_CAPACITY_UTILIZATION.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('orders' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='30 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH ORDER_METRICS AS (
    SELECT
        FO.DATE_KEY,
        FO.LOCATION_KEY,
        COUNT(DISTINCT FO.ORDER_ID) AS ORDER_COUNT,
        SUM(FO.QUANTITY) AS UNITS_SOLD,
        SUM(FO.SALES_AMOUNT) AS SALES_AMOUNT,
        -- the capacity the site had then
        MAX(SITE.CAPACITY) AS CAPACITY_THEN
    FROM {{ sales_lines(not_cancelled(current_keys('fact_order'))) }} AS FO
    LEFT JOIN {{ source('pub_orders', 'fact_order') }} AS HELD ON HELD.ORDER_LINE_KEY = FO.ORDER_LINE_KEY
    LEFT JOIN {{ source('pub_reference_data', 'dim_location') }} AS SITE ON SITE.LOCATION_KEY = HELD.LOCATION_KEY
    GROUP BY
        FO.DATE_KEY,
        FO.LOCATION_KEY
)

SELECT
    OM.DATE_KEY,
    DD.FULL_DATE AS ORDER_DATE,
    OM.LOCATION_KEY,
    LOC.LOCATION_NAME,
    LOC.BRAND,
    LOC.MARKET,
    LOC.LOCATION_TIER,
    LOC.SQUARE_FOOTAGE,
    OM.CAPACITY_THEN AS CAPACITY,
    LOC.CAPACITY_UNIT,
    DD.IS_WEEKEND,
    OM.ORDER_COUNT,
    OM.UNITS_SOLD,
    OM.SALES_AMOUNT,
    CASE
        WHEN OM.ORDER_COUNT > 0
            THEN OM.SALES_AMOUNT / NULLIF(OM.ORDER_COUNT, 0)
    END AS AVG_TICKET,
    CASE
        WHEN OM.CAPACITY_THEN > 0
            THEN OM.ORDER_COUNT / NULLIF(OM.CAPACITY_THEN, 0)
    END AS ORDERS_PER_CAPACITY_UNIT,
    CASE
        WHEN LOC.SQUARE_FOOTAGE > 0
            THEN OM.SALES_AMOUNT / NULLIF(LOC.SQUARE_FOOTAGE, 0)
    END AS REVENUE_PER_SQFT
FROM ORDER_METRICS AS OM
INNER JOIN {{ current_keys('dim_location') }} AS LOC
    ON OM.LOCATION_KEY = LOC.LOCATION_KEY
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS DD
    ON OM.DATE_KEY = DD.DATE_KEY
