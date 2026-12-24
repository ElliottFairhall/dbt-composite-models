-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01574__DT_FEATURE_ADOPTION_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('product_analytics' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH monthly_feature AS (
    SELECT
        DATE_TRUNC('month', fe.event_timestamp::DATE)           AS report_month,
        df.feature_key,
        df.event_name,
        df.feature_category,
        df.display_name,
        pu.plan_tier,
        fe.source_system,
        COUNT(*)                                                AS event_count,
        COUNT(DISTINCT fe.user_key)                             AS unique_users
    FROM {{ current_keys('fact_user_event') }} AS fe
    LEFT JOIN {{ source('pub_product_analytics', 'dim_feature') }} AS df
        ON
            fe.event_type = df.event_name
            AND fe.source_system = df.source_system
    LEFT JOIN {{ as_now('dim_product_user', 'user_key') }} AS pu
        ON
            fe.user_key = pu.version_key
            AND pu.is_current = TRUE
    WHERE
        fe.event_timestamp::DATE >= {{ history_start('month') }}
        AND df.feature_key IS NOT NULL
        AND fe.user_key != '-1'
    GROUP BY ALL
),

monthly_mau AS (
    SELECT
        DATE_TRUNC('month', fe.event_timestamp::DATE)           AS report_month,
        pu.plan_tier,
        fe.source_system,
        COUNT(DISTINCT fe.user_key)                             AS mau
    FROM {{ current_keys('fact_user_event') }} AS fe
    LEFT JOIN {{ as_now('dim_product_user', 'user_key') }} AS pu
        ON
            fe.user_key = pu.version_key
            AND pu.is_current = TRUE
    WHERE
        fe.event_timestamp::DATE >= {{ history_start('month') }}
        AND fe.user_key != '-1'
    GROUP BY ALL
)

SELECT
    mf.report_month,
    mf.feature_key,
    mf.event_name,
    mf.feature_category,
    mf.display_name,
    mf.plan_tier,
    mf.source_system,
    mf.event_count,
    mf.unique_users,
    mm.mau,
    DIV0(mf.unique_users, mm.mau) * 100                        AS feature_penetration_pct,
    pf.unique_users                                             AS prior_month_unique_users,
    DIV0(mf.unique_users - pf.unique_users, pf.unique_users) * 100 AS adoption_growth_pct,
    CURRENT_TIMESTAMP()                                         AS record_updated_timestamp
FROM monthly_feature AS mf
LEFT JOIN monthly_mau AS mm
    ON
        mm.report_month = mf.report_month
        AND mm.plan_tier IS NOT DISTINCT FROM mf.plan_tier
        AND mm.source_system = mf.source_system
-- the calendar month before, which has no row if nobody used the feature in it
LEFT JOIN monthly_feature AS pf
    ON
        pf.report_month = DATEADD('month', -1, mf.report_month)
        AND pf.feature_key = mf.feature_key
        AND pf.plan_tier IS NOT DISTINCT FROM mf.plan_tier
        AND pf.source_system = mf.source_system
