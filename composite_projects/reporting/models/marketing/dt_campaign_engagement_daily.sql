-- From sql_scripts/30_MODELS_DB/MARKETING/V033__dynamic_tables_wave1/V00254__DT_CAMPAIGN_ENGAGEMENT_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('marketing' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    FCP.DATE_KEY,
    DD.FULL_DATE AS EVENT_DATE,
    FCP.CAMPAIGN_KEY,
    DC.CAMPAIGN_NAME,
    DC.CAMPAIGN_TYPE,
    DC.PRIMARY_PLATFORM,
    DC.CAMPAIGN_OBJECTIVE,
    SUM(FCP.SENT_COUNT) AS SENT_COUNT,
    SUM(FCP.DELIVERED_COUNT) AS DELIVERED_COUNT,
    SUM(FCP.OPENED_COUNT) AS OPEN_COUNT,
    SUM(FCP.CLICKED_COUNT) AS CLICK_COUNT,
    SUM(FCP.CONVERTED_COUNT) AS CONVERSION_COUNT,
    SUM(FCP.BOUNCED_COUNT) AS BOUNCE_COUNT,
    SUM(FCP.UNSUBSCRIBED_COUNT) AS UNSUBSCRIBE_COUNT,
    SUM(FCP.CONVERSION_VALUE) AS CONVERSION_VALUE,
    SUM(FCP.COST_AMOUNT) AS COST_AMOUNT,
    CASE
        WHEN SUM(FCP.DELIVERED_COUNT) > 0
            THEN SUM(FCP.OPENED_COUNT) / NULLIF(SUM(FCP.DELIVERED_COUNT), 0)
    END AS OPEN_RATE,
    CASE
        WHEN SUM(FCP.OPENED_COUNT) > 0
            THEN SUM(FCP.CLICKED_COUNT) / NULLIF(SUM(FCP.OPENED_COUNT), 0)
    END AS CLICK_THROUGH_RATE,
    CASE
        WHEN SUM(FCP.CLICKED_COUNT) > 0
            THEN SUM(FCP.CONVERTED_COUNT) / NULLIF(SUM(FCP.CLICKED_COUNT), 0)
    END AS CONVERSION_RATE,
    CASE
        WHEN SUM(FCP.CONVERSION_VALUE) > 0
            THEN SUM(FCP.COST_AMOUNT) / NULLIF(SUM(FCP.CONVERSION_VALUE), 0)
    END AS COST_PER_REVENUE_DOLLAR
FROM {{ current_keys('fact_campaign_performance') }} AS FCP
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS DD
    ON FCP.DATE_KEY = DD.DATE_KEY
LEFT JOIN {{ as_now('dim_campaign', 'campaign_key') }} AS DC
    ON FCP.CAMPAIGN_KEY = DC.VERSION_KEY
GROUP BY
    FCP.DATE_KEY,
    DD.FULL_DATE,
    FCP.CAMPAIGN_KEY,
    DC.CAMPAIGN_NAME,
    DC.CAMPAIGN_TYPE,
    DC.PRIMARY_PLATFORM,
    DC.CAMPAIGN_OBJECTIVE
