-- From sql_scripts/30_MODELS_DB/SUPPLY_CHAIN/V033__dynamic_tables_wave1/V00334__DT_RECEIVING_QUALITY_SUMMARY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('products' in var('domains') and 'reference_data' in var('domains') and 'supply_chain' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- What arrived each day, by vendor, place and product. The vendor and the currency come from the order
-- line the goods were received against, and money is in the reporting currency at the average rate of
-- the day they arrived. A place, vendor or product we do not know is still goods that arrived.
WITH PO_LINE AS (
    SELECT
        PURCHASE_ORDER_ID,
        PURCHASE_ORDER_LINE_NUMBER,
        MAX(VENDOR_KEY)    AS VENDOR_KEY,
        MAX(CURRENCY_CODE) AS CURRENCY_CODE
    FROM {{ current_keys('fact_purchase_order') }}
    GROUP BY PURCHASE_ORDER_ID, PURCHASE_ORDER_LINE_NUMBER
),

RECEIPTS AS (
    SELECT
        FR.RECEIVING_DATE_KEY,
        PL.VENDOR_KEY,
        FR.LOCATION_KEY,
        FR.PRODUCT_KEY,
        FR.PURCHASE_ORDER_ID,
        FR.RECEIPT_NUMBER,
        FR.RECEIVED_QUANTITY,
        FR.QUANTITY_REJECTED,
        FR.REJECTION_REASON,
        FR.TEMPERATURE_ON_RECEIPT_F,
        FR.RECEIVED_UNIT_COST * {{ fx_rate('FX', "COALESCE(PL.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }} AS UNIT_COST_USD
    FROM {{ current_keys('fact_receiving') }} AS FR
    LEFT JOIN PO_LINE AS PL
        ON
            FR.PURCHASE_ORDER_ID = PL.PURCHASE_ORDER_ID
            AND FR.PURCHASE_ORDER_LINE_NUMBER = PL.PURCHASE_ORDER_LINE_NUMBER
    {{ fx_join('FX', "COALESCE(PL.CURRENCY_CODE, " ~ reporting_currency() ~ ")", "TO_DATE(TO_VARCHAR(FR.RECEIVING_DATE_KEY), 'YYYYMMDD')", 'Average') }}
)

SELECT
    FR.RECEIVING_DATE_KEY,
    DD.FULL_DATE AS RECEIPT_DATE,
    FR.VENDOR_KEY,
    COALESCE(DV.VENDOR_NAME, 'Unknown vendor') AS VENDOR_NAME,
    FR.LOCATION_KEY,
    COALESCE(LOC.LOCATION_NAME, 'Unknown location') AS LOCATION_NAME,
    FR.PRODUCT_KEY,
    COALESCE(DP.PRODUCT_NAME, 'Unknown product') AS PRODUCT_NAME,
    COUNT(DISTINCT FR.PURCHASE_ORDER_ID) AS PURCHASE_ORDER_COUNT,
    COUNT(DISTINCT FR.RECEIPT_NUMBER) AS RECEIPT_COUNT,
    SUM(FR.RECEIVED_QUANTITY) AS RECEIVED_QUANTITY,
    SUM(FR.UNIT_COST_USD * FR.RECEIVED_QUANTITY) AS RECEIVED_COST,
    SUM(FR.QUANTITY_REJECTED) AS QUANTITY_REJECTED,
    SUM(FR.QUANTITY_REJECTED * FR.UNIT_COST_USD) AS REJECTED_COST,
    AVG(FR.TEMPERATURE_ON_RECEIPT_F) AS AVG_RECEIPT_TEMPERATURE_F,
    SUM(CASE WHEN FR.REJECTION_REASON IS NOT NULL THEN 1 ELSE 0 END)
        AS REJECTION_EVENT_COUNT,
    CASE
        WHEN (SUM(FR.RECEIVED_QUANTITY) + SUM(FR.QUANTITY_REJECTED)) > 0
            THEN
                SUM(FR.QUANTITY_REJECTED)
                / NULLIF(SUM(FR.RECEIVED_QUANTITY) + SUM(FR.QUANTITY_REJECTED), 0)
    END AS REJECTION_RATE
FROM RECEIPTS AS FR
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS DD
    ON FR.RECEIVING_DATE_KEY = DD.DATE_KEY
LEFT JOIN {{ current_keys('dim_location') }} AS LOC
    ON FR.LOCATION_KEY = LOC.LOCATION_KEY
LEFT JOIN {{ source('pub_products', 'dim_product') }} AS DP
    ON FR.PRODUCT_KEY = DP.PRODUCT_KEY
LEFT JOIN {{ source('pub_reference_data', 'dim_vendor') }} AS DV
    ON FR.VENDOR_KEY = DV.VENDOR_KEY
GROUP BY
    FR.RECEIVING_DATE_KEY,
    DD.FULL_DATE,
    FR.VENDOR_KEY,
    COALESCE(DV.VENDOR_NAME, 'Unknown vendor'),
    FR.LOCATION_KEY,
    COALESCE(LOC.LOCATION_NAME, 'Unknown location'),
    FR.PRODUCT_KEY,
    COALESCE(DP.PRODUCT_NAME, 'Unknown product')
