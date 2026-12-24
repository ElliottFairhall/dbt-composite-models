-- From sql_scripts/30_MODELS_DB/PRODUCT_ANALYTICS/V033__dynamic_tables_wave1/V01562__DT_FEATURE_ADOPTION.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('product_analytics' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Feature use by day and plan tier. Users are identified people: events from nobody we can identify
-- count as events but not as users, and the adoption rate is the users of the feature over the people
-- active that day on the same tier.
WITH feature_usage AS (
    SELECT
        fe.event_timestamp::DATE                                AS usage_date,
        df.feature_key,
        df.event_name,
        df.feature_category,
        df.display_name,
        pu.plan_tier,
        fe.source_system,
        COUNT(*)                                                AS event_count,
        COUNT(DISTINCT CASE WHEN fe.user_key <> '-1' THEN fe.user_key END) AS unique_users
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
        fe.event_timestamp::DATE >= {{ history_start('day') }}
        AND df.feature_key IS NOT NULL
    GROUP BY ALL
),

dau_by_tier AS (
    SELECT
        fe.event_timestamp::DATE                                AS usage_date,
        pu.plan_tier,
        fe.source_system,
        COUNT(DISTINCT fe.user_key)                             AS total_dau
    FROM {{ current_keys('fact_user_event') }} AS fe
    LEFT JOIN {{ as_now('dim_product_user', 'user_key') }} AS pu
        ON
            fe.user_key = pu.version_key
            AND pu.is_current = TRUE
    WHERE
        fe.event_timestamp::DATE >= {{ history_start('day') }}
        AND fe.user_key <> '-1'
    GROUP BY ALL
)

SELECT
    fu.usage_date,
    fu.feature_key,
    fu.event_name,
    fu.feature_category,
    fu.display_name,
    fu.plan_tier,
    fu.source_system,
    fu.event_count,
    fu.unique_users,
    dt.total_dau,
    fu.unique_users / NULLIF(dt.total_dau, 0) * 100            AS adoption_rate_pct,
    CURRENT_TIMESTAMP()                                         AS record_updated_timestamp
FROM feature_usage AS fu
LEFT JOIN dau_by_tier AS dt
    ON
        dt.usage_date = fu.usage_date
        AND dt.plan_tier IS NOT DISTINCT FROM fu.plan_tier
        AND dt.source_system = fu.source_system
