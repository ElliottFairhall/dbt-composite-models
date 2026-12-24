-- From sql_scripts/30_MODELS_DB/MARKETING/V039__views_wave1/V00248__VW_MARKETING_CHANNEL_SCORECARD.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customers' in var('domains') and 'marketing' in var('domains') and 'orders' in var('domains') and 'reference_data' in var('domains'))),
    materialized='view'
) }}

-- A customer touched on two days of the week is one customer that week, so the weekly count is worked out from the
-- touchpoints, not added up from the daily report. Touches count on a day the campaign was running, as they do daily.
WITH WEEKLY_CUSTOMERS AS (
    SELECT
        DATE_TRUNC('WEEK', DD.FULL_DATE) AS WEEK_START_DATE,
        K.CHANNEL_NAME,
        K.CAMPAIGN_PROGRAM,
        COUNT(DISTINCT CTP.CUSTOMER_KEY) AS UNIQUE_CUSTOMERS_TOUCHED
    FROM {{ current_keys('fact_customer_touchpoint') }} AS CTP
    INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS DD
        ON CTP.DATE_KEY = DD.DATE_KEY
    INNER JOIN (
        SELECT DISTINCT
            FCP.DATE_KEY,
            FCP.CAMPAIGN_KEY,
            COALESCE(DC.PRIMARY_PLATFORM, FCP.EVENT_TYPE, 'UNSPECIFIED') AS CHANNEL_NAME,
            DC.CAMPAIGN_CATEGORY AS CAMPAIGN_PROGRAM
        FROM {{ current_keys('fact_campaign_performance') }} AS FCP
        LEFT JOIN {{ as_now('dim_campaign', 'campaign_key') }} AS DC
            ON FCP.CAMPAIGN_KEY = DC.VERSION_KEY
    ) AS K
        ON
            CTP.DATE_KEY = K.DATE_KEY
            AND CTP.CAMPAIGN_KEY = K.CAMPAIGN_KEY
    WHERE CTP.CUSTOMER_KEY <> '-1'  -- the unknown member is not a customer
    GROUP BY DATE_TRUNC('WEEK', DD.FULL_DATE), K.CHANNEL_NAME, K.CAMPAIGN_PROGRAM
),

DAILY AS (
    SELECT
        CHANNEL_NAME,
        CAMPAIGN_PROGRAM,
        DATE_TRUNC('WEEK', METRIC_DATE) AS WEEK_START_DATE,
        SUM(MESSAGES_SENT) AS MESSAGES_SENT,
        SUM(MESSAGES_DELIVERED) AS MESSAGES_DELIVERED,
        SUM(OPENS) AS OPENS,
        SUM(CLICKS) AS CLICKS,
        SUM(CONVERSIONS) AS CONVERSIONS,
        SUM(CHANNEL_SPEND) AS CHANNEL_SPEND,
        SUM(ATTRIBUTED_CONVERSION_VALUE) AS ATTRIBUTED_REVENUE,
        SUM(TOUCHPOINT_COUNT) AS TOUCHPOINT_COUNT,
        SUM(TOUCH_ATTRIBUTED_REVENUE) AS TOUCH_ATTRIBUTED_REVENUE,
        SUM(ORDER_CHANNEL_REVENUE) AS DIRECT_ORDER_REVENUE,
        CASE
            WHEN SUM(MESSAGES_DELIVERED) = 0 THEN NULL
            ELSE SUM(OPENS) / NULLIF(SUM(MESSAGES_DELIVERED), 0)
        END AS OPEN_RATE,
        CASE
            WHEN SUM(OPENS) = 0 THEN NULL
            ELSE SUM(CLICKS) / NULLIF(SUM(OPENS), 0)
        END AS CTR,
        CASE
            WHEN SUM(CLICKS) = 0 THEN NULL
            ELSE SUM(CONVERSIONS) / NULLIF(SUM(CLICKS), 0)
        END AS CVR,
        CASE
            WHEN SUM(CHANNEL_SPEND) = 0 THEN NULL
            ELSE SUM(ATTRIBUTED_CONVERSION_VALUE) / NULLIF(SUM(CHANNEL_SPEND), 0)
        END AS ROAS
    FROM {{ ref('dt_channel_spend_revenue') }}
    GROUP BY
        DATE_TRUNC('WEEK', METRIC_DATE),
        CHANNEL_NAME,
        CAMPAIGN_PROGRAM
)

SELECT
    D.*,
    W.UNIQUE_CUSTOMERS_TOUCHED
FROM DAILY AS D
LEFT JOIN WEEKLY_CUSTOMERS AS W
    ON
        D.WEEK_START_DATE = W.WEEK_START_DATE
        AND D.CHANNEL_NAME = W.CHANNEL_NAME
        AND D.CAMPAIGN_PROGRAM IS NOT DISTINCT FROM W.CAMPAIGN_PROGRAM
