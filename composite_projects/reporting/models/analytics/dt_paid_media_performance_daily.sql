-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01486__DT_PAID_MEDIA_PERFORMANCE_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('paid_media' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH daily_perf AS (
    SELECT
        f.report_date,
        dp.platform_display_name,
        f.platform,
        dp.platform_category,
        da.account_name,
        da.currency,
        f.account_key,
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
    LEFT JOIN {{ source('pub_paid_media', 'dim_ad_platform') }} AS dp
        ON f.platform_key = dp.platform_key
    LEFT JOIN {{ as_now('dim_ad_account__paid_media', 'account_key') }} AS da
        ON
            f.account_key = da.version_key
            AND da.is_current = TRUE
    WHERE f.report_date >= {{ history_start('day') }}
    GROUP BY ALL
)

SELECT
    report_date,
    platform_display_name,
    platform,
    platform_category,
    account_name,
    currency,
    account_key,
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
    record_updated_timestamp
FROM daily_perf
