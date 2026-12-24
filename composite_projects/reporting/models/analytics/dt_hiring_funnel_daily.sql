-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01660__DT_HIRING_FUNNEL_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('recruiting' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH daily_funnel AS (
    SELECT
        CAST(fa.applied_at AS DATE)                 AS activity_date,
        dj.department,
        COUNT(DISTINCT fa.application_key)          AS total_applications,
        -- a stage is reached if the candidate has been through it or any later stage: someone who went from the
        -- screen straight to the onsite did not skip the phone call out of the funnel
        COUNT(
            DISTINCT CASE
                WHEN
                    COALESCE(fa.screened_at, fa.phone_interview_at, fa.technical_at, fa.onsite_at, fa.offer_at) IS NOT NULL OR fa.is_hired
                    THEN fa.application_key
            END
        ) AS reached_screen,
        COUNT(
            DISTINCT CASE
                WHEN COALESCE(fa.phone_interview_at, fa.technical_at, fa.onsite_at, fa.offer_at) IS NOT NULL OR fa.is_hired THEN fa.application_key
            END
        ) AS reached_phone,
        COUNT(DISTINCT CASE WHEN COALESCE(fa.technical_at, fa.onsite_at, fa.offer_at) IS NOT NULL OR fa.is_hired THEN fa.application_key END)
            AS reached_technical,
        COUNT(DISTINCT CASE WHEN COALESCE(fa.onsite_at, fa.offer_at) IS NOT NULL OR fa.is_hired THEN fa.application_key END) AS reached_onsite,
        COUNT(DISTINCT CASE WHEN fa.offer_at IS NOT NULL OR fa.is_hired THEN fa.application_key END) AS received_offer,
        COUNT(DISTINCT CASE WHEN fa.is_hired = TRUE THEN fa.application_key END) AS hired,
        COUNT(DISTINCT CASE WHEN fa.is_rejected = TRUE THEN fa.application_key END) AS rejected,
        COUNT(DISTINCT CASE WHEN fa.is_withdrawn = TRUE THEN fa.application_key END) AS withdrawn
    FROM {{ live('fact_application') }}  AS fa
    INNER JOIN {{ source('pub_recruiting', 'dim_job_opening') }}   AS dj ON dj.job_key = fa.job_key
    WHERE fa.applied_at >= {{ history_start('day') }}
    GROUP BY 1, 2
)

SELECT
    activity_date,
    department,
    total_applications,
    reached_screen,
    reached_phone,
    reached_technical,
    reached_onsite,
    received_offer,
    hired,
    rejected,
    withdrawn,
    reached_screen / NULLIF(total_applications, 0) * 100   AS screen_conversion_pct,
    reached_phone / NULLIF(reached_screen, 0) * 100   AS phone_conversion_pct,
    reached_technical / NULLIF(reached_phone, 0) * 100   AS technical_conversion_pct,
    reached_onsite / NULLIF(reached_technical, 0) * 100   AS onsite_conversion_pct,
    received_offer / NULLIF(reached_onsite, 0) * 100   AS offer_conversion_pct,
    hired / NULLIF(received_offer, 0) * 100   AS offer_accept_rate_pct,
    hired / NULLIF(total_applications, 0) * 100   AS overall_conversion_pct
FROM daily_funnel
