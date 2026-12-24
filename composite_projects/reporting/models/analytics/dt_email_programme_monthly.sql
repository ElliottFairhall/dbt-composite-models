-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01535__DT_EMAIL_PROGRAMME_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('email_marketing' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH monthly_programme AS (
    SELECT
        DATE_TRUNC('month', f.send_date)                        AS month_start,
        f.source_system,
        dc.campaign_type,
        COUNT(DISTINCT f.campaign_key)                          AS campaigns_run,
        SUM(f.sends)                                            AS sends,
        SUM(f.deliveries)                                       AS deliveries,
        SUM(f.unique_opens)                                     AS unique_opens,
        SUM(f.unique_clicks)                                    AS unique_clicks,
        SUM(f.unsubscribes)                                     AS unsubscribes,
        SUM(f.bounces)                                          AS bounces,
        SUM(f.hard_bounces)                                     AS hard_bounces,
        SUM(f.spam_complaints)                                  AS spam_complaints,
        SUM(f.conversions)                                      AS conversions,
        SUM(f.revenue_attributed)                               AS revenue_attributed,
        MAX(f.load_timestamp) AS record_updated_timestamp
    FROM {{ source('pub_email_marketing', 'fact_email_campaign_daily') }} AS f
    LEFT JOIN {{ as_now('dim_email_campaign', 'campaign_key') }} AS dc
        ON
            f.campaign_key = dc.version_key
            AND dc.is_current = TRUE
    WHERE f.send_date >= {{ history_start('month') }}
    GROUP BY ALL
),

monthly_totals AS (
    SELECT
        month_start,
        source_system,
        SUM(sends)              AS total_sends,
        SUM(revenue_attributed) AS total_revenue,
        MAX(record_updated_timestamp) AS record_updated_timestamp
    FROM monthly_programme
    GROUP BY month_start, source_system
)

SELECT
    mp.month_start,
    mp.source_system,
    mp.campaign_type,
    mp.campaigns_run,
    mp.sends,
    mp.deliveries,
    mp.unique_opens,
    mp.unique_clicks,
    mp.unsubscribes,
    mp.bounces,
    mp.hard_bounces,
    mp.spam_complaints,
    mp.conversions,
    mp.revenue_attributed,
    DIV0(mp.unique_opens, mp.deliveries)                  AS open_rate,
    DIV0(mp.unique_clicks, mp.deliveries)                  AS click_rate,
    DIV0(mp.unique_clicks, mp.unique_opens)                AS click_to_open_rate,
    DIV0(mp.unsubscribes, mp.deliveries)                  AS unsubscribe_rate,
    DIV0(mp.bounces, mp.sends)                       AS bounce_rate,
    DIV0(mp.revenue_attributed, mp.deliveries)                  AS revenue_per_email,
    DIV0(mp.sends, mt.total_sends) * 100           AS send_share_pct,
    DIV0(mp.revenue_attributed, mt.total_revenue) * 100         AS revenue_share_pct,
    mt.total_sends,
    mt.total_revenue,
    mt.record_updated_timestamp
FROM monthly_programme AS mp
INNER JOIN monthly_totals AS mt
    ON
        mp.month_start = mt.month_start
        AND mp.source_system = mt.source_system
