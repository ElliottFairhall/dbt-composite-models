-- From sql_scripts/30_MODELS_DB/PAID_MEDIA/V039__views_wave1/V01475__VW_PAID_MEDIA_PLATFORM_SUMMARY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('paid_media' in var('domains'))),
    materialized='view'
) }}

WITH monthly_platform AS (
    SELECT
        DATE_TRUNC('month', f.report_date)                          AS report_month,
        f.platform,
        dp.platform_display_name,
        dp.platform_category,
        da.currency,
        SUM(f.impressions)                                          AS impressions,
        SUM(f.clicks)                                               AS clicks,
        SUM(f.spend)                                                AS spend,
        SUM(f.conversions)                                          AS conversions,
        SUM(f.conversion_value)                                     AS conversion_value,
        COUNT(DISTINCT f.campaign_key)                              AS active_campaigns,
        COUNT(DISTINCT f.ad_key)                                    AS active_ads,
        DIV0(SUM(f.clicks), SUM(f.impressions))                    AS ctr,
        DIV0(SUM(f.spend), SUM(f.clicks))                          AS cpc,
        DIV0(SUM(f.spend) * 1000, SUM(f.impressions))              AS cpm,
        DIV0(SUM(f.spend), SUM(f.conversions))                     AS cpa,
        DIV0(SUM(f.conversion_value), SUM(f.spend))                AS roas
    FROM {{ current_keys('fact_ad_performance_daily__paid_media') }} AS f
    LEFT JOIN {{ source('pub_paid_media', 'dim_ad_platform') }} AS dp
        ON f.platform_key = dp.platform_key
    LEFT JOIN {{ as_now('dim_ad_account__paid_media', 'account_key') }} AS da
        ON
            f.account_key = da.version_key
            AND da.is_current = TRUE
    GROUP BY
        DATE_TRUNC('month', f.report_date),
        f.platform, dp.platform_display_name, dp.platform_category, da.currency
)

SELECT
    mp.report_month,
    mp.platform,
    mp.platform_display_name,
    mp.platform_category,
    mp.currency,
    mp.impressions,
    mp.clicks,
    mp.spend,
    mp.conversions,
    mp.conversion_value,
    mp.active_campaigns,
    mp.active_ads,
    mp.ctr,
    mp.cpc,
    mp.cpm,
    mp.cpa,
    mp.roas,
    DIV0(mp.spend, SUM(mp.spend) OVER (PARTITION BY mp.report_month, mp.currency))                                  AS spend_share,
    DIV0(mp.conversion_value, SUM(mp.conversion_value) OVER (PARTITION BY mp.report_month, mp.currency))            AS revenue_share,
    ROUND(DIV0(mp.spend, SUM(mp.spend) OVER (PARTITION BY mp.report_month, mp.currency)) * 100, 2)                  AS spend_share_pct,
    ROUND(DIV0(mp.conversion_value, SUM(mp.conversion_value) OVER (PARTITION BY mp.report_month, mp.currency)) * 100, 2) AS revenue_share_pct
FROM monthly_platform AS mp
ORDER BY mp.report_month DESC, mp.spend DESC
