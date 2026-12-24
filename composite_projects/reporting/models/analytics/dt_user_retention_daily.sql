-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01573__DT_USER_RETENTION_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('product_analytics' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH user_first_seen AS (
    SELECT
        user_key,
        source_system,
        MIN(event_timestamp::DATE)                              AS first_active_date
    FROM {{ current_keys('fact_user_event') }}
    WHERE user_key != '-1'
    -- the first day over all history, so that a returning user is not counted as new
    GROUP BY user_key, source_system
),

user_activity AS (
    SELECT DISTINCT
        user_key,
        source_system,
        event_timestamp::DATE                                   AS activity_date
    FROM {{ current_keys('fact_user_event') }}
    WHERE
        user_key != '-1'
        AND event_timestamp::DATE >= {{ history_start('day') }}
),

cohort_retention AS (
    SELECT
        ufs.first_active_date                                   AS cohort_date,
        ufs.source_system,
        COUNT(DISTINCT ufs.user_key)                            AS cohort_size,
        COUNT(DISTINCT CASE
            WHEN ua.activity_date = DATEADD('day', 1, ufs.first_active_date)
                THEN ua.user_key
        END)                               AS retained_day1,
        COUNT(DISTINCT CASE
            WHEN ua.activity_date = DATEADD('day', 7, ufs.first_active_date)
                THEN ua.user_key
        END)                               AS retained_day7,
        COUNT(DISTINCT CASE
            WHEN ua.activity_date = DATEADD('day', 14, ufs.first_active_date)
                THEN ua.user_key
        END)                               AS retained_day14,
        COUNT(DISTINCT CASE
            WHEN ua.activity_date = DATEADD('day', 30, ufs.first_active_date)
                THEN ua.user_key
        END)                               AS retained_day30
    FROM user_first_seen AS ufs
    LEFT JOIN user_activity AS ua
        ON
            ua.user_key = ufs.user_key
            AND ua.source_system = ufs.source_system
    WHERE ufs.first_active_date >= {{ history_start('day') }}
    GROUP BY ufs.first_active_date, ufs.source_system
)

-- a day's retention is only known once that many days have passed since the cohort's first day
SELECT
    cohort_date,
    source_system,
    cohort_size,
    CASE WHEN cohort_date <= DATEADD('day', -1, CURRENT_DATE()) THEN retained_day1 END AS retained_day1,
    CASE WHEN cohort_date <= DATEADD('day', -7, CURRENT_DATE()) THEN retained_day7 END AS retained_day7,
    CASE WHEN cohort_date <= DATEADD('day', -14, CURRENT_DATE()) THEN retained_day14 END AS retained_day14,
    CASE WHEN cohort_date <= DATEADD('day', -30, CURRENT_DATE()) THEN retained_day30 END AS retained_day30,
    CASE WHEN cohort_date <= DATEADD('day', -1, CURRENT_DATE()) THEN DIV0(retained_day1, cohort_size) * 100 END AS retention_day1_pct,
    CASE WHEN cohort_date <= DATEADD('day', -7, CURRENT_DATE()) THEN DIV0(retained_day7, cohort_size) * 100 END AS retention_day7_pct,
    CASE WHEN cohort_date <= DATEADD('day', -14, CURRENT_DATE()) THEN DIV0(retained_day14, cohort_size) * 100 END AS retention_day14_pct,
    CASE WHEN cohort_date <= DATEADD('day', -30, CURRENT_DATE()) THEN DIV0(retained_day30, cohort_size) * 100 END AS retention_day30_pct,
    CURRENT_TIMESTAMP()                                         AS record_updated_timestamp
FROM cohort_retention
WHERE cohort_size > 0
