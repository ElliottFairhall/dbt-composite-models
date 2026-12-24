-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01662__DT_RECRUITING_SOURCE_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('recruiting' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH monthly_source AS (
    SELECT
        DATE_TRUNC('month', fa.applied_at)          AS month_start,
        dc.source_channel,
        dj.department,
        COUNT(*)                                    AS applications,
        SUM(CASE WHEN fa.is_hired = TRUE THEN 1 ELSE 0 END) AS hires,
        SUM(CASE WHEN fa.is_rejected = TRUE THEN 1 ELSE 0 END) AS rejections,
        SUM(CASE WHEN fa.is_withdrawn = TRUE THEN 1 ELSE 0 END) AS withdrawals,
        SUM(CASE WHEN fa.offer_at IS NOT NULL THEN 1 ELSE 0 END) AS offers_made,
        AVG(CASE WHEN fa.is_hired = TRUE THEN fa.days_to_hire END) AS avg_days_to_hire,
        COUNT(DISTINCT CASE WHEN fa.is_hired = TRUE THEN dj.job_key END) AS unique_roles_filled
    FROM {{ live('fact_application') }}  AS fa
    INNER JOIN {{ source('pub_recruiting', 'dim_candidate') }}     AS dc ON dc.candidate_key = fa.candidate_key
    INNER JOIN {{ source('pub_recruiting', 'dim_job_opening') }}   AS dj ON dj.job_key = fa.job_key
    WHERE fa.applied_at >= {{ history_start('month') }}
    GROUP BY 1, 2, 3
)

SELECT
    m.month_start,
    m.source_channel,
    m.department,
    m.applications,
    m.hires,
    m.rejections,
    m.withdrawals,
    m.offers_made,
    m.unique_roles_filled,
    m.avg_days_to_hire,
    DIV0(m.hires, m.applications) * 100      AS hire_rate_pct,
    DIV0(m.hires, m.offers_made) * 100      AS offer_accept_rate_pct,
    DIV0(m.rejections, m.applications) * 100      AS rejection_rate_pct,
    DIV0(m.withdrawals, m.applications) * 100      AS withdrawal_rate_pct,
    p.applications                                  AS prior_month_applications,
    DIV0(m.applications - p.applications, p.applications) * 100 AS application_growth_pct
FROM monthly_source AS m
-- the calendar month before, which has no row if there were no applications in it
LEFT JOIN monthly_source AS p
    ON
        p.month_start = DATEADD('month', -1, m.month_start)
        AND p.source_channel IS NOT DISTINCT FROM m.source_channel
        AND p.department IS NOT DISTINCT FROM m.department
