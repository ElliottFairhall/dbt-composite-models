-- From sql_scripts/30_MODELS_DB/MARKETING/V039__views_wave1/V00250__VW_STG_CUSTOMER_INTERACTIONS.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customer_service' in var('domains') and 'reference_data' in var('domains'))),
    materialized='view'
) }}

SELECT
    I.CUSTOMER_KEY,
    I.INTERACTION_KEY,
    I.DATE_KEY,
    I.CHANNEL_KEY,
    CH.CHANNEL_NAME,
    CH.CHANNEL_GROUP,
    I.INTERACTION_TYPE,
    I.EVENT_COUNT,
    I.SATISFACTION_SCORE,
    I.RECORD_UPDATED_TIMESTAMP,

    CASE WHEN CH.CHANNEL_GROUP = 'Digital' THEN 1 ELSE 0 END AS IS_DIGITAL,
    CASE WHEN CH.CHANNEL_NAME ILIKE 'Social%' OR I.INTERACTION_TYPE ILIKE 'Social%' THEN 1 ELSE 0 END AS IS_SOCIAL,
    CASE WHEN CH.CHANNEL_NAME ILIKE '%Email%' OR I.INTERACTION_TYPE ILIKE '%Email%' THEN 1 ELSE 0 END AS IS_EMAIL,
    CASE WHEN CH.CHANNEL_NAME ILIKE '%Chat%' OR I.INTERACTION_TYPE ILIKE '%Chat%' THEN 1 ELSE 0 END AS IS_CHAT,
    CASE
        WHEN
            CH.CHANNEL_NAME ILIKE '%Call%'
            OR CH.CHANNEL_NAME ILIKE '%Voice%'
            OR I.INTERACTION_TYPE ILIKE '%Call%'
            OR I.INTERACTION_TYPE ILIKE '%Voice%'
            THEN 1
        ELSE 0
    END AS IS_VOICE
FROM {{ current_keys('fact_customer_interaction') }} AS I
LEFT JOIN {{ source('pub_reference_data', 'dim_channel') }} AS CH
    ON I.CHANNEL_KEY = CH.CHANNEL_KEY
WHERE I.CUSTOMER_KEY <> '-1'
