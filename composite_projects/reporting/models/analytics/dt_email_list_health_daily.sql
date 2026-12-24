-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01534__DT_EMAIL_LIST_HEALTH_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('email_marketing' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH daily_snapshots AS (
    SELECT
        f.snapshot_date,
        f.source_system,
        dl.list_name,
        dl.list_type,
        dl.is_double_opt_in,
        f.total_subscribers,
        f.new_subscribers,
        f.unsubscribes,
        f.bounces,
        f.spam_complaints,
        f.cleaned_count,
        f.net_subscriber_change,
        LAG(f.total_subscribers) OVER (
            PARTITION BY f.list_key, f.source_system
            ORDER BY f.snapshot_date
        )                                                       AS prior_total_subscribers,
        f.record_updated_timestamp
    FROM {{ live('fact_list_snapshot_daily') }} AS f
    LEFT JOIN {{ source('pub_email_marketing', 'dim_email_list') }} AS dl
        ON f.list_key = dl.list_key
    WHERE f.snapshot_date >= {{ history_start('day') }}
)

-- rates are of the subscribers the day before; a list's first day has none, so they are of its own
SELECT
    snapshot_date,
    source_system,
    list_name,
    list_type,
    is_double_opt_in,
    total_subscribers,
    prior_total_subscribers,
    net_subscriber_change,
    new_subscribers,
    unsubscribes,
    bounces,
    spam_complaints,
    cleaned_count,
    DIV0(net_subscriber_change, COALESCE(prior_total_subscribers, total_subscribers)) * 100  AS growth_rate_pct,
    DIV0(unsubscribes, COALESCE(prior_total_subscribers, total_subscribers)) * 100         AS unsubscribe_rate_pct,
    DIV0(bounces, COALESCE(prior_total_subscribers, total_subscribers)) * 100         AS bounce_rate_pct,
    DIV0(spam_complaints, COALESCE(prior_total_subscribers, total_subscribers)) * 100        AS spam_rate_pct,
    CASE
        WHEN DIV0(
            unsubscribes + bounces + spam_complaints,
            COALESCE(prior_total_subscribers, total_subscribers)
        ) > 0.05 THEN 'poor'
        WHEN DIV0(
            unsubscribes + bounces + spam_complaints,
            COALESCE(prior_total_subscribers, total_subscribers)
        ) > 0.02 THEN 'fair'
        ELSE 'good'
    END                                                                     AS health_rating,
    record_updated_timestamp
FROM daily_snapshots
