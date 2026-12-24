-- From sql_scripts/30_MODELS_DB/PRODUCT_ANALYTICS/V033__dynamic_tables_wave1/V01561__DT_USER_ACTIVITY_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('product_analytics' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- A day's activity by platform. Active users are identified people: events from nobody we can identify
-- are counted apart as anonymous events and never as a user. Sessions are those that have ended. The
-- averages are empty, not zero, when nothing was measured, and a day with sessions but no events still
-- has its row.
WITH daily_events AS (
    SELECT
        fe.event_timestamp::DATE                                AS activity_date,
        fe.platform,
        fe.source_system,
        COUNT(DISTINCT CASE WHEN fe.user_key <> '-1' THEN fe.user_key END) AS dau,
        COUNT(*)                                                AS total_events,
        SUM(CASE WHEN fe.user_key <> '-1' THEN 1 ELSE 0 END)    AS identified_events,
        SUM(CASE WHEN fe.user_key = '-1' THEN 1 ELSE 0 END)     AS anonymous_events
    FROM {{ current_keys('fact_user_event') }} AS fe
    WHERE fe.event_timestamp::DATE >= {{ history_start('day') }}
    GROUP BY ALL
),

daily_sessions AS (
    SELECT
        fs.session_start::DATE                                  AS activity_date,
        fs.platform,
        fs.source_system,
        COUNT(*)                                                AS total_sessions,
        COUNT(DISTINCT CASE WHEN fs.user_key <> '-1' THEN fs.user_key END) AS active_session_users,
        AVG(fs.duration_seconds)                                AS avg_session_duration_seconds,
        AVG(fs.event_count)                                     AS avg_events_per_session
    FROM {{ current_keys('fact_user_session') }} AS fs
    WHERE
        fs.session_start::DATE >= {{ history_start('day') }}
        AND fs.session_end IS NOT NULL
    GROUP BY ALL
),

keys AS (
    SELECT
        activity_date,
        platform,
        source_system
    FROM daily_events
    UNION DISTINCT
    SELECT
        activity_date,
        platform,
        source_system
    FROM daily_sessions
)

SELECT
    k.activity_date,
    k.platform,
    k.source_system,
    ZEROIFNULL(de.dau)                                          AS dau,
    ZEROIFNULL(de.total_events)                                 AS total_events,
    ZEROIFNULL(de.dau)                                          AS identified_users,
    ZEROIFNULL(de.identified_events)                            AS identified_events,
    ZEROIFNULL(de.anonymous_events)                             AS anonymous_events,
    ZEROIFNULL(ds.total_sessions)                               AS total_sessions,
    ZEROIFNULL(ds.active_session_users)                         AS active_session_users,
    ds.avg_session_duration_seconds,
    ds.avg_events_per_session,
    de.identified_events / NULLIF(de.dau, 0)                    AS events_per_dau,
    CURRENT_TIMESTAMP()                                         AS record_updated_timestamp
FROM keys AS k
LEFT JOIN daily_events AS de
    ON
        de.activity_date = k.activity_date
        AND de.platform IS NOT DISTINCT FROM k.platform
        AND de.source_system = k.source_system
LEFT JOIN daily_sessions AS ds
    ON
        ds.activity_date = k.activity_date
        AND ds.platform IS NOT DISTINCT FROM k.platform
        AND ds.source_system = k.source_system
