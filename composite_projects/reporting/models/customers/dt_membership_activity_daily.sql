-- From sql_scripts/30_MODELS_DB/CUSTOMERS/V033__dynamic_tables_wave1/V00265__DT_MEMBERSHIP_ACTIVITY_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customers' in var('domains') and 'marketing' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='30 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    FM.DATE_KEY,
    DD.FULL_DATE AS ACTIVITY_DATE,
    FM.ACTIVITY_TYPE,
    FM.ACTIVITY_SUBTYPE,
    FM.PROMOTION_KEY,
    DPROMO.PROMOTION_NAME,
    SUM(FM.POINTS_EARNED) AS POINTS_EARNED,
    SUM(FM.POINTS_REDEEMED) AS POINTS_REDEEMED,
    SUM(FM.QUALIFYING_SPEND_AMOUNT) AS QUALIFYING_SPEND_AMOUNT,
    SUM(FM.ACTIVITY_VALUE_AMOUNT) AS ACTIVITY_VALUE_AMOUNT,
    SUM(CASE WHEN FM.TIER_NAME_BEFORE <> FM.TIER_NAME_AFTER THEN 1 ELSE 0 END)
        AS TIER_CHANGES,
    COUNT(*) AS ACTIVITY_COUNT
FROM {{ current_keys('fact_membership_activity') }} AS FM
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS DD
    ON FM.DATE_KEY = DD.DATE_KEY
LEFT JOIN {{ source('pub_reference_data', 'dim_promotion') }} AS DPROMO
    ON FM.PROMOTION_KEY = DPROMO.PROMOTION_KEY
GROUP BY
    FM.DATE_KEY,
    DD.FULL_DATE,
    FM.ACTIVITY_TYPE,
    FM.ACTIVITY_SUBTYPE,
    FM.PROMOTION_KEY,
    DPROMO.PROMOTION_NAME
