-- From sql_scripts/30_MODELS_DB/SUPPLY_CHAIN/V039__views_wave1/V00330__VIEW_SUPPLY_CHAIN_RISK.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('products' in var('domains') and 'reference_data' in var('domains'))),
    materialized='view'
) }}

-- Stock about to run out: the latest count of every product at every place, sold out or under ten days
-- of supply, with the vendor last ordered from and how often that vendor delivers on time.
WITH LATEST AS (
    SELECT I.*
    FROM {{ current_keys('fact_inventory') }} AS I
    QUALIFY ROW_NUMBER() OVER (PARTITION BY I.PRODUCT_KEY, I.LOCATION_KEY ORDER BY I.DATE_KEY DESC) = 1
),

LAST_ORDER AS (
    SELECT
        F.PRODUCT_KEY,
        F.LOCATION_KEY,
        F.VENDOR_KEY
    FROM {{ current_keys('fact_purchase_order') }} AS F
    WHERE F.STATUS <> 'Cancelled'
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY F.PRODUCT_KEY, F.LOCATION_KEY
        ORDER BY F.ORDER_DATE_KEY DESC, F.PURCHASE_ORDER_ID DESC
    ) = 1
),

VENDOR_ON_TIME AS (
    SELECT
        F.VENDOR_KEY,
        SUM(CASE WHEN F.ACTUAL_DELIVERY_DATE <= F.EXPECTED_DELIVERY_DATE THEN 1 ELSE 0 END)
        / NULLIF(COUNT(F.ACTUAL_DELIVERY_DATE), 0) AS ON_TIME_PCT
    FROM {{ current_keys('fact_purchase_order') }} AS F
    WHERE F.STATUS <> 'Cancelled'
    GROUP BY F.VENDOR_KEY
)

SELECT
    I.PRODUCT_KEY,
    COALESCE(P.PRODUCT_NAME, 'Unknown product') AS PRODUCT_NAME,
    I.LOCATION_KEY,
    COALESCE(L.LOCATION_NAME, 'Unknown location') AS LOCATION_NAME,
    I.DATE_KEY AS SNAPSHOT_DATE,
    I.ENDING_INVENTORY_QTY,
    I.DAYS_OF_SUPPLY,
    V.VENDOR_NAME,
    V.RISK_RATING AS VENDOR_RISK_LEVEL,
    OT.ON_TIME_PCT AS VENDOR_ON_TIME_PCT,
    CASE
        WHEN COALESCE(I.IS_OUT_OF_STOCK, FALSE) OR I.DAYS_OF_SUPPLY < 5 THEN 'HIGH'
        WHEN I.DAYS_OF_SUPPLY < 10 THEN 'MEDIUM'
        ELSE 'LOW'
    END AS OVERALL_RISK_RATING
FROM LATEST AS I
LEFT JOIN {{ source('pub_products', 'dim_product') }} AS P ON I.PRODUCT_KEY = P.PRODUCT_KEY
LEFT JOIN {{ current_keys('dim_location') }} AS L ON I.LOCATION_KEY = L.LOCATION_KEY
LEFT JOIN LAST_ORDER AS LO ON I.PRODUCT_KEY = LO.PRODUCT_KEY AND I.LOCATION_KEY = LO.LOCATION_KEY
LEFT JOIN {{ source('pub_reference_data', 'dim_vendor') }} AS V ON LO.VENDOR_KEY = V.VENDOR_KEY
LEFT JOIN VENDOR_ON_TIME AS OT ON LO.VENDOR_KEY = OT.VENDOR_KEY
WHERE COALESCE(I.IS_OUT_OF_STOCK, FALSE) OR I.DAYS_OF_SUPPLY < 10
