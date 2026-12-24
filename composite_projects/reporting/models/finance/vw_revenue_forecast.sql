-- Revenue to come by month over 18 months, as of one date (var forecast_as_of_date, today when
-- unset): recurring revenue of live subscriptions until a known cancellation, and open sales
-- opportunities weighted by probability, in the month they are expected to close. The two are not
-- added together, as an opportunity amount need not be monthly revenue. Open opportunities whose
-- close date has passed are shown separately in the current month.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'sales_crm' in var('domains') and 'subscriptions' in var('domains'))),
    materialized='view'
) }}

WITH months AS (
    SELECT
        period_number,
        start_date,
        end_date,
        as_of_date
    FROM {{ ref('vw_forecast_period') }}
    WHERE series_code = 'ROLLING_MONTHS'
),

subscriptions AS (
    SELECT
        subscription_id,
        currency AS currency_code,
        mrr,
        CAST(COALESCE(
            cancel_at,
            CASE WHEN cancel_at_period_end THEN current_period_end END
        ) AS DATE) AS ends_on
    FROM {{ live('dim_subscription') }} AS s
    WHERE is_current AND LOWER(status) IN ('active', 'past_due') AND mrr <> 0
),

recurring AS (
    SELECT
        m.start_date AS month_start,
        s.currency_code,
        SUM(s.mrr) AS contracted_recurring_revenue,
        COUNT(*) AS subscriptions
    FROM months AS m
    INNER JOIN subscriptions AS s
        ON s.ends_on IS NULL OR s.ends_on >= m.start_date
    GROUP BY 1, 2
),

open_deals AS (
    SELECT
        currency_code,
        amount,
        amount * COALESCE(probability_pct, 0) / 100 AS weighted,
        CAST(close_date AS DATE) AS close_date
    FROM {{ live('dim_opportunity') }} AS o
    WHERE is_current AND NOT COALESCE(is_closed, FALSE)
),

pipeline AS (
    SELECT
        m.start_date AS month_start,
        d.currency_code,
        SUM(CASE WHEN d.close_date >= m.as_of_date THEN d.amount ELSE 0 END) AS open_pipeline,
        SUM(CASE WHEN d.close_date >= m.as_of_date THEN d.weighted ELSE 0 END) AS weighted_pipeline,
        SUM(CASE WHEN d.close_date < m.as_of_date THEN d.weighted ELSE 0 END) AS past_due_pipeline,
        COUNT(*) AS opportunities
    FROM months AS m
    INNER JOIN open_deals AS d
        ON
            d.close_date BETWEEN m.start_date AND m.end_date
            OR (m.period_number = 1 AND d.close_date < m.start_date)
    GROUP BY 1, 2
)

SELECT
    COALESCE(r.month_start, p.month_start) AS month_start,
    COALESCE(r.currency_code, p.currency_code) AS currency_code,
    COALESCE(r.contracted_recurring_revenue, 0) AS contracted_recurring_revenue,
    COALESCE(r.subscriptions, 0) AS subscriptions,
    COALESCE(p.open_pipeline, 0) AS open_pipeline,
    COALESCE(p.weighted_pipeline, 0) AS weighted_pipeline,
    COALESCE(p.past_due_pipeline, 0) AS past_due_pipeline,
    COALESCE(p.opportunities, 0) AS opportunities
FROM recurring AS r
FULL OUTER JOIN pipeline AS p
    ON p.month_start = r.month_start AND p.currency_code = r.currency_code
