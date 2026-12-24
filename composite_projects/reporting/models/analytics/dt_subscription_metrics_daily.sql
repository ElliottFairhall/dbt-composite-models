-- From sql_scripts/40_ANALYTICS_DB/V033__dynamic_tables_wave1/V01438__DT_SUBSCRIPTION_METRICS_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'subscriptions' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH daily_snapshot AS (
    SELECT
        dd.full_date                                                AS report_date,
        p.currency,
        p.mrr,
        p.subscription_id,
        ds.customer_id
    FROM {{ source('pub_reference_data', 'dim_date') }} AS dd
    INNER JOIN {{ subscription_periods() }} AS p
        ON
            p.from_date <= dd.full_date
            AND dd.full_date < p.to_date
            AND p.mrr > 0
    LEFT JOIN {{ current_keys('dim_subscription') }} AS ds
        ON
            ds.subscription_id = p.subscription_id
            AND ds.is_current = TRUE
    WHERE
        dd.full_date >= {{ history_start('day') }}
        AND dd.full_date <= CURRENT_DATE()
),

mrr_movements AS (
    SELECT
        dd.full_date                                                AS report_date,
        f.currency,
        f.movement_type,
        SUM(f.mrr_amount)                                           AS mrr_change
    FROM {{ current_keys('fact_subscription_mrr_movement') }} AS f
    INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS dd
        ON f.date_key = dd.date_key
    WHERE dd.full_date >= {{ history_start('day') }}
    GROUP BY dd.full_date, f.currency, f.movement_type
),

daily_agg AS (
    SELECT
        report_date,
        currency,
        COUNT(DISTINCT subscription_id)                             AS active_subscriptions,
        COUNT(DISTINCT customer_id)                                AS active_customers,
        SUM(mrr)                                                    AS mrr,
        SUM(mrr) * 12                                               AS arr,
        DIV0(SUM(mrr), COUNT(DISTINCT subscription_id))             AS arpu
    FROM daily_snapshot
    GROUP BY report_date, currency
)

SELECT
    da.report_date,
    da.currency,
    da.active_subscriptions,
    da.active_customers,
    da.mrr,
    da.arr,
    da.arpu,
    COALESCE(new_mrr.mrr_change, 0)                                 AS new_mrr,
    COALESCE(expansion.mrr_change, 0)                               AS expansion_mrr,
    COALESCE(ABS(contraction.mrr_change), 0)                        AS contraction_mrr,
    COALESCE(ABS(churn.mrr_change), 0)                              AS churned_mrr,
    COALESCE(reactivation.mrr_change, 0)                            AS reactivation_mrr,
    LAG(da.mrr) OVER (
        PARTITION BY da.currency ORDER BY da.report_date
    )                                                               AS prior_day_mrr,
    da.mrr - ZEROIFNULL(LAG(da.mrr) OVER (
        PARTITION BY da.currency ORDER BY da.report_date
    ))                                                              AS mrr_net_change
FROM daily_agg AS da
LEFT JOIN mrr_movements AS new_mrr
    ON
        da.report_date = new_mrr.report_date
        AND da.currency = new_mrr.currency
        AND new_mrr.movement_type = 'new'
LEFT JOIN mrr_movements AS expansion
    ON
        da.report_date = expansion.report_date
        AND da.currency = expansion.currency
        AND expansion.movement_type = 'expansion'
LEFT JOIN mrr_movements AS contraction
    ON
        da.report_date = contraction.report_date
        AND da.currency = contraction.currency
        AND contraction.movement_type = 'contraction'
LEFT JOIN mrr_movements AS churn
    ON
        da.report_date = churn.report_date
        AND da.currency = churn.currency
        AND churn.movement_type = 'churn'
LEFT JOIN mrr_movements AS reactivation
    ON
        da.report_date = reactivation.report_date
        AND da.currency = reactivation.currency
        AND reactivation.movement_type = 'reactivation'
ORDER BY da.report_date DESC, da.currency ASC
