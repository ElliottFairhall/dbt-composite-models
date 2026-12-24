-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01284__DT_VENDOR_SCORECARD_MONTHLY.sql
{#- Full refresh: Snowflake fails to load this one incrementally (internal error, December 2026). -#}
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'supply_chain' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode='FULL',
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH VENDOR_MONTHLY AS (
    SELECT
        VP.MONTH_START_DATE,
        VP.VENDOR_KEY,
        DV.VENDOR_ID,
        DV.VENDOR_NAME,
        DV.VENDOR_TYPE,
        DV.COUNTRY_CODE,
        DV.PREFERRED_VENDOR_FLAG,
        DV.LEAD_TIME_DAYS,
        DV.PAYMENT_TERMS,
        DV.SPEND_CATEGORY,
        VP.TOTAL_ORDERS,
        VP.ON_TIME_ORDERS,
        VP.ON_TIME_PCT,
        VP.QUALITY_SCORE,
        VP.RISK_LEVEL
    FROM {{ current_keys('fact_vendor_performance_monthly') }} AS VP
    LEFT JOIN {{ as_now('dim_vendor', 'vendor_key') }} AS DV
        ON
            VP.VENDOR_KEY = DV.VERSION_KEY
            AND DV.IS_CURRENT = TRUE
)

SELECT
    V.MONTH_START_DATE,
    V.VENDOR_KEY,
    V.VENDOR_ID,
    V.VENDOR_NAME,
    V.VENDOR_TYPE,
    V.COUNTRY_CODE,
    V.PREFERRED_VENDOR_FLAG,
    V.LEAD_TIME_DAYS,
    V.PAYMENT_TERMS,
    V.SPEND_CATEGORY,
    V.TOTAL_ORDERS,
    V.ON_TIME_ORDERS,
    V.ON_TIME_PCT,
    V.QUALITY_SCORE,
    V.RISK_LEVEL,
    P.ON_TIME_PCT                                                           AS PRIOR_MONTH_ON_TIME_PCT,
    P.QUALITY_SCORE                                                         AS PRIOR_MONTH_QUALITY_SCORE,
    P.TOTAL_ORDERS                                                          AS PRIOR_MONTH_TOTAL_ORDERS,
    (V.ON_TIME_PCT - P.ON_TIME_PCT)                                       AS ON_TIME_PCT_MOM_CHANGE,
    (V.QUALITY_SCORE - P.QUALITY_SCORE)                                     AS QUALITY_SCORE_MOM_CHANGE,
    (V.TOTAL_ORDERS - P.TOTAL_ORDERS)                                      AS ORDERS_MOM_CHANGE,
    CASE
        WHEN V.ON_TIME_PCT >= 95 AND V.QUALITY_SCORE >= 90 THEN 'Preferred'
        WHEN V.ON_TIME_PCT >= 85 AND V.QUALITY_SCORE >= 75 THEN 'Approved'
        WHEN V.ON_TIME_PCT >= 70 OR V.QUALITY_SCORE >= 60 THEN 'Conditional'
        ELSE 'At Risk'
    END                                                                     AS VENDOR_TIER,
    ROUND((V.ON_TIME_PCT * 0.6) + (V.QUALITY_SCORE * 0.4), 2)              AS COMPOSITE_SCORE
FROM VENDOR_MONTHLY AS V
-- the calendar month before, which has no row if the vendor had no orders in it
LEFT JOIN VENDOR_MONTHLY AS P
    ON
        P.VENDOR_KEY = V.VENDOR_KEY
        AND P.MONTH_START_DATE = DATEADD('month', -1, V.MONTH_START_DATE)
