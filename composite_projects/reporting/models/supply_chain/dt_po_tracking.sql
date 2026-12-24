-- From sql_scripts/30_MODELS_DB/SUPPLY_CHAIN/V033__dynamic_tables_wave1/V01377__DT_PO_TRACKING.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'supply_chain' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Orders by month, vendor and status. Money is in the reporting currency at the average rate of the
-- order day, and a cancelled order is spend of nothing. Received quantity is what the receipts say,
-- not the damaged quantity on the order line.
WITH RECEIVED AS (
    SELECT
        PURCHASE_ORDER_ID,
        PURCHASE_ORDER_LINE_NUMBER,
        SUM(RECEIVED_QUANTITY)  AS RECEIVED_QTY,
        SUM(QUANTITY_REJECTED)  AS REJECTED_QTY
    FROM {{ current_keys('fact_receiving') }}
    GROUP BY PURCHASE_ORDER_ID, PURCHASE_ORDER_LINE_NUMBER
),

LINES AS (
    SELECT
        F.PURCHASE_ORDER_ID,
        F.VENDOR_KEY,
        F.STATUS,
        F.ORDER_DATE_KEY,
        F.ORDER_QUANTITY,
        F.EXPECTED_DELIVERY_DATE,
        F.ACTUAL_DELIVERY_DATE,
        F.TOTAL_COST * {{ fx_rate('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }} AS TOTAL_COST_USD,
        COALESCE(R.RECEIVED_QTY, 0) AS RECEIVED_QTY,
        COALESCE(R.REJECTED_QTY, 0) AS REJECTED_QTY
    FROM {{ current_keys('fact_purchase_order') }} AS F
    {{ fx_join('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")", "TO_DATE(TO_VARCHAR(f.ORDER_DATE_KEY), 'YYYYMMDD')", 'Average') }}
    LEFT JOIN RECEIVED AS R
        ON
            R.PURCHASE_ORDER_ID = F.PURCHASE_ORDER_ID
            AND R.PURCHASE_ORDER_LINE_NUMBER = F.PURCHASE_ORDER_LINE_NUMBER
)

SELECT
    D.YEAR,
    D.MONTH_NUMBER,
    D.MONTH_NAME,
    COALESCE(V.VENDOR_KEY, F.VENDOR_KEY)                              AS VENDOR_KEY,
    COALESCE(V.VENDOR_NAME, 'Unknown vendor')                         AS VENDOR_NAME,
    V.VENDOR_TYPE,
    F.STATUS,
    COUNT(DISTINCT F.PURCHASE_ORDER_ID)                               AS ORDER_COUNT,
    SUM(CASE WHEN F.STATUS = 'Cancelled' THEN 0 ELSE F.ORDER_QUANTITY END) AS TOTAL_QUANTITY_ORDERED,
    SUM(F.RECEIVED_QTY)                                               AS TOTAL_QUANTITY_RECEIVED,
    SUM(F.REJECTED_QTY)                                               AS QUANTITY_REJECTED,
    SUM(CASE WHEN F.STATUS = 'Cancelled' THEN 0 ELSE F.TOTAL_COST_USD END) AS TOTAL_SPEND,
    SUM(CASE WHEN F.ACTUAL_DELIVERY_DATE IS NOT NULL THEN 1 ELSE 0 END) AS DELIVERED_COUNT,
    SUM(CASE WHEN F.ACTUAL_DELIVERY_DATE <= F.EXPECTED_DELIVERY_DATE THEN 1 ELSE 0 END) AS ON_TIME_COUNT,
    SUM(CASE WHEN F.ACTUAL_DELIVERY_DATE <= F.EXPECTED_DELIVERY_DATE THEN 1 ELSE 0 END)::FLOAT
    / NULLIF(SUM(CASE WHEN F.ACTUAL_DELIVERY_DATE IS NOT NULL THEN 1 ELSE 0 END), 0) AS ON_TIME_DELIVERY_RATE,
    SUM(CASE
        WHEN
            F.ACTUAL_DELIVERY_DATE IS NULL
            AND F.STATUS NOT IN ('Cancelled', 'Closed')
            AND F.EXPECTED_DELIVERY_DATE < CURRENT_DATE() THEN 1
        ELSE 0
    END) AS OVERDUE_OPEN_COUNT
FROM LINES AS F
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS D
    ON F.ORDER_DATE_KEY = D.DATE_KEY
-- an order for a vendor we do not know is still money spent
LEFT JOIN {{ as_now('dim_vendor', 'vendor_key') }} AS V
    ON
        F.VENDOR_KEY = V.VERSION_KEY
        AND V.IS_CURRENT = TRUE
GROUP BY
    D.YEAR,
    D.MONTH_NUMBER,
    D.MONTH_NAME,
    COALESCE(V.VENDOR_KEY, F.VENDOR_KEY),
    COALESCE(V.VENDOR_NAME, 'Unknown vendor'),
    V.VENDOR_TYPE,
    F.STATUS
