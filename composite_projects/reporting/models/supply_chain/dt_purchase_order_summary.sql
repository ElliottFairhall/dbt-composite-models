-- From sql_scripts/30_MODELS_DB/SUPPLY_CHAIN/V033__dynamic_tables_wave1/V00333__DT_PURCHASE_ORDER_SUMMARY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'supply_chain' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- One row per order day, vendor and place. Money is in the reporting currency at the average rate of
-- the order day. A cancelled line is counted as cancelled and adds no quantity or cost, and the unit
-- cost is the cost over the quantity, so a large order weighs more than a small one.
WITH LINES AS (
    SELECT
        F.PURCHASE_ORDER_ID,
        F.ORDER_DATE_KEY,
        F.VENDOR_KEY,
        F.LOCATION_KEY,
        F.STATUS,
        F.ORDER_QUANTITY,
        F.EXPECTED_DELIVERY_DATE,
        F.ACTUAL_DELIVERY_DATE,
        F.TOTAL_COST * {{ fx_rate('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }} AS TOTAL_COST_USD,
        TO_DATE(TO_VARCHAR(F.ORDER_DATE_KEY), 'YYYYMMDD') AS ORDER_DATE
    FROM {{ current_keys('fact_purchase_order') }} AS F
    {{ fx_join('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")", "TO_DATE(TO_VARCHAR(f.ORDER_DATE_KEY), 'YYYYMMDD')", 'Average') }}
)

SELECT
    FPO.ORDER_DATE_KEY,
    DD.FULL_DATE AS ORDER_DATE,
    FPO.VENDOR_KEY,
    COALESCE(DV.VENDOR_NAME, 'Unknown vendor') AS VENDOR_NAME,
    DV.VENDOR_TYPE,
    FPO.LOCATION_KEY,
    COALESCE(LOC.LOCATION_NAME, 'Unknown location') AS LOCATION_NAME,
    COUNT(DISTINCT FPO.PURCHASE_ORDER_ID) AS PURCHASE_ORDER_COUNT,
    COUNT(*) AS PO_LINE_COUNT,
    SUM(CASE WHEN FPO.STATUS = 'Cancelled' THEN 0 ELSE FPO.ORDER_QUANTITY END) AS ORDERED_QUANTITY,
    SUM(CASE WHEN FPO.STATUS = 'Cancelled' THEN 0 ELSE FPO.TOTAL_COST_USD END) AS TOTAL_COST,
    SUM(CASE WHEN FPO.STATUS = 'Cancelled' THEN NULL ELSE FPO.TOTAL_COST_USD END)
    / NULLIF(SUM(CASE WHEN FPO.STATUS = 'Cancelled' THEN NULL ELSE FPO.ORDER_QUANTITY END), 0) AS AVG_UNIT_COST,
    SUM(CASE WHEN FPO.STATUS IN ('Closed', 'Partially Received') THEN 1 ELSE 0 END)
        AS COMPLETED_LINE_COUNT,
    SUM(CASE WHEN FPO.STATUS = 'Cancelled' THEN 1 ELSE 0 END)
        AS CANCELLED_LINE_COUNT,
    SUM(CASE
        WHEN
            FPO.ACTUAL_DELIVERY_DATE IS NOT NULL
            AND FPO.ACTUAL_DELIVERY_DATE <= FPO.EXPECTED_DELIVERY_DATE
            THEN 1
        ELSE 0
    END) AS ON_TIME_LINE_COUNT,
    AVG(CASE
        WHEN FPO.STATUS <> 'Cancelled'
            THEN DATEDIFF('day', FPO.ORDER_DATE, FPO.EXPECTED_DELIVERY_DATE)
    END)
        AS AVG_PLANNED_LEAD_DAYS,
    AVG(CASE
        WHEN FPO.STATUS <> 'Cancelled'
            THEN DATEDIFF('day', FPO.ORDER_DATE, FPO.ACTUAL_DELIVERY_DATE)
    END)
        AS AVG_ACTUAL_LEAD_DAYS
FROM LINES AS FPO
LEFT JOIN {{ source('pub_reference_data', 'dim_date') }} AS DD
    ON FPO.ORDER_DATE_KEY = DD.DATE_KEY
LEFT JOIN {{ current_keys('dim_location') }} AS LOC
    ON FPO.LOCATION_KEY = LOC.LOCATION_KEY
LEFT JOIN {{ source('pub_reference_data', 'dim_vendor') }} AS DV
    ON FPO.VENDOR_KEY = DV.VENDOR_KEY
GROUP BY
    FPO.ORDER_DATE_KEY,
    DD.FULL_DATE,
    FPO.VENDOR_KEY,
    COALESCE(DV.VENDOR_NAME, 'Unknown vendor'),
    DV.VENDOR_TYPE,
    FPO.LOCATION_KEY,
    COALESCE(LOC.LOCATION_NAME, 'Unknown location')
