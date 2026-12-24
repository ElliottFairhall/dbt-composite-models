-- From sql_scripts/30_MODELS_DB/RECRUITING/V033__dynamic_tables_wave1/V01648__DT_PIPELINE_HEALTH_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('recruiting' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Applications by the day they were received, by department and seniority: how many are still open and
-- where those sit now, how many ended and how, and how far all of them got. Rates are worked from how
-- far applications got (not from where they sit now) and are empty when nothing could have passed.
WITH daily_apps AS (
    SELECT
        CAST(fa.applied_at AS DATE)                 AS pipeline_date,
        COALESCE(dj.department, 'Unknown job')      AS department,
        dj.seniority_level,
        COUNT(*)                                    AS total_applications,
        SUM(CASE WHEN fa.is_active = TRUE THEN 1 ELSE 0 END)  AS total_active,
        SUM(CASE WHEN fa.is_active AND fa.current_stage = 'applied' THEN 1 ELSE 0 END)  AS stage_applied,
        SUM(CASE WHEN fa.is_active AND fa.current_stage = 'screening' THEN 1 ELSE 0 END)  AS stage_screening,
        SUM(CASE WHEN fa.is_active AND fa.current_stage = 'phone_interview' THEN 1 ELSE 0 END)  AS stage_phone_interview,
        SUM(CASE WHEN fa.is_active AND fa.current_stage = 'technical' THEN 1 ELSE 0 END)  AS stage_technical,
        SUM(CASE WHEN fa.is_active AND fa.current_stage = 'onsite' THEN 1 ELSE 0 END)  AS stage_onsite,
        SUM(CASE WHEN fa.is_active AND fa.current_stage = 'offer' THEN 1 ELSE 0 END)  AS stage_offer,
        SUM(CASE WHEN fa.is_hired = TRUE THEN 1 ELSE 0 END)  AS total_hired,
        SUM(CASE WHEN fa.is_rejected = TRUE THEN 1 ELSE 0 END)  AS total_rejected,
        SUM(CASE WHEN fa.is_withdrawn = TRUE THEN 1 ELSE 0 END)  AS total_withdrawn,
        SUM(CASE WHEN fa.screened_at IS NOT NULL THEN 1 ELSE 0 END)  AS reached_screen,
        SUM(CASE WHEN fa.phone_interview_at IS NOT NULL THEN 1 ELSE 0 END)  AS reached_phone,
        SUM(CASE WHEN fa.technical_at IS NOT NULL THEN 1 ELSE 0 END)  AS reached_technical,
        SUM(CASE WHEN fa.onsite_at IS NOT NULL THEN 1 ELSE 0 END)  AS reached_onsite,
        SUM(CASE WHEN fa.offer_at IS NOT NULL THEN 1 ELSE 0 END)  AS received_offer
    FROM {{ live('fact_application') }}  AS fa
    LEFT JOIN {{ source('pub_recruiting', 'dim_job_opening') }}   AS dj ON dj.job_key = fa.job_key
    WHERE fa.applied_at >= {{ history_start('day') }}
    GROUP BY 1, 2, 3
)

SELECT
    pipeline_date,
    department,
    seniority_level,
    total_applications,
    total_active,
    stage_applied,
    stage_screening,
    stage_phone_interview,
    stage_technical,
    stage_onsite,
    stage_offer,
    total_hired,
    total_rejected,
    total_withdrawn,
    reached_screen,
    reached_phone,
    reached_technical,
    reached_onsite,
    received_offer,
    reached_screen / NULLIF(total_applications, 0) * 100    AS screen_rate_pct,
    reached_phone / NULLIF(reached_screen, 0) * 100         AS phone_pass_rate_pct,
    reached_onsite / NULLIF(reached_technical, 0) * 100     AS technical_pass_rate_pct,
    total_hired / NULLIF(received_offer, 0) * 100           AS offer_accept_rate_pct,
    received_offer / NULLIF(total_applications, 0) * 100    AS offer_conversion_rate_pct
FROM daily_apps
