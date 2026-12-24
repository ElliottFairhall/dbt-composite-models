-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01440__DT_REVENUE_COHORT_MONTHLY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('subscriptions' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='24 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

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
        mrr                                                         AS initial_mrr,
        DATE_TRUNC('month', from_date)                              AS cohort_month
    FROM periods
    WHERE mrr > 0
    QUALIFY ROW_NUMBER() OVER (PARTITION BY subscription_id ORDER BY from_date) = 1
),

cohort_sizes AS (
    SELECT
        cohort_month,
        currency,
        COUNT(DISTINCT subscription_id)                             AS cohort_subscription_count,
        SUM(initial_mrr)                                            AS cohort_initial_mrr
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

active_by_month AS (
    SELECT
        fs.cohort_month,
        fs.currency,
        m.active_month,
        DATEDIFF('month', fs.cohort_month, m.active_month)          AS period_number,
        p.subscription_id,
        p.mrr
    FROM first_subscription AS fs
    INNER JOIN month_ends AS m
        ON m.active_month >= fs.cohort_month
    INNER JOIN periods AS p
        ON
            p.subscription_id = fs.subscription_id
            AND p.from_date <= m.on_date
            AND m.on_date < p.to_date
            AND p.mrr > 0
),

retention_by_period AS (
    SELECT
        cohort_month,
        currency,
        period_number,
        COUNT(DISTINCT subscription_id)                             AS retained_subscriptions,
        SUM(mrr)                                                    AS retained_mrr
    FROM active_by_month
    GROUP BY cohort_month, currency, period_number
)

SELECT
    rp.cohort_month,
    rp.currency,
    rp.period_number,
    cs.cohort_subscription_count,
    cs.cohort_initial_mrr,
    rp.retained_subscriptions,
    rp.retained_mrr,
    DIV0(rp.retained_subscriptions, cs.cohort_subscription_count)  AS subscription_retention_rate,
    DIV0(rp.retained_mrr, cs.cohort_initial_mrr)                   AS revenue_retention_rate,
    ROUND(
        DIV0(rp.retained_subscriptions, cs.cohort_subscription_count) * 100,
        2
    )                                                               AS subscription_retention_pct,
    ROUND(
        DIV0(rp.retained_mrr, cs.cohort_initial_mrr) * 100,
        2
    )                                                               AS revenue_retention_pct,
    SUM(rp.retained_mrr) OVER (
        PARTITION BY rp.cohort_month, rp.currency
        ORDER BY rp.period_number
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                                               AS cumulative_cohort_revenue
FROM retention_by_period AS rp
INNER JOIN cohort_sizes AS cs
    ON
        rp.cohort_month = cs.cohort_month
        AND rp.currency = cs.currency
ORDER BY rp.cohort_month DESC, rp.period_number ASC
