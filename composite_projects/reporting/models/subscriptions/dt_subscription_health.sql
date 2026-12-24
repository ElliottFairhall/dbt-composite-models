-- From sql_scripts/30_MODELS_DB/SUBSCRIPTIONS/V033__dynamic_tables_wave1/V01427__DT_SUBSCRIPTION_HEALTH.sql
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('subscriptions' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

WITH status_changes AS (
    SELECT
        subscription_id,
        MAX(effective_from_date) AS changed_date
    FROM (
        SELECT
            subscription_id,
            effective_from_date,
            status,
            LAG(status) OVER (PARTITION BY subscription_id ORDER BY effective_from) AS status_before
        FROM {{ current_keys('dim_subscription') }}
    ) AS versions
    WHERE status_before <> status
    GROUP BY subscription_id
)

SELECT
    ds.subscription_key,
    ds.subscription_id,
    ds.customer_key,
    ds.customer_id,
    ds.plan_key,
    ds.plan_id,
    COALESCE(dsp.plan_name, 'Unknown plan') AS plan_name,
    dsp.billing_interval,
    ds.status,
    ds.mrr,
    ds.currency,
    ds.mrr * {{ fx_rate('FX', "COALESCE(ds.CURRENCY, " ~ reporting_currency() ~ ")") }} AS mrr_usd,
    ds.current_period_start,
    ds.current_period_end,
    ds.trial_start,
    ds.trial_end,
    ds.cancel_at,
    ds.canceled_at,
    ds.cancel_at_period_end,
    ds.collection_method,
    -- since the status last changed, or since the subscription began
    COALESCE(sc.changed_date, CAST(ds.record_created_at AS DATE), ds.effective_from_date) AS status_since_date,
    DATEDIFF('day', COALESCE(sc.changed_date, CAST(ds.record_created_at AS DATE), ds.effective_from_date), CURRENT_DATE()) AS days_in_current_status,
    DATEDIFF('day', ds.current_period_end, CURRENT_DATE())         AS days_past_period_end,
    COALESCE(ds.status = 'trialing' AND ds.trial_end <= CURRENT_TIMESTAMP(), FALSE)                                                             AS is_trial_expired,
    CASE
        WHEN
            ds.status = 'past_due'
            AND DATEDIFF('day', ds.current_period_end, CURRENT_DATE()) > 7 THEN 'high'
        WHEN ds.status = 'past_due' THEN 'medium'
        WHEN ds.cancel_at_period_end = TRUE THEN 'medium'
        WHEN ds.status = 'trialing' AND ds.trial_end <= CURRENT_TIMESTAMP() THEN 'medium'
        ELSE 'low'
    END                                                             AS churn_risk,
    ds.source_system
FROM {{ current_keys('dim_subscription') }} AS ds
LEFT JOIN {{ source('pub_subscriptions', 'dim_subscription_plan') }} AS dsp
    ON ds.plan_key = dsp.plan_key
LEFT JOIN status_changes AS sc
    ON sc.subscription_id = ds.subscription_id
-- the monthly amount in the reporting currency at today's closing rate
{{ fx_join('FX', "COALESCE(ds.CURRENCY, " ~ reporting_currency() ~ ")", 'CURRENT_DATE()', 'Closing') }}
WHERE
    ds.is_current = TRUE
    AND ds.status NOT IN ('canceled', 'void')
