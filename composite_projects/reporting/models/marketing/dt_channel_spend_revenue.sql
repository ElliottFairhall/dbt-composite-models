-- From sql_scripts/30_MODELS_DB/MARKETING/V033__dynamic_tables_wave1/V00255__DT_CHANNEL_SPEND_REVENUE.sql
{#- Full refresh: Snowflake fails to load this one incrementally (internal error, December 2026). -#}
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('customers' in var('domains') and 'marketing' in var('domains') and 'orders' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode='FULL',
    target_lag='30 minutes',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Campaign, touchpoint and order figures are each totalled before they meet, so none repeats. Orders
-- belong to a channel and not to a programme: they are on the channel's row with no programme.
WITH SENDS AS (
    SELECT
        FCP.DATE_KEY,
        FCP.CAMPAIGN_KEY,
        COALESCE(DC.PRIMARY_PLATFORM, FCP.EVENT_TYPE, 'UNSPECIFIED') AS CHANNEL_NAME,
        DC.CAMPAIGN_CATEGORY AS CAMPAIGN_PROGRAM,
        FCP.SENT_COUNT,
        FCP.DELIVERED_COUNT,
        FCP.OPENED_COUNT,
        FCP.CLICKED_COUNT,
        FCP.CONVERTED_COUNT,
        FCP.COST_AMOUNT,
        FCP.CONVERSION_VALUE
    FROM {{ current_keys('fact_campaign_performance') }} AS FCP
    LEFT JOIN {{ as_now('dim_campaign', 'campaign_key') }} AS DC
        ON FCP.CAMPAIGN_KEY = DC.VERSION_KEY
),

CAMPAIGN_FIGURES AS (
    SELECT
        DATE_KEY,
        CHANNEL_NAME,
        CAMPAIGN_PROGRAM,
        SUM(SENT_COUNT) AS MESSAGES_SENT,
        SUM(DELIVERED_COUNT) AS MESSAGES_DELIVERED,
        SUM(OPENED_COUNT) AS OPENS,
        SUM(CLICKED_COUNT) AS CLICKS,
        SUM(CONVERTED_COUNT) AS CONVERSIONS,
        SUM(COST_AMOUNT) AS CHANNEL_SPEND,
        SUM(CONVERSION_VALUE) AS ATTRIBUTED_CONVERSION_VALUE
    FROM SENDS
    GROUP BY DATE_KEY, CHANNEL_NAME, CAMPAIGN_PROGRAM
),

TOUCH_FIGURES AS (
    SELECT
        K.DATE_KEY,
        K.CHANNEL_NAME,
        K.CAMPAIGN_PROGRAM,
        COUNT(*) AS TOUCHPOINT_COUNT,
        COUNT(DISTINCT CASE WHEN CTP.CUSTOMER_KEY <> '-1' THEN CTP.CUSTOMER_KEY END) AS UNIQUE_CUSTOMERS_TOUCHED,
        SUM(CTP.CONVERSION_VALUE) AS TOUCH_ATTRIBUTED_REVENUE
    FROM {{ current_keys('fact_customer_touchpoint') }} AS CTP
    INNER JOIN (
        SELECT DISTINCT
            DATE_KEY,
            CAMPAIGN_KEY,
            CHANNEL_NAME,
            CAMPAIGN_PROGRAM
        FROM SENDS
    ) AS K
        ON
            CTP.DATE_KEY = K.DATE_KEY
            AND CTP.CAMPAIGN_KEY = K.CAMPAIGN_KEY
    GROUP BY K.DATE_KEY, K.CHANNEL_NAME, K.CAMPAIGN_PROGRAM
),

ORDER_CHANNEL AS (
    SELECT
        DATE_KEY,
        ORDER_CHANNEL AS CHANNEL_NAME,
        SUM(ORDER_TOTAL_AMOUNT) AS CHANNEL_REVENUE
    FROM (
    -- an order's total is repeated on each of its lines
        SELECT
            FO.DATE_KEY,
            FO.ORDER_CHANNEL,
            FO.ORDER_ID, -- revenue is the order's total without tax and tips
            MAX(FO.ORDER_TOTAL_AMOUNT - COALESCE(FO.ORDER_TAX_AMOUNT, 0) - COALESCE(FO.ORDER_TIP_AMOUNT, 0)) AS ORDER_TOTAL_AMOUNT
        FROM {{ sales_lines(not_cancelled(current_keys('fact_order'))) }} AS FO
        GROUP BY FO.DATE_KEY, FO.ORDER_CHANNEL, FO.ORDER_ID
    ) AS PER_ORDER
    GROUP BY DATE_KEY, ORDER_CHANNEL
),

COMBINED AS (
    SELECT
        C.DATE_KEY,
        C.CHANNEL_NAME,
        C.CAMPAIGN_PROGRAM,
        C.MESSAGES_SENT,
        C.MESSAGES_DELIVERED,
        C.OPENS,
        C.CLICKS,
        C.CONVERSIONS,
        C.CHANNEL_SPEND,
        C.ATTRIBUTED_CONVERSION_VALUE,
        T.TOUCHPOINT_COUNT,
        T.UNIQUE_CUSTOMERS_TOUCHED,
        T.TOUCH_ATTRIBUTED_REVENUE,
        NULL AS ORDER_CHANNEL_REVENUE
    FROM CAMPAIGN_FIGURES AS C
    LEFT JOIN TOUCH_FIGURES AS T
        ON
            C.DATE_KEY = T.DATE_KEY
            AND C.CHANNEL_NAME = T.CHANNEL_NAME
            AND COALESCE(C.CAMPAIGN_PROGRAM, '') = COALESCE(T.CAMPAIGN_PROGRAM, '')
    UNION ALL
    SELECT
        O.DATE_KEY,
        O.CHANNEL_NAME,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        O.CHANNEL_REVENUE
    FROM ORDER_CHANNEL AS O
    INNER JOIN (SELECT DISTINCT
        DATE_KEY,
        CHANNEL_NAME
    FROM CAMPAIGN_FIGURES) AS K
        ON
            O.DATE_KEY = K.DATE_KEY
            AND O.CHANNEL_NAME = K.CHANNEL_NAME
)

SELECT
    X.DATE_KEY,
    DD.FULL_DATE AS METRIC_DATE,
    X.CHANNEL_NAME,
    X.CAMPAIGN_PROGRAM,
    SUM(X.MESSAGES_SENT) AS MESSAGES_SENT,
    SUM(X.MESSAGES_DELIVERED) AS MESSAGES_DELIVERED,
    SUM(X.OPENS) AS OPENS,
    SUM(X.CLICKS) AS CLICKS,
    SUM(X.CONVERSIONS) AS CONVERSIONS,
    SUM(X.CHANNEL_SPEND) AS CHANNEL_SPEND,
    SUM(X.ATTRIBUTED_CONVERSION_VALUE) AS ATTRIBUTED_CONVERSION_VALUE,
    SUM(X.TOUCHPOINT_COUNT) AS TOUCHPOINT_COUNT,
    SUM(X.UNIQUE_CUSTOMERS_TOUCHED) AS UNIQUE_CUSTOMERS_TOUCHED,
    SUM(X.TOUCH_ATTRIBUTED_REVENUE) AS TOUCH_ATTRIBUTED_REVENUE,
    SUM(X.ORDER_CHANNEL_REVENUE) AS ORDER_CHANNEL_REVENUE
FROM COMBINED AS X
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS DD
    ON X.DATE_KEY = DD.DATE_KEY
GROUP BY
    X.DATE_KEY,
    DD.FULL_DATE,
    X.CHANNEL_NAME,
    X.CAMPAIGN_PROGRAM
