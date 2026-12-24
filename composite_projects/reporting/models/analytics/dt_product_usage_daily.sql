-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01572__DT_PRODUCT_USAGE_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('product_analytics' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH daily_users AS (
    SELECT
        fe.event_timestamp::DATE                                AS activity_date,
        fe.source_system,
        COUNT(DISTINCT fe.user_key)                             AS dau,
        COUNT(*)                                                AS total_events,
        COUNT(DISTINCT CASE WHEN fe.session_key <> '-1' THEN fe.session_key END) AS daily_sessions
    FROM {{ current_keys('fact_user_event') }} AS fe
    WHERE
        fe.event_timestamp::DATE >= {{ history_start('day') }}
        AND fe.user_key <> '-1'
    GROUP BY ALL
),

session_stats AS (
    SELECT
        fs.session_start::DATE                                  AS activity_date,
        fs.source_system,
        AVG(fs.duration_seconds)                                AS avg_session_duration_seconds,
        AVG(fs.event_count)                                     AS avg_events_per_session
    FROM {{ current_keys('fact_user_session') }} AS fs
    WHERE
        fs.session_start::DATE >= {{ history_start('day') }}
        AND fs.session_end IS NOT NULL
    GROUP BY ALL
),

rolling_metrics AS (
    SELECT
        du.activity_date,
        du.source_system,
        du.dau,
        du.total_events,
        du.daily_sessions
    FROM daily_users AS du
),

wau_calc AS (
    SELECT
        rm.activity_date,
        rm.source_system,
        COUNT(DISTINCT fe.user_key) AS wau
    FROM rolling_metrics AS rm
    LEFT JOIN {{ current_keys('fact_user_event') }} AS fe
        ON
            fe.event_timestamp::DATE BETWEEN DATEADD('day', -6, rm.activity_date) AND rm.activity_date
            AND fe.source_system = rm.source_system
            AND fe.user_key <> '-1'
    GROUP BY rm.activity_date, rm.source_system
),

mau_calc AS (
    SELECT
        rm.activity_date,
        rm.source_system,
        COUNT(DISTINCT fe2.user_key) AS mau
    FROM rolling_metrics AS rm
    LEFT JOIN {{ current_keys('fact_user_event') }} AS fe2
        ON
            fe2.event_timestamp::DATE BETWEEN DATEADD('day', -29, rm.activity_date) AND rm.activity_date
            AND fe2.source_system = rm.source_system
            AND fe2.user_key <> '-1'
    GROUP BY rm.activity_date, rm.source_system
)

SELECT
    rm.activity_date,
    rm.source_system,
    rm.dau,
    COALESCE(w.wau, 0)                                            AS wau,
    COALESCE(m.mau, 0)                                            AS mau,
    rm.total_events,
    rm.daily_sessions,
    ss.avg_session_duration_seconds,
    ss.avg_events_per_session,
    DIV0(rm.dau, m.mau) * 100                                     AS stickiness_pct,
    CURRENT_TIMESTAMP()                                            AS record_updated_timestamp
FROM rolling_metrics AS rm
LEFT JOIN wau_calc AS w
    ON
        w.activity_date = rm.activity_date
        AND w.source_system = rm.source_system
LEFT JOIN mau_calc AS m
    ON
        m.activity_date = rm.activity_date
        AND m.source_system = rm.source_system
LEFT JOIN session_stats AS ss
    ON
        ss.activity_date = rm.activity_date
        AND ss.source_system = rm.source_system
