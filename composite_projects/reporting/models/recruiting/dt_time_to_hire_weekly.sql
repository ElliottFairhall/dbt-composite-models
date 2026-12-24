-- From sql_scripts/30_MODELS_DB/RECRUITING/V033__dynamic_tables_wave1/V01649__DT_TIME_TO_HIRE_WEEKLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('recruiting' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Hires by the week they were made, so the figures follow when people joined, with how long each took
-- from application. A hire for a job or candidate we cannot place is kept.
WITH hired_apps AS (
    SELECT
        DATE_TRUNC('week', fa.hired_at)             AS week_start,
        COALESCE(dj.department, 'Unknown job')      AS department,
        COALESCE(dc.source_channel, 'Unknown channel') AS source_channel,
        dj.seniority_level,
        fa.days_to_hire,
        fa.days_to_first_screen,
        fa.days_to_offer
    FROM {{ live('fact_application') }}  AS fa
    LEFT JOIN {{ source('pub_recruiting', 'dim_job_opening') }}   AS dj ON dj.job_key = fa.job_key
    LEFT JOIN {{ source('pub_recruiting', 'dim_candidate') }}     AS dc ON dc.candidate_key = fa.candidate_key
    WHERE
        fa.is_hired = TRUE
        AND fa.hired_at >= {{ history_start('week') }}
        AND fa.days_to_hire IS NOT NULL
)

SELECT
    week_start,
    department,
    source_channel,
    seniority_level,
    COUNT(*)                                                                    AS hires,
    AVG(days_to_hire)                                                           AS avg_days_to_hire,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY days_to_hire)                  AS p50_days_to_hire,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY days_to_hire)                  AS p75_days_to_hire,
    PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY days_to_hire)                  AS p90_days_to_hire,
    AVG(days_to_first_screen)                                                   AS avg_days_to_first_screen,
    AVG(days_to_offer)                                                          AS avg_days_to_offer
FROM hired_apps
GROUP BY 1, 2, 3, 4
