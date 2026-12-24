-- From sql_scripts/30_MODELS_DB/SUBSCRIPTIONS/V039__views_wave1/V01429__VW_SUBSCRIPTION_COHORT_RETENTION.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('subscriptions' in var('domains'))),
    materialized='view'
) }}

-- Subscriptions by the month they started, followed month by month. Month 0 is everyone who started
-- (the whole cohort, whatever happened before month end); later months count those paying at each month
-- end (or today, for the current month). A month in which the whole cohort has gone still has a row,
-- with none retained. Revenue retention is the monthly recurring revenue still paid over what the
-- cohort started with, so expansion shows as above 100%. Cohorts are by currency, so amounts add.
WITH periods AS (
    SELECT
        subscription_id,
        currency,
        from_date,
        to_date,
        mrr
    FROM {{ subscription_periods() }} AS p
),

first_subscription AS (
    SELECT
        subscription_id,
        currency,
        DATE_TRUNC('month', from_date)                              AS cohort_month,
        mrr                                                         AS first_mrr
    FROM periods
    WHERE mrr > 0
    QUALIFY ROW_NUMBER() OVER (PARTITION BY subscription_id ORDER BY from_date) = 1
),

cohort_sizes AS (
    SELECT
        cohort_month,
        currency,
        COUNT(DISTINCT subscription_id)             AS cohort_size,
        SUM(first_mrr)                              AS cohort_mrr
    FROM first_subscription
    GROUP BY cohort_month, currency
),

month_ends AS (
    -- the last day of each month so far: what was active then counts for the month
    SELECT
        month_start_date                                            AS active_month,
        MAX(full_date)                                              AS on_date
    FROM {{ source('pub_reference_data', 'dim_date') }}
    WHERE full_date <= CURRENT_DATE()
    GROUP BY month_start_date
),

member_months AS (
    SELECT
        fs.cohort_month,
        fs.currency,
        fs.subscription_id,
        fs.first_mrr,
        m.on_date,
        DATEDIFF('month', fs.cohort_month, m.active_month)          AS period_number
    FROM first_subscription AS fs
    INNER JOIN month_ends AS m
        ON m.active_month >= fs.cohort_month
),

retention_counts AS (
    SELECT
        mm.cohort_month,
        mm.currency,
        mm.period_number,
        COUNT(DISTINCT CASE
            WHEN mm.period_number = 0 OR p.subscription_id IS NOT NULL
                THEN mm.subscription_id
        END)            AS retained_subscriptions,
        SUM(CASE WHEN mm.period_number = 0 THEN mm.first_mrr ELSE COALESCE(p.mrr, 0) END) AS retained_mrr
    FROM member_months AS mm
    LEFT JOIN periods AS p
        ON
            p.subscription_id = mm.subscription_id
            AND p.from_date <= mm.on_date
            AND mm.on_date < p.to_date
            AND p.mrr > 0
    GROUP BY mm.cohort_month, mm.currency, mm.period_number
)

SELECT
    rc.cohort_month,
    rc.currency,
    rc.period_number,
    cs.cohort_size,
    rc.retained_subscriptions,
    rc.retained_subscriptions / NULLIF(cs.cohort_size, 0)   AS retention_rate,
    ROUND(rc.retained_subscriptions / NULLIF(cs.cohort_size, 0) * 100, 2) AS retention_rate_pct,
    cs.cohort_mrr,
    rc.retained_mrr,
    rc.retained_mrr / NULLIF(cs.cohort_mrr, 0)              AS mrr_retention_rate
FROM retention_counts AS rc
INNER JOIN cohort_sizes AS cs
    ON
        rc.cohort_month = cs.cohort_month
        AND rc.currency = cs.currency
ORDER BY rc.cohort_month DESC, rc.period_number ASC
