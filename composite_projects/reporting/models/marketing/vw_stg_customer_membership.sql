-- From sql_scripts/30_MODELS_DB/MARKETING/V039__views_wave1/V00251__VW_STG_CUSTOMER_MEMBERSHIP.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customers' in var('domains') and 'reference_data' in var('domains'))),
    materialized='view'
) }}

SELECT
    MS.CUSTOMER_KEY,
    MS.PROGRAM_NAME,
    MS.MEMBERSHIP_TIER,
    MS.MEMBERSHIP_STATUS,
    MS.POINTS_BALANCE,
    MS.AUTO_RENEW,
    MS.IS_PAID_MEMBERSHIP,
    MS.LAST_ACTIVITY_DATE,
    MS.MEMBER_LIFETIME_VALUE,
    LA.POINTS_EARNED,
    LA.POINTS_REDEEMED,
    LA.QUALIFYING_SPEND_AMOUNT,
    LA.TIER_NAME_BEFORE,
    LA.TIER_NAME_AFTER,
    DD.FULL_DATE AS ACTIVITY_DATE
FROM {{ ref('vw_stg_membership_status') }} AS MS
LEFT JOIN {{ ref('vw_stg_loyalty_activity') }} AS LA
    ON MS.MEMBERSHIP_KEY = LA.MEMBERSHIP_KEY
LEFT JOIN {{ source('pub_reference_data', 'dim_date') }} AS DD
    ON LA.DATE_KEY = DD.DATE_KEY
