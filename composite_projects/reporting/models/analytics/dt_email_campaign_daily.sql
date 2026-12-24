-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01533__DT_EMAIL_CAMPAIGN_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('email_marketing' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH campaign_daily AS (
    SELECT
        f.send_date,
        f.source_system,
        dc.campaign_name,
        dc.campaign_type,
        dc.from_email,
        dc.template_name,
        dc.is_ab_test,
        dl.list_name,
        f.sends,
        f.deliveries,
        f.unique_opens,
        f.unique_clicks,
        f.unsubscribes,
        f.bounces,
        f.hard_bounces,
        f.spam_complaints,
        f.conversions,
        f.revenue_attributed,
        f.open_rate,
        f.click_rate,
        f.click_to_open_rate,
        f.unsubscribe_rate,
        f.bounce_rate,
        f.spam_rate,
        f.revenue_per_email,
        f.load_timestamp AS record_updated_timestamp
    FROM {{ source('pub_email_marketing', 'fact_email_campaign_daily') }} AS f
    LEFT JOIN {{ as_now('dim_email_campaign', 'campaign_key') }} AS dc
        ON
            f.campaign_key = dc.version_key
            AND dc.is_current = TRUE
    LEFT JOIN {{ source('pub_email_marketing', 'dim_email_list') }} AS dl
        ON
            dc.list_id = dl.list_id
            AND dc.source_system = dl.source_system
    WHERE f.send_date >= {{ history_start('day') }}
),

with_prior_period AS (
    SELECT
        *,
        LAG(revenue_per_email) OVER (
            PARTITION BY source_system, campaign_name
            ORDER BY send_date
        )                                                       AS prior_revenue_per_email,
        LAG(open_rate) OVER (
            PARTITION BY source_system, campaign_name
            ORDER BY send_date
        )                                                       AS prior_open_rate
    FROM campaign_daily
)

SELECT
    send_date,
    source_system,
    campaign_name,
    campaign_type,
    from_email,
    template_name,
    is_ab_test,
    list_name,
    sends,
    deliveries,
    unique_opens,
    unique_clicks,
    unsubscribes,
    bounces,
    hard_bounces,
    spam_complaints,
    conversions,
    revenue_attributed,
    open_rate,
    click_rate,
    click_to_open_rate,
    unsubscribe_rate,
    bounce_rate,
    spam_rate,
    revenue_per_email,
    prior_open_rate,
    prior_revenue_per_email,
    CASE
        WHEN prior_revenue_per_email IS NOT NULL
            THEN revenue_per_email - prior_revenue_per_email
    END   AS rpe_change,
    record_updated_timestamp
FROM with_prior_period
