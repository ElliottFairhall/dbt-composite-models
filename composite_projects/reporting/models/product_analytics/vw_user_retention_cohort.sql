-- From sql_scripts/30_MODELS_DB/PRODUCT_ANALYTICS/V039__views_wave1/V01563__VW_USER_RETENTION_COHORT.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('product_analytics' in var('domains'))),
    materialized='view'
) }}

-- Users by the week their account was created, and how many were active in each complete week after:
-- week 0 is the week of sign-up. Every week since sign-up has a row, with none active where nobody
-- came back, so a lapsed or never-active cohort shows as zero rather than vanishing. Users and their
-- activity are read over the whole history window, and the unfinished current week is left out.
WITH user_cohorts AS (
    SELECT
        pu.user_key,
        pu.source_system,
        pu.plan_tier,
        DATE_TRUNC('week', pu.created_date)                     AS cohort_week
    FROM {{ current_keys('dim_product_user') }} AS pu
    WHERE
        pu.is_current = TRUE
        AND pu.created_date >= {{ history_start('week') }}
),

user_activity AS (
    SELECT
        fe.user_key,
        fe.source_system,
        DATE_TRUNC('week', fe.event_timestamp::DATE)             AS activity_week
    FROM {{ keyed_today(current_keys('fact_user_event'), 'user_key', 'dim_product_user', 'user_key') }} AS fe
    WHERE fe.event_timestamp::DATE >= {{ history_start('week') }}
    GROUP BY ALL
),

cohort_size AS (
    SELECT
        cohort_week,
        source_system,
        plan_tier,
        COUNT(DISTINCT user_key)                                 AS cohort_size
    FROM user_cohorts
    GROUP BY ALL
),

weeks AS (
    SELECT DISTINCT DATE_TRUNC('week', full_date) AS week_start
    FROM {{ source('pub_reference_data', 'dim_date') }}
    WHERE full_date < DATE_TRUNC('week', CURRENT_DATE())
),

cohort_grid AS (
    SELECT
        cs.cohort_week,
        cs.source_system,
        cs.plan_tier,
        cs.cohort_size,
        w.week_start                                             AS activity_week,
        DATEDIFF('week', cs.cohort_week, w.week_start)           AS weeks_since_acquisition
    FROM cohort_size AS cs
    INNER JOIN weeks AS w
        ON
            w.week_start >= cs.cohort_week
            AND DATEDIFF('week', cs.cohort_week, w.week_start) <= 12
),

cohort_activity AS (
    SELECT
        uc.cohort_week,
        uc.source_system,
        uc.plan_tier,
        ua.activity_week,
        COUNT(DISTINCT uc.user_key)                              AS active_users
    FROM user_cohorts AS uc
    INNER JOIN user_activity AS ua
        ON
            uc.user_key = ua.user_key
            AND uc.source_system = ua.source_system
    GROUP BY ALL
)

SELECT
    g.cohort_week,
    g.source_system,
    g.plan_tier,
    g.cohort_size,
    g.weeks_since_acquisition,
    ZEROIFNULL(ca.active_users)                                  AS active_users,
    ZEROIFNULL(ca.active_users) / NULLIF(g.cohort_size, 0) * 100 AS retention_pct,
    CURRENT_TIMESTAMP()                                          AS record_updated_timestamp
FROM cohort_grid AS g
LEFT JOIN cohort_activity AS ca
    ON
        ca.cohort_week = g.cohort_week
        AND ca.source_system = g.source_system
        AND ca.plan_tier IS NOT DISTINCT FROM g.plan_tier
        AND ca.activity_week = g.activity_week
