-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01488__DT_MEDIA_MIX_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('paid_media' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH monthly_platform AS (
    SELECT
        DATE_TRUNC('month', f.report_date)                              AS month_start,
        f.platform,
        dp.platform_display_name,
        dp.platform_category,
        dc.objective,
        da.currency,
        SUM(f.impressions)                                              AS impressions,
        SUM(f.clicks)                                                   AS clicks,
        SUM(f.spend)                                                    AS spend,
        SUM(f.conversions)                                              AS conversions,
        SUM(f.conversion_value)                                         AS conversion_value,
        SUM(f.reach)                                                    AS reach,
        COUNT(DISTINCT f.ad_id)                                         AS active_ads,
        COUNT(DISTINCT f.campaign_key)                                  AS active_campaigns,
        MAX(f.record_updated_timestamp) AS record_updated_timestamp
    FROM {{ current_keys('fact_ad_performance_daily__paid_media') }} AS f
    LEFT JOIN {{ source('pub_paid_media', 'dim_ad_platform') }} AS dp
        ON f.platform_key = dp.platform_key
    LEFT JOIN {{ as_now('dim_ad_campaign', 'campaign_key') }} AS dc
        ON
            f.campaign_key = dc.version_key
            AND dc.is_current = TRUE
    LEFT JOIN {{ as_now('dim_ad_account__paid_media', 'account_key') }} AS da
        ON
            f.account_key = da.version_key
            AND da.is_current = TRUE
    WHERE f.report_date >= {{ history_start('month') }}
    GROUP BY ALL
)

SELECT
    mp.month_start,
    mp.platform,
    mp.platform_display_name,
    mp.platform_category,
    mp.objective,
    mp.currency,
    mp.impressions,
    mp.clicks,
    mp.spend,
    mp.conversions,
    mp.conversion_value,
    mp.reach,
    mp.active_ads,
    mp.active_campaigns,
    DIV0(mp.clicks, mp.impressions)                                     AS ctr,
    DIV0(mp.spend, mp.clicks)                                           AS cpc,
    DIV0(mp.spend * 1000, mp.impressions)                               AS cpm,
    DIV0(mp.spend, mp.conversions)                                      AS cpa,
    DIV0(mp.conversion_value, mp.spend)                                 AS roas,
    DIV0(mp.spend, SUM(mp.spend) OVER (PARTITION BY mp.month_start, mp.currency)) * 100                                AS spend_share_pct,
    DIV0(mp.conversions, SUM(mp.conversions) OVER (PARTITION BY mp.month_start)) * 100                    AS conversion_share_pct,
    DIV0(mp.conversion_value, SUM(mp.conversion_value) OVER (PARTITION BY mp.month_start, mp.currency)) * 100          AS revenue_share_pct,
    DIV0(mp.impressions, SUM(mp.impressions) OVER (PARTITION BY mp.month_start)) * 100                    AS impression_share_pct,
    SUM(mp.spend) OVER (PARTITION BY mp.month_start, mp.currency)                                      AS total_spend,
    SUM(mp.conversions) OVER (PARTITION BY mp.month_start)                                   AS total_conversions,
    SUM(mp.conversion_value) OVER (PARTITION BY mp.month_start, mp.currency)                           AS total_conversion_value,
    MAX(mp.record_updated_timestamp) OVER (PARTITION BY mp.month_start)                                                  AS record_updated_timestamp
FROM monthly_platform AS mp
