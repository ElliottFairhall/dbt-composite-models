-- From sql_scripts/30_MODELS_DB/CUSTOMERS/V039__views_wave1/V00262__VW_STG_LOYALTY_ACTIVITY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customers' in var('domains'))),
    materialized='view'
) }}

SELECT
    FMA.MEMBERSHIP_KEY,
    FMA.CUSTOMER_KEY,
    FMA.DATE_KEY,
    FMA.POINTS_EARNED,
    FMA.POINTS_REDEEMED,
    FMA.QUALIFYING_SPEND_AMOUNT,
    FMA.TIER_NAME_BEFORE,
    FMA.TIER_NAME_AFTER,
    FMA.RECORD_UPDATED_TIMESTAMP
FROM {{ current_keys('fact_membership_activity') }} AS FMA
