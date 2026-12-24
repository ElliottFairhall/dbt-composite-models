-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01661__DT_TIME_TO_HIRE_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('recruiting' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH monthly_hires AS (
    SELECT
        DATE_TRUNC('month', fa.hired_at)            AS month_start,
        dj.department,
        dj.seniority_level,
        COUNT(*)                                    AS total_hires,
        AVG(fa.days_to_hire)                        AS avg_days_to_hire,
        PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY fa.days_to_hire) AS p50_days_to_hire,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY fa.days_to_hire) AS p75_days_to_hire,
        PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY fa.days_to_hire) AS p90_days_to_hire,
        AVG(fa.days_to_first_screen)                AS avg_days_to_first_screen,
        AVG(fa.days_to_offer)                       AS avg_days_to_offer,
        AVG(fa.days_to_hire - fa.days_to_offer)     AS avg_days_offer_to_hire
    FROM {{ live('fact_application') }}  AS fa
    INNER JOIN {{ source('pub_recruiting', 'dim_job_opening') }}   AS dj ON dj.job_key = fa.job_key
    WHERE
        fa.is_hired = TRUE
        AND fa.days_to_hire IS NOT NULL
        AND fa.hired_at >= {{ history_start('month') }}
    GROUP BY 1, 2, 3
)

SELECT
    m.month_start,
    m.department,
    m.seniority_level,
    m.total_hires,
    m.avg_days_to_hire,
    m.p50_days_to_hire,
    m.p75_days_to_hire,
    m.p90_days_to_hire,
    m.avg_days_to_first_screen,
    m.avg_days_to_offer,
    m.avg_days_offer_to_hire,
    p.avg_days_to_hire                              AS prior_month_avg_days_to_hire,
    DIV0(m.avg_days_to_hire - p.avg_days_to_hire, p.avg_days_to_hire) * 100 AS days_to_hire_change_pct
FROM monthly_hires AS m
-- the calendar month before, which has no row if nobody was hired in it
LEFT JOIN monthly_hires AS p
    ON
        p.month_start = DATEADD('month', -1, m.month_start)
        AND p.department IS NOT DISTINCT FROM m.department
        AND p.seniority_level IS NOT DISTINCT FROM m.seniority_level
