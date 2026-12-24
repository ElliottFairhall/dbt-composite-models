-- From sql_scripts/30_MODELS_DB/SUBSCRIPTIONS/V033__dynamic_tables_wave1/V01428__DT_MRR_MOVEMENT_DAILY.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'subscriptions' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- Each day's recurring revenue movements by type, plan and currency, and in the reporting currency at
-- the average rate of the day, with the running total of all movements to date (the change in monthly
-- recurring revenue since the start). A cancellation names no plan of its own, so it is counted under
-- the plan the subscription is on.
WITH movement_base AS (
    SELECT
        dd.full_date                                                AS movement_date,
        f.date_key,
        f.movement_type,
        COALESCE(dsp.plan_name, 'Unknown plan')                     AS plan_name,
        dsp.billing_interval,
        f.currency,
        f.mrr_amount,
        f.mrr_amount * {{ fx_rate('FX', "COALESCE(f.CURRENCY, " ~ reporting_currency() ~ ")") }}                  AS mrr_amount_usd,
        f.subscription_id
    FROM {{ current_keys('fact_subscription_mrr_movement') }} AS f
    INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS dd
        ON f.date_key = dd.date_key
    LEFT JOIN {{ current_keys('dim_subscription') }} AS sub
        ON
            f.subscription_key = sub.subscription_key
            AND sub.is_current = TRUE
    LEFT JOIN {{ source('pub_subscriptions', 'dim_subscription_plan') }} AS dsp
        ON dsp.plan_key = COALESCE(NULLIF(f.plan_key, '-1'), sub.plan_key)
    {{ fx_join('FX', "COALESCE(f.CURRENCY, " ~ reporting_currency() ~ ")", 'dd.FULL_DATE', 'Average') }}
),

daily_agg AS (
    SELECT
        movement_date,
        date_key,
        movement_type,
        plan_name,
        billing_interval,
        currency,
        COUNT(DISTINCT subscription_id)         AS subscription_count,
        SUM(mrr_amount)                         AS net_mrr_change,
        SUM(CASE WHEN mrr_amount > 0 THEN mrr_amount ELSE 0 END)    AS positive_mrr,
        SUM(CASE WHEN mrr_amount < 0 THEN ABS(mrr_amount) ELSE 0 END) AS negative_mrr,
        SUM(mrr_amount_usd)                     AS net_mrr_change_usd,
        SUM(CASE WHEN mrr_amount > 0 THEN mrr_amount_usd ELSE 0 END)    AS positive_mrr_usd,
        SUM(CASE WHEN mrr_amount < 0 THEN ABS(mrr_amount_usd) ELSE 0 END) AS negative_mrr_usd
    FROM movement_base
    GROUP BY
        movement_date, date_key, movement_type,
        plan_name, billing_interval, currency
)

SELECT
    movement_date,
    date_key,
    movement_type,
    plan_name,
    billing_interval,
    currency,
    subscription_count,
    net_mrr_change,
    positive_mrr,
    negative_mrr,
    net_mrr_change_usd,
    positive_mrr_usd,
    negative_mrr_usd,
    SUM(net_mrr_change) OVER (
        PARTITION BY currency, movement_type
        ORDER BY movement_date, plan_name, billing_interval
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                           AS cumulative_mrr_change,
    SUM(net_mrr_change_usd) OVER (
        ORDER BY movement_date
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                           AS cumulative_net_mrr_usd
FROM daily_agg
ORDER BY movement_date DESC, movement_type ASC
