-- From sql_scripts/30_MODELS_DB/CUSTOMERS/V039__views_wave1/V00263__VW_STG_MEMBERSHIP_STATUS.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customers' in var('domains'))),
    materialized='view'
) }}

SELECT
    DM.MEMBERSHIP_KEY,
    DM.CUSTOMER_KEY,
    DM.PROGRAM_NAME,
    DM.MEMBERSHIP_TIER,
    DM.MEMBERSHIP_STATUS,
    DM.POINTS_BALANCE,
    DM.AUTO_RENEW,
    DM.IS_PAID_MEMBERSHIP,
    DM.LAST_ACTIVITY_DATE,
    DM.MEMBER_LIFETIME_VALUE
FROM {{ current_keys('dim_membership') }} AS DM
WHERE
    DM.IS_CURRENT
    AND DM.MEMBERSHIP_KEY <> '-1'  -- the unknown member
