-- Saved forecasts against what happened, by kind, currency and how many months ahead they were made.
-- Only months that have ended are scored. Actuals: the ledger for finance; subscriptions live at the
-- start of the month for recurring revenue; opportunities won and closed in the month for pipeline.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'sales_crm' in var('domains') and 'subscriptions' in var('domains'))),
    materialized='view'
) }}

WITH anchor AS (
    {{ forecast_anchor() }}
),

finished AS (
    SELECT
        s.forecast_date,
        s.forecast_kind,
        s.legal_entity_key,
        s.cost_center_key,
        s.gl_account_key,
        s.currency_code,
        s.target_month,
        s.amount
    FROM {{ ref('snap_forecast') }} AS s
    CROSS JOIN anchor AS a
    WHERE s.target_month < a.month_start
),

ledger AS (
    SELECT
        legal_entity_key,
        cost_center_key,
        gl_account_key,
        CAST(DATE_TRUNC('month', period_end_date) AS DATE) AS target_month,
        SUM(actual_amount) AS actual
    FROM {{ ref('vw_finance_forecast_period') }}
    GROUP BY 1, 2, 3, 4
),

recurring AS (
    SELECT
        m.target_month,
        p.currency,
        SUM(p.mrr) AS actual
    FROM (SELECT DISTINCT target_month FROM finished) AS m
    INNER JOIN {{ subscription_periods() }} AS p
        ON p.from_date <= m.target_month AND m.target_month < p.to_date AND p.mrr > 0
    GROUP BY 1, 2
),

won AS (
    SELECT
        CAST(DATE_TRUNC('month', closed_date) AS DATE) AS target_month,
        currency_code,
        SUM(amount) AS actual
    FROM {{ live('dim_opportunity') }} AS o
    WHERE is_current AND is_won
    GROUP BY 1, 2
),

scored AS (
    SELECT
        f.forecast_kind,
        f.currency_code,
        f.amount AS forecast,
        (YEAR(f.target_month) - YEAR(f.forecast_date)) * 12
        + MONTH(f.target_month) - MONTH(f.forecast_date) AS months_ahead,
        COALESCE(CASE f.forecast_kind
            WHEN 'finance' THEN l.actual
            WHEN 'recurring revenue' THEN r.actual ELSE w.actual
        END, 0) AS actual
    FROM finished AS f
    LEFT JOIN ledger AS l
        ON
            f.forecast_kind = 'finance' AND l.target_month = f.target_month
            AND l.legal_entity_key = f.legal_entity_key AND l.gl_account_key = f.gl_account_key
            AND l.cost_center_key IS NOT DISTINCT FROM f.cost_center_key
    LEFT JOIN recurring AS r
        ON
            f.forecast_kind = 'recurring revenue' AND r.target_month = f.target_month
            AND r.currency = f.currency_code
    LEFT JOIN won AS w
        ON
            f.forecast_kind = 'pipeline' AND w.target_month = f.target_month
            AND w.currency_code = f.currency_code
)

SELECT
    forecast_kind,
    currency_code,
    months_ahead,
    COUNT(*) AS forecasts,
    SUM(actual) AS actual_amount,
    SUM(forecast) AS forecast_amount,
    SUM(forecast) - SUM(actual) AS bias,
    SUM(ABS(forecast - actual)) AS absolute_error,
    CASE WHEN SUM(ABS(actual)) <> 0 THEN SUM(ABS(forecast - actual)) / SUM(ABS(actual)) END AS wape
FROM scored
GROUP BY 1, 2, 3
