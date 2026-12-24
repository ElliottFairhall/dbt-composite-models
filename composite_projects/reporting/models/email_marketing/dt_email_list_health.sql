-- From sql_scripts/30_MODELS_DB/EMAIL_MARKETING/V033__dynamic_tables_wave1/V01521__DT_EMAIL_LIST_HEALTH.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('email_marketing' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH latest_snapshot AS (
    SELECT
        f.list_key,
        f.list_id,
        f.source_system,
        f.snapshot_date,
        f.total_subscribers,
        f.net_subscriber_change,
        f.new_subscribers,
        f.unsubscribes,
        f.bounces,
        f.spam_complaints,
        f.cleaned_count,
        ROW_NUMBER() OVER (
            PARTITION BY f.list_key, f.source_system
            ORDER BY f.snapshot_date DESC
        )                                                       AS rn,
        f.record_updated_timestamp
    FROM {{ live('fact_list_snapshot_daily') }} AS f
),

snapshot_30d AS (
    SELECT
        list_key,
        source_system,
        SUM(new_subscribers)                                    AS new_subscribers_30d,
        SUM(unsubscribes)                                       AS unsubscribes_30d,
        SUM(bounces)                                            AS bounces_30d,
        SUM(spam_complaints)                                    AS spam_complaints_30d,
        SUM(net_subscriber_change)                              AS net_growth_30d,
        MAX(record_updated_timestamp) AS record_updated_timestamp
    FROM {{ live('fact_list_snapshot_daily') }}
    WHERE snapshot_date >= DATEADD('day', -30, CURRENT_DATE())
    GROUP BY list_key, source_system
)

SELECT
    ls.list_key,
    ls.list_id,
    dl.list_name,
    dl.list_type,
    dl.is_double_opt_in,
    ls.source_system,
    ls.snapshot_date                                            AS last_snapshot_date,
    ls.total_subscribers,
    ls.net_subscriber_change                                    AS daily_net_change,
    s30.new_subscribers_30d,
    s30.unsubscribes_30d,
    s30.bounces_30d,
    s30.spam_complaints_30d,
    s30.net_growth_30d,
    DIV0(s30.unsubscribes_30d, ls.total_subscribers) * 100  AS unsubscribe_rate_30d_pct,
    DIV0(s30.bounces_30d, ls.total_subscribers) * 100  AS bounce_rate_30d_pct,
    DIV0(s30.spam_complaints_30d, ls.total_subscribers) * 100  AS spam_rate_30d_pct,
    CASE
        WHEN DIV0(
            s30.unsubscribes_30d + s30.bounces_30d + s30.spam_complaints_30d,
            ls.total_subscribers
        ) > 0.05 THEN 'poor'
        WHEN DIV0(
            s30.unsubscribes_30d + s30.bounces_30d + s30.spam_complaints_30d,
            ls.total_subscribers
        ) > 0.02 THEN 'fair'
        ELSE 'good'
    END                                                         AS list_health_rating,
    GREATEST(ls.record_updated_timestamp, COALESCE(s30.record_updated_timestamp, ls.record_updated_timestamp))                                         AS record_updated_timestamp
FROM latest_snapshot AS ls
INNER JOIN snapshot_30d AS s30
    ON
        ls.list_key = s30.list_key
        AND ls.source_system = s30.source_system
LEFT JOIN {{ source('pub_email_marketing', 'dim_email_list') }} AS dl
    ON ls.list_key = dl.list_key
WHERE ls.rn = 1
