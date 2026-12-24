-- From sql_scripts/30_MODELS_DB/SUPPLY_CHAIN/V039__views_wave1/V00331__VW_STG_PURCHASE_ORDERS.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('supply_chain' in var('domains'))),
    materialized='view'
) }}

SELECT
    FPO.PURCHASE_ORDER_ID,
    FPO.PRODUCT_KEY,
    FPO.VENDOR_KEY,
    FPO.LOCATION_KEY,
    FPO.ORDER_DATE_KEY,
    FPO.EXPECTED_DELIVERY_DATE,
    FPO.ORDER_QUANTITY,
    FPO.UNIT_COST,
    FPO.TOTAL_COST,
    FPO.CURRENCY_CODE,
    FPO.STATUS
FROM {{ current_keys('fact_purchase_order') }} AS FPO
