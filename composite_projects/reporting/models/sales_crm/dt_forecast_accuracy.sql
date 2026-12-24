-- From sql_scripts/30_MODELS_DB/SALES_CRM/V033__dynamic_tables_wave1/V01387__DT_FORECAST_ACCURACY.sql
{#- Full refresh: Snowflake fails to load this one incrementally (internal error, December 2026). -#}
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('reference_data' in var('domains') and 'sales_crm' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode='FULL',
    target_lag='4 hours',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

-- What was forecast is the pipeline on the first day of the month that expected to close in that month,
-- by forecast category, at the average rate of that day. What was won is each opportunity once, in the
-- month it closed, under the category it was forecast in, or 'Unforecast' when it was not in the
-- forecast. Taking every day's snapshot would count each opportunity once for every day of the month.
WITH month_starts AS (
    SELECT
        DATE_TRUNC('month', snapshot_date) AS month_start,
        MIN(snapshot_date) AS first_day
    FROM {{ current_keys('fact_pipeline_snapshot_daily') }}
    GROUP BY 1
),

forecast_rows AS (
    SELECT
        m.month_start,
        f.opportunity_key,
        f.forecast_category,
        f.amount * {{ fx_rate('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }}          AS amount,
        f.weighted_amount * {{ fx_rate('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }} AS weighted_amount,
        f.probability_pct,
        f.days_to_close,
        f.snapshot_key
    FROM {{ current_keys('fact_pipeline_snapshot_daily') }} AS f
    INNER JOIN month_starts AS m
        ON f.snapshot_date = m.first_day
    {{ fx_join('FX', "COALESCE(f.CURRENCY_CODE, " ~ reporting_currency() ~ ")", 'f.SNAPSHOT_DATE', 'Average') }}
    WHERE
        f.is_open = TRUE
        AND DATE_TRUNC('month', f.close_date) = m.month_start
),

won_rows AS (
    SELECT
        DATE_TRUNC('month', COALESCE(w.actual_close_date, w.snapshot_date)) AS month_start,
        w.opportunity_key,
        w.amount * {{ fx_rate('FX', "COALESCE(w.CURRENCY_CODE, " ~ reporting_currency() ~ ")") }} AS amount
    FROM (
        SELECT * FROM {{ current_keys('fact_pipeline_snapshot_daily') }}
        QUALIFY ROW_NUMBER() OVER (PARTITION BY opportunity_key ORDER BY snapshot_date DESC) = 1
    ) AS w
    {{ fx_join('FX', "COALESCE(w.CURRENCY_CODE, " ~ reporting_currency() ~ ")", 'COALESCE(w.ACTUAL_CLOSE_DATE, w.SNAPSHOT_DATE)', 'Average') }}
    WHERE
        w.is_won = TRUE
        AND w.is_closed = TRUE
),

monthly_forecast AS (
    SELECT
        month_start,
        forecast_category,
        SUM(weighted_amount)    AS total_forecast_amount,
        SUM(amount)             AS total_pipeline_amount,
        COUNT(snapshot_key)     AS open_opportunity_count,
        AVG(probability_pct)    AS avg_win_probability,
        AVG(days_to_close)      AS avg_days_to_close
    FROM forecast_rows
    GROUP BY 1, 2
),

monthly_actuals AS (
    SELECT
        w.month_start,
        COALESCE(fr.forecast_category, 'Unforecast') AS forecast_category,
        COUNT(DISTINCT w.opportunity_key)            AS won_deal_count,
        SUM(w.amount)                                AS won_revenue
    FROM won_rows AS w
    LEFT JOIN forecast_rows AS fr
        ON
            fr.opportunity_key = w.opportunity_key
            AND fr.month_start = w.month_start
    GROUP BY 1, 2
),

keys AS (
    SELECT
        month_start,
        forecast_category
    FROM monthly_forecast
    UNION DISTINCT
    SELECT
        month_start,
        forecast_category
    FROM monthly_actuals
)

SELECT
    d.year,
    d.month_number,
    d.month_name,
    k.forecast_category,
    ZEROIFNULL(mf.open_opportunity_count)                                       AS open_opportunity_count,
    ZEROIFNULL(mf.total_pipeline_amount)                                        AS total_pipeline_amount,
    ZEROIFNULL(mf.total_forecast_amount)                                        AS total_forecast_amount,
    mf.avg_win_probability,
    mf.avg_days_to_close,
    ZEROIFNULL(ma.won_deal_count)                                               AS won_deal_count,
    ZEROIFNULL(ma.won_revenue)                                                  AS actual_won_revenue,
    ZEROIFNULL(mf.total_forecast_amount) - ZEROIFNULL(ma.won_revenue)           AS forecast_variance,
    CASE
        WHEN mf.total_forecast_amount > 0
            THEN ZEROIFNULL(ma.won_revenue) / mf.total_forecast_amount
    END                                                                          AS forecast_accuracy_rate
FROM keys AS k
INNER JOIN {{ source('pub_reference_data', 'dim_date') }} AS d
    ON d.full_date = k.month_start
LEFT JOIN monthly_forecast AS mf
    ON mf.month_start = k.month_start AND mf.forecast_category = k.forecast_category
LEFT JOIN monthly_actuals AS ma
    ON ma.month_start = k.month_start AND ma.forecast_category = k.forecast_category
