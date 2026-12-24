-- From sql_scripts/30_MODELS_DB/SUPPLY_CHAIN/V033__dynamic_tables_wave1/V00335__DT_VENDOR_PERFORMANCE.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('products' in var('domains') and 'reference_data' in var('domains') and 'supply_chain' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='60 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- A vendor's day at a place: what was ordered on the day it was ordered and what arrived on the day it
-- arrived, so a delivery is never lost for landing on another day than its order. Cancelled lines are
-- left out and money is in the reporting currency. Lead times carry their totals and counts so any
-- longer period can be averaged fairly.
WITH ORDERS AS (
    SELECT
        TO_DATE(TO_VARCHAR(F.ORDER_DATE_KEY), 'YYYYMMDD') AS METRIC_DATE,
        F.VENDOR_KEY,
        F.LOCATION_KEY,
        SUM(F.TOTAL_COST * {{ fx_rate('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }}) AS PO_COST,
        SUM(F.ORDER_QUANTITY) AS PO_QUANTITY,
        COUNT(*) AS PO_LINE_COUNT,
        SUM(CASE WHEN F.ACTUAL_DELIVERY_DATE <= F.EXPECTED_DELIVERY_DATE THEN 1 ELSE 0 END) AS ON_TIME_LINE_COUNT,
        COUNT(F.ACTUAL_DELIVERY_DATE) AS DELIVERED_LINE_COUNT,
        SUM(DATEDIFF('day', TO_DATE(TO_VARCHAR(F.ORDER_DATE_KEY), 'YYYYMMDD'), F.EXPECTED_DELIVERY_DATE)) AS PLANNED_LEAD_DAYS_TOTAL,
        SUM(DATEDIFF('day', TO_DATE(TO_VARCHAR(F.ORDER_DATE_KEY), 'YYYYMMDD'), F.ACTUAL_DELIVERY_DATE)) AS ACTUAL_LEAD_DAYS_TOTAL
    FROM {{ current_keys('fact_purchase_order') }} AS F
    {{ fx_join('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")", "TO_DATE(TO_VARCHAR(f.ORDER_DATE_KEY), 'YYYYMMDD')", 'Average') }}
    WHERE F.STATUS <> 'Cancelled'
    GROUP BY 1, 2, 3
),

RECEIPTS AS (
    SELECT
        FR.RECEIPT_DATE AS METRIC_DATE,
        FR.VENDOR_KEY,
        FR.LOCATION_KEY,
        SUM(FR.RECEIVED_QUANTITY) AS RECEIVED_QUANTITY,
        SUM(FR.QUANTITY_REJECTED) AS REJECTED_QUANTITY,
        SUM(FR.RECEIVED_COST) AS RECEIVED_COST
    FROM {{ ref('dt_receiving_quality_summary') }} AS FR
    GROUP BY 1, 2, 3
),

KEYS AS (
    SELECT
        METRIC_DATE,
        VENDOR_KEY,
        LOCATION_KEY
    FROM ORDERS
    UNION DISTINCT
    SELECT
        METRIC_DATE,
        VENDOR_KEY,
        LOCATION_KEY
    FROM RECEIPTS
)

SELECT
    K.METRIC_DATE,
    K.VENDOR_KEY,
    COALESCE(VEND.VENDOR_NAME, 'Unknown vendor') AS VENDOR_NAME,
    VEND.VENDOR_TYPE,
    K.LOCATION_KEY,
    COALESCE(LOC.LOCATION_NAME, 'Unknown location') AS LOCATION_NAME,
    LOC.MARKET,
    ZEROIFNULL(PO.PO_COST) AS PO_COST,
    ZEROIFNULL(PO.PO_QUANTITY) AS ORDERED_QUANTITY,
    ZEROIFNULL(PO.PO_LINE_COUNT) AS PO_LINE_COUNT,
    ZEROIFNULL(PO.ON_TIME_LINE_COUNT) AS ON_TIME_LINE_COUNT,
    ZEROIFNULL(PO.DELIVERED_LINE_COUNT) AS DELIVERED_LINE_COUNT,
    PO.PLANNED_LEAD_DAYS_TOTAL,
    PO.ACTUAL_LEAD_DAYS_TOTAL,
    PO.PLANNED_LEAD_DAYS_TOTAL / NULLIF(PO.PO_LINE_COUNT, 0) AS AVG_PLANNED_LEAD_DAYS,
    PO.ACTUAL_LEAD_DAYS_TOTAL / NULLIF(PO.DELIVERED_LINE_COUNT, 0) AS AVG_ACTUAL_LEAD_DAYS,
    ZEROIFNULL(RC.RECEIVED_QUANTITY) AS RECEIVED_QUANTITY,
    ZEROIFNULL(RC.REJECTED_QUANTITY) AS REJECTED_QUANTITY,
    ZEROIFNULL(RC.RECEIVED_COST) AS RECEIVED_COST
FROM KEYS AS K
LEFT JOIN ORDERS AS PO
    ON
        K.METRIC_DATE = PO.METRIC_DATE
        AND K.VENDOR_KEY IS NOT DISTINCT FROM PO.VENDOR_KEY
        AND K.LOCATION_KEY IS NOT DISTINCT FROM PO.LOCATION_KEY
LEFT JOIN RECEIPTS AS RC
    ON
        K.METRIC_DATE = RC.METRIC_DATE
        AND K.VENDOR_KEY IS NOT DISTINCT FROM RC.VENDOR_KEY
        AND K.LOCATION_KEY IS NOT DISTINCT FROM RC.LOCATION_KEY
LEFT JOIN {{ source('pub_reference_data', 'dim_vendor') }} AS VEND
    ON K.VENDOR_KEY = VEND.VENDOR_KEY
LEFT JOIN {{ current_keys('dim_location') }} AS LOC
    ON K.LOCATION_KEY = LOC.LOCATION_KEY
