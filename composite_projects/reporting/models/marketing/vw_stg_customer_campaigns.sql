-- From sql_scripts/30_MODELS_DB/MARKETING/V039__views_wave1/V00249__VW_STG_CUSTOMER_CAMPAIGNS.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('marketing' in var('domains') and 'reference_data' in var('domains'))),
    materialized='view'
) }}

SELECT
    FCP.CUSTOMER_KEY,
    FCP.CAMPAIGN_KEY,
    FCP.EVENT_TIMESTAMP,
    FCP.SENT_COUNT,
    FCP.DELIVERED_COUNT,
    FCP.OPENED_COUNT,
    FCP.CLICKED_COUNT,
    FCP.CONVERTED_COUNT,
    FCP.CONVERSION_VALUE,
    FCP.COST_AMOUNT,
    DC.CAMPAIGN_NAME,
    DC.CAMPAIGN_TYPE,
    DC.PRIMARY_PLATFORM AS CAMPAIGN_CHANNEL
FROM {{ current_keys('fact_campaign_performance') }} AS FCP
LEFT JOIN {{ as_now('dim_campaign', 'campaign_key') }} AS DC
    ON FCP.CAMPAIGN_KEY = DC.VERSION_KEY
WHERE FCP.CUSTOMER_KEY <> '-1'
