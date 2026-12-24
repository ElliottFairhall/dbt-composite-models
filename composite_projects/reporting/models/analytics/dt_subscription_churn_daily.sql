-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01439__DT_SUBSCRIPTION_CHURN_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'subscriptions' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH churn_events AS (
    SELECT
        dd.full_date                                                AS churn_date,
        f.currency,
        f.subscription_id,
        f.plan_key,
        dsp.plan_name,
        dsp.billing_interval,
        ABS(f.mrr_amount)                                           AS mrr_churned,
        f.previous_mrr
    FROM {{ current_keys('fact_subscription_mrr_movement') }} AS f
    INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS dd
        ON f.date_key = dd.date_key
    LEFT JOIN {{ source('pub_subscriptions', 'dim_subscription_plan') }} AS dsp
        ON f.plan_key = dsp.plan_key
    WHERE
        f.movement_type = 'churn'
        AND dd.full_date >= {{ history_start('day') }}
),

active_prior AS (
    -- active when the day started
    SELECT
        dd.full_date                                                AS report_date,
        p.currency,
        COUNT(DISTINCT p.subscription_id)                           AS active_count_start
    FROM {{ source('pub_reference_data', 'dim_date') }} AS dd
    INNER JOIN {{ subscription_periods() }} AS p
        ON
            p.from_date < dd.full_date
            AND dd.full_date <= p.to_date
            AND p.mrr > 0
    WHERE
        dd.full_date >= {{ history_start('day') }}
        AND dd.full_date <= CURRENT_DATE()
    GROUP BY dd.full_date, p.currency
),

churn_daily AS (
    SELECT
        churn_date,
        currency,
        COUNT(DISTINCT subscription_id)                             AS churned_subscriptions,
        SUM(mrr_churned)                                            AS mrr_churned,
        SUM(previous_mrr)                                           AS previous_mrr_total
    FROM churn_events
    GROUP BY churn_date, currency
)

SELECT
    cd.churn_date                                                   AS report_date,
    cd.currency,
    cd.churned_subscriptions,
    cd.mrr_churned,
    COALESCE(ap.active_count_start, 0)                              AS active_at_start,
    DIV0(cd.churned_subscriptions, NULLIF(ap.active_count_start, 0)) AS subscription_churn_rate,
    DIV0(cd.mrr_churned, NULLIF(cd.previous_mrr_total, 0))         AS revenue_churn_rate,
    ROUND(
        DIV0(cd.churned_subscriptions, NULLIF(ap.active_count_start, 0)) * 100,
        4
    )                                                               AS subscription_churn_rate_pct,
    ROUND(
        DIV0(cd.mrr_churned, NULLIF(cd.previous_mrr_total, 0)) * 100,
        4
    )                                                               AS revenue_churn_rate_pct
FROM churn_daily AS cd
LEFT JOIN active_prior AS ap
    ON
        cd.churn_date = ap.report_date
        AND cd.currency = ap.currency
ORDER BY cd.churn_date DESC, cd.currency ASC
