-- From sql_scripts/30_MODELS_DB/EMAIL_MARKETING/V033__dynamic_tables_wave1/V01520__DT_EMAIL_FLOW_PERFORMANCE.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('email_marketing' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH flow_campaigns AS (
    SELECT
        df.flow_key,
        df.flow_id,
        df.flow_name,
        df.status                                               AS flow_status,
        df.trigger_type,
        df.flow_category,
        df.step_count,
        df.source_system,
        f.campaign_key,
        f.send_date,
        f.sends,
        f.deliveries,
        f.unique_opens,
        f.unique_clicks,
        f.unsubscribes,
        f.bounces,
        f.spam_complaints,
        f.conversions,
        f.revenue_attributed,
        f.load_timestamp AS record_updated_timestamp
    FROM {{ source('pub_email_marketing', 'fact_email_campaign_daily') }} AS f
    INNER JOIN {{ as_now('dim_email_campaign', 'campaign_key') }} AS dc
        ON
            f.campaign_key = dc.version_key
            AND dc.campaign_type = 'automated'
            AND dc.is_current = TRUE
    INNER JOIN {{ source('pub_email_marketing', 'dim_email_flow') }} AS df
        ON
            dc.list_id = df.flow_id
            AND dc.source_system = df.source_system
            AND df.is_current = TRUE
    WHERE f.send_date >= {{ history_start('day') }}
)

SELECT
    flow_key,
    flow_id,
    flow_name,
    flow_status,
    trigger_type,
    flow_category,
    step_count,
    source_system,
    COUNT(DISTINCT send_date)                                   AS active_days,
    COUNT(DISTINCT campaign_key)                                AS campaign_count,
    SUM(sends)                                                  AS total_sends,
    SUM(deliveries)                                             AS total_deliveries,
    SUM(unique_opens)                                           AS total_unique_opens,
    SUM(unique_clicks)                                          AS total_unique_clicks,
    SUM(unsubscribes)                                           AS total_unsubscribes,
    SUM(bounces)                                                AS total_bounces,
    SUM(spam_complaints)                                        AS total_spam_complaints,
    SUM(conversions)                                            AS total_conversions,
    SUM(revenue_attributed)                                     AS total_revenue,
    DIV0(SUM(unique_opens), SUM(deliveries))                  AS open_rate,
    DIV0(SUM(unique_clicks), SUM(deliveries))                  AS click_rate,
    DIV0(SUM(unique_clicks), SUM(unique_opens))                AS click_to_open_rate,
    DIV0(SUM(unsubscribes), SUM(deliveries))                  AS unsubscribe_rate,
    DIV0(SUM(revenue_attributed), SUM(deliveries))              AS revenue_per_email,
    MAX(record_updated_timestamp)                                         AS record_updated_timestamp
FROM flow_campaigns
GROUP BY ALL
