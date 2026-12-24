-- From sql_scripts/30_MODELS_DB/PAID_MEDIA/V033__dynamic_tables_wave1/V01474__DT_CREATIVE_PERFORMANCE.sql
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
    f.campaign_key,
    dc.campaign_name,
    f.ad_key,
    da.ad_id,
    da.ad_name,
    da.adset_name,
    da.creative_type,
    da.headline,
    da.cta,
    da.status                                                       AS ad_status,
    acct.currency,
    f.impressions,
    f.clicks,
    f.spend,
    f.conversions,
    f.conversion_value,
    f.reach,
    f.video_views,
    f.video_completions,
    f.ctr,
    f.cpc,
    f.cpm,
    f.cpa,
    f.roas,
    f.video_completion_rate,
    SUM(f.impressions) OVER (
        PARTITION BY dc.campaign_id, f.platform, da.creative_type, acct.currency
        ORDER BY dd.full_date
        RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW
    )                                                               AS rolling_7d_impressions,
    SUM(f.spend) OVER (
        PARTITION BY dc.campaign_id, f.platform, da.creative_type, acct.currency
        ORDER BY dd.full_date
        RANGE BETWEEN INTERVAL '6 days' PRECEDING AND CURRENT ROW
    )                                                               AS rolling_7d_spend
FROM {{ current_keys('fact_ad_performance_daily__paid_media') }} AS f
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS dd
    ON f.date_key = dd.date_key
LEFT JOIN {{ current_keys('dim_ad__paid_media') }} AS da
    ON f.ad_key = da.ad_key
LEFT JOIN {{ current_keys('dim_ad_campaign') }} AS dc
    ON f.campaign_key = dc.campaign_key
LEFT JOIN {{ as_now('dim_ad_account__paid_media', 'account_key') }} AS acct
    ON
        f.account_key = acct.version_key
        AND acct.is_current = TRUE
WHERE dd.full_date >= {{ history_start('day') }}
