-- From sql_scripts/30_MODELS_DB/RECRUITING/V033__dynamic_tables_wave1/V01650__DT_SOURCE_CHANNEL_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('recruiting' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Applications by the month they were received and the candidate's source channel, with how many of
-- those applications ended in a hire. The month before is the calendar month before, and counts as
-- none when the channel had no applications then, so growth is empty rather than measured against an
-- older month.
WITH monthly_apps AS (
    SELECT
        DATE_TRUNC('month', fa.applied_at)          AS month_start,
        COALESCE(dc.source_channel, 'Unknown channel') AS source_channel,
        COUNT(*)                                    AS applications,
        SUM(CASE WHEN fa.is_hired = TRUE THEN 1 ELSE 0 END)  AS hires,
        SUM(CASE WHEN fa.is_rejected = TRUE THEN 1 ELSE 0 END)  AS rejections,
        SUM(CASE WHEN fa.is_withdrawn = TRUE THEN 1 ELSE 0 END)  AS withdrawals,
        AVG(CASE WHEN fa.is_hired = TRUE THEN fa.days_to_hire END)      AS avg_days_to_hire,
        AVG(CASE WHEN fa.offer_at IS NOT NULL THEN fa.days_to_offer END) AS avg_days_to_offer
    FROM {{ live('fact_application') }}  AS fa
    LEFT JOIN {{ source('pub_recruiting', 'dim_candidate') }}     AS dc ON dc.candidate_key = fa.candidate_key
    WHERE fa.applied_at >= {{ history_start('month') }}
    GROUP BY 1, 2
)

SELECT
    m.month_start,
    m.source_channel,
    m.applications,
    m.hires,
    m.rejections,
    m.withdrawals,
    m.hires / NULLIF(m.applications, 0) * 100       AS hire_rate_pct,
    m.avg_days_to_hire,
    m.avg_days_to_offer,
    COALESCE(p.applications, 0)                     AS prior_month_applications,
    (m.applications - COALESCE(p.applications, 0)) / NULLIF(p.applications, 0) * 100 AS application_growth_pct
FROM monthly_apps AS m
LEFT JOIN monthly_apps AS p
    ON
        p.source_channel = m.source_channel
        AND p.month_start = DATEADD('month', -1, m.month_start)
