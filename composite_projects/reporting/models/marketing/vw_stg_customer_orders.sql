-- From sql_scripts/30_MODELS_DB/MARKETING/V039__views_wave1/V00252__VW_STG_CUSTOMER_ORDERS.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('orders' in var('domains'))),
    materialized='view'
) }}

SELECT
    CUSTOMER_KEY,
    ORDER_ID,
    ORDER_LINE_KEY,
    ORDER_TIMESTAMP,
    LINE_TOTAL_AMOUNT,
    LINE_COST_AMOUNT,
    LINE_PROFIT_AMOUNT,
    QUANTITY,
    LINE_DISCOUNT_AMOUNT,
    LINE_TAX_AMOUNT,
    PROMOTION_KEY,
    ORDER_PROMOTION_KEY,
    PROMO_DISCOUNT_AMOUNT,
    PROMO_POINTS_APPLIED
FROM {{ ref('vw_stg_orders') }}
WHERE CUSTOMER_KEY <> '-1'
