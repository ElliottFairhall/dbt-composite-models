-- From sql_scripts/30_MODELS_DB/ORDERS/V039__views_wave1/V00230__VW_STG_ORDERS.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('orders' in var('domains'))),
    materialized='view'
) }}

SELECT
    FO.CUSTOMER_KEY,
    FO.ORDER_ID,
    FO.ORDER_LINE_KEY,
    FO.ORDER_TIMESTAMP,
    FO.LINE_TOTAL_AMOUNT,
    FO.LINE_COST_AMOUNT,
    FO.LINE_PROFIT_AMOUNT,
    FO.QUANTITY,
    FO.LINE_DISCOUNT_AMOUNT,
    FO.LINE_TAX_AMOUNT,
    BOP.PROMOTION_KEY,
    BOP.ORDER_PROMOTION_KEY,
    COALESCE(BOP.DISCOUNT_AMOUNT * FO.FX_RATE, 0) AS PROMO_DISCOUNT_AMOUNT,
    COALESCE(BOP.LOYALTY_POINTS_APPLIED, 0) AS PROMO_POINTS_APPLIED
FROM {{ sales_lines(not_cancelled(current_keys('fact_order'))) }} AS FO
LEFT JOIN {{ current_keys('bridge_order_promotion') }} AS BOP
    ON FO.ORDER_LINE_KEY = BOP.ORDER_LINE_KEY
