-- From sql_scripts/30_MODELS_DB/MARKETING/V033__dynamic_tables_wave1/V00257__DT_PROMOTION_PERFORMANCE.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('marketing' in var('domains') and 'orders' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='30 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    FO.DATE_KEY,
    DD.FULL_DATE AS ORDER_DATE,
    BOP.PROMOTION_KEY,
    DPROMO.PROMOTION_NAME,
    DPROMO.PROMOTION_TYPE,
    DPROMO.PROMOTION_CATEGORY,
    FO.LOCATION_KEY,
    LOC.LOCATION_NAME,
    FO.ORDER_CHANNEL,
    COUNT(DISTINCT FO.ORDER_ID) AS ORDERS_WITH_PROMO,
    COUNT(*) AS PROMO_LINE_COUNT,
    SUM(FO.QUANTITY) AS PROMO_UNITS,
    -- gross is before discount and tax; a line total is already net of the discount and includes tax
    SUM(FO.QUANTITY * FO.UNIT_PRICE) AS GROSS_SALES_WITH_PROMO,
    SUM(BOP.DISCOUNT_AMOUNT * FO.FX_RATE) AS DISCOUNT_AMOUNT,
    SUM(BOP.LOYALTY_POINTS_APPLIED) AS LOYALTY_POINTS_APPLIED,
    SUM(FO.QUANTITY * FO.UNIT_PRICE - BOP.DISCOUNT_AMOUNT * FO.FX_RATE) AS NET_SALES_AFTER_DISCOUNT,
    SUM(FO.LINE_COST_AMOUNT) AS PROMO_COGS,
    SUM(FO.QUANTITY * FO.UNIT_PRICE - BOP.DISCOUNT_AMOUNT * FO.FX_RATE - FO.LINE_COST_AMOUNT)
        AS PROMO_GROSS_PROFIT,
    CASE
        WHEN SUM(FO.QUANTITY * FO.UNIT_PRICE) > 0
            THEN SUM(BOP.DISCOUNT_AMOUNT * FO.FX_RATE) / NULLIF(SUM(FO.QUANTITY * FO.UNIT_PRICE), 0)
    END AS DISCOUNT_RATE,
    CASE
        WHEN SUM(BOP.DISCOUNT_AMOUNT * FO.FX_RATE) <> 0
            THEN
                SUM(FO.QUANTITY * FO.UNIT_PRICE - BOP.DISCOUNT_AMOUNT * FO.FX_RATE - FO.LINE_COST_AMOUNT)
                / NULLIF(SUM(BOP.DISCOUNT_AMOUNT * FO.FX_RATE), 0)
    END AS PROMO_ROI
FROM {{ sales_lines(not_cancelled(current_keys('fact_order'))) }} AS FO
INNER JOIN {{ current_keys('bridge_order_promotion') }} AS BOP
    ON FO.ORDER_LINE_KEY = BOP.ORDER_LINE_KEY
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS DD
    ON FO.DATE_KEY = DD.DATE_KEY
INNER JOIN {{ current_keys('dim_location') }} AS LOC
    ON FO.LOCATION_KEY = LOC.LOCATION_KEY
LEFT JOIN {{ source('pub_reference_data', 'dim_promotion') }} AS DPROMO
    ON BOP.PROMOTION_KEY = DPROMO.PROMOTION_KEY
GROUP BY
    FO.DATE_KEY,
    DD.FULL_DATE,
    BOP.PROMOTION_KEY,
    DPROMO.PROMOTION_NAME,
    DPROMO.PROMOTION_TYPE,
    DPROMO.PROMOTION_CATEGORY,
    FO.LOCATION_KEY,
    LOC.LOCATION_NAME,
    FO.ORDER_CHANNEL
