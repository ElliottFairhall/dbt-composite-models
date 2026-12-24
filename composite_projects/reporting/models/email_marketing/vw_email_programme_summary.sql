-- From sql_scripts/30_MODELS_DB/EMAIL_MARKETING/V039__views_wave1/V01522__VW_EMAIL_PROGRAMME_SUMMARY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('email_marketing' in var('domains'))),
    materialized='view'
) }}

WITH programme_totals AS (
    SELECT
        f.source_system,
        dc.campaign_type,
        COUNT(DISTINCT f.campaign_key)                          AS campaign_count,
        SUM(f.sends)                                            AS total_sends,
        SUM(f.deliveries)                                       AS total_deliveries,
        SUM(f.unique_opens)                                     AS total_unique_opens,
        SUM(f.unique_clicks)                                    AS total_unique_clicks,
        SUM(f.unsubscribes)                                     AS total_unsubscribes,
        SUM(f.bounces)                                          AS total_bounces,
        SUM(f.spam_complaints)                                  AS total_spam_complaints,
        SUM(f.conversions)                                      AS total_conversions,
        SUM(f.revenue_attributed)                               AS total_revenue
    FROM {{ source('pub_email_marketing', 'fact_email_campaign_daily') }} AS f
    LEFT JOIN {{ as_now('dim_email_campaign', 'campaign_key') }} AS dc
        ON
            f.campaign_key = dc.version_key
            AND dc.is_current = TRUE
    WHERE f.send_date >= DATEADD('day', -30, CURRENT_DATE())
    GROUP BY f.source_system, dc.campaign_type
),

grand_total AS (
    SELECT
        source_system,
        SUM(total_sends)        AS gt_sends,
        SUM(total_revenue)      AS gt_revenue
    FROM programme_totals
    GROUP BY source_system
)

SELECT
    pt.source_system,
    pt.campaign_type,
    pt.campaign_count,
    pt.total_sends,
    pt.total_deliveries,
    pt.total_unique_opens,
    pt.total_unique_clicks,
    pt.total_unsubscribes,
    pt.total_bounces,
    pt.total_spam_complaints,
    pt.total_conversions,
    pt.total_revenue,
    DIV0(pt.total_unique_opens, pt.total_deliveries)         AS open_rate,
    DIV0(pt.total_unique_clicks, pt.total_deliveries)         AS click_rate,
    DIV0(pt.total_unsubscribes, pt.total_deliveries)         AS unsubscribe_rate,
    DIV0(pt.total_bounces, pt.total_sends)              AS bounce_rate,
    DIV0(pt.total_revenue, pt.total_deliveries)         AS revenue_per_email,
    DIV0(pt.total_sends, gt.gt_sends) * 100           AS send_share_pct,
    DIV0(pt.total_revenue, gt.gt_revenue) * 100         AS revenue_share_pct,
    CURRENT_TIMESTAMP()                                         AS last_refreshed
FROM programme_totals AS pt
INNER JOIN grand_total AS gt
    ON pt.source_system = gt.source_system
ORDER BY pt.source_system ASC, pt.total_revenue DESC
