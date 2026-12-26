{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('products' in var('domains'))),
    materialized='view'
) }}

SELECT
    FI.PRODUCT_KEY,
    FI.LOCATION_KEY,
    FI.DATE_KEY,
    FI.ENDING_INVENTORY_QTY,
    FI.SOLD_QTY,
    FI.WASTE_QTY
FROM {{ current_keys('fact_inventory') }} AS FI
