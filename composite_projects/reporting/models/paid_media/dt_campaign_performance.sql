-- From sql_scripts/30_MODELS_DB/PAID_MEDIA/V033__dynamic_tables_wave1/V01473__DT_CAMPAIGN_PERFORMANCE.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('paid_media' in var('domains') and 'reference_data' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

SELECT
    f.date_key,
    dd.full_date                                                    AS report_date,
    f.platform,
    f.platform_key,
    f.campaign_key,
    dc.campaign_id,
    dc.campaign_name,
    dc.objective,
    dc.status                                                       AS campaign_status,
    budgeted.budget_daily,
    dc.bid_strategy,
    f.account_key,
    da.account_name,
    da.currency,
    COUNT(DISTINCT f.ad_key)                                        AS active_ad_count,
    SUM(f.impressions)                                              AS impressions,
    SUM(f.clicks)                                                   AS clicks,
    SUM(f.spend)                                                    AS spend,
    SUM(f.conversions)                                              AS conversions,
    SUM(f.conversion_value)                                         AS conversion_value,
    SUM(f.reach)                                                    AS reach,
    SUM(f.video_views)                                              AS video_views,
    SUM(f.video_completions)                                        AS video_completions,
    DIV0(SUM(f.clicks), SUM(f.impressions))                        AS ctr,
    DIV0(SUM(f.spend), SUM(f.clicks))                              AS cpc,
    DIV0(SUM(f.spend) * 1000, SUM(f.impressions))                  AS cpm,
    DIV0(SUM(f.spend), SUM(f.conversions))                         AS cpa,
    DIV0(SUM(f.conversion_value), SUM(f.spend))                    AS roas,
    DIV0(SUM(f.spend), budgeted.budget_daily)                            AS budget_utilisation_rate
FROM {{ current_keys('fact_ad_performance_daily__paid_media') }} AS f
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS dd
    ON f.date_key = dd.date_key
-- the budget on the day, not today's
LEFT JOIN {{ source('pub_paid_media', 'fact_ad_performance_daily__paid_media') }} AS held  -- noqa: AL04
    ON held.ad_perf_key = f.ad_perf_key
LEFT JOIN {{ source('pub_paid_media', 'dim_ad_campaign') }} AS budgeted
    ON budgeted.campaign_key = held.campaign_key
LEFT JOIN {{ current_keys('dim_ad_campaign') }} AS dc
    ON f.campaign_key = dc.campaign_key
LEFT JOIN {{ as_now('dim_ad_account__paid_media', 'account_key') }} AS da
    ON
        f.account_key = da.version_key
        AND da.is_current = TRUE
WHERE dd.full_date >= {{ history_start('day') }}
GROUP BY
    f.date_key, dd.full_date, f.platform, f.platform_key,
    f.campaign_key, dc.campaign_id, dc.campaign_name,
    dc.objective, dc.status, budgeted.budget_daily, dc.bid_strategy,
    f.account_key, da.account_name, da.currency
