-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01487__DT_PAID_MEDIA_CAMPAIGN_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('paid_media' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH campaign_daily AS (
    SELECT
        f.report_date,
        f.platform,
        dp.platform_display_name,
        dc.campaign_id,
        dc.campaign_name,
        dc.objective,
        dc.status                                                       AS campaign_status,
        dc.budget_daily,
        dc.bid_strategy,
        da.account_name,
        da.currency,
        SUM(f.impressions)                                              AS impressions,
        SUM(f.clicks)                                                   AS clicks,
        SUM(f.spend)                                                    AS spend,
        SUM(f.conversions)                                              AS conversions,
        SUM(f.conversion_value)                                         AS conversion_value,
        SUM(f.reach)                                                    AS reach,
        SUM(f.video_views)                                              AS video_views,
        SUM(f.video_completions)                                        AS video_completions,
        MAX(f.record_updated_timestamp) AS record_updated_timestamp
    FROM {{ current_keys('fact_ad_performance_daily__paid_media') }} AS f
    LEFT JOIN {{ as_now('dim_ad_campaign', 'campaign_key') }} AS dc
        ON
            f.campaign_key = dc.version_key
            AND dc.is_current = TRUE
    LEFT JOIN {{ source('pub_paid_media', 'dim_ad_platform') }} AS dp
        ON f.platform_key = dp.platform_key
    LEFT JOIN {{ as_now('dim_ad_account__paid_media', 'account_key') }} AS da
        ON
            f.account_key = da.version_key
            AND da.is_current = TRUE
    WHERE f.report_date >= {{ history_start('day') }}
    GROUP BY ALL
),

campaign_with_rolling AS (
    SELECT
        *,
        -- seven calendar days: a day with nothing spent counts as zero
        SUM(spend) OVER (
            PARTITION BY campaign_id, platform, currency
            ORDER BY report_date
            RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW
        ) / 7                                                               AS spend_7d_avg,
        SUM(conversions) OVER (
            PARTITION BY campaign_id, platform, currency
            ORDER BY report_date
            RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW
        )                                                               AS conversions_7d_sum,
        SUM(spend) OVER (
            PARTITION BY campaign_id, platform, currency
            ORDER BY report_date
            RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW
        )                                                               AS spend_7d_sum
    FROM campaign_daily
)

SELECT
    report_date,
    platform,
    platform_display_name,
    campaign_id,
    campaign_name,
    objective,
    campaign_status,
    budget_daily,
    bid_strategy,
    account_name,
    currency,
    impressions,
    clicks,
    spend,
    conversions,
    conversion_value,
    reach,
    video_views,
    video_completions,
    DIV0(clicks, impressions)                                           AS ctr,
    DIV0(spend, clicks)                                                 AS cpc,
    DIV0(spend * 1000, impressions)                                     AS cpm,
    DIV0(spend, conversions)                                            AS cpa,
    DIV0(conversion_value, spend)                                       AS roas,
    DIV0(video_completions, video_views)                                AS video_completion_rate,
    DIV0(spend, budget_daily)                                           AS budget_utilisation_rate,
    spend_7d_avg,
    conversions_7d_sum,
    DIV0(spend_7d_sum, conversions_7d_sum)                             AS cpa_7d,
    record_updated_timestamp
FROM campaign_with_rolling
