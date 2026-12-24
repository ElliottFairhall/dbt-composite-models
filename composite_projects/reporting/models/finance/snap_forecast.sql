-- Each forecast as it was made, so it can be scored once the period has happened. One row per
-- forecast date, kind, line and future month; a second run on the same day replaces that day's rows.
-- full_refresh is off: this history cannot be rebuilt from the sources.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains') and 'sales_crm' in var('domains') and 'subscriptions' in var('domains'))),
    materialized='incremental',
    unique_key='forecast_snapshot_key',
    full_refresh=false
) }}

WITH forecasts AS (
    SELECT
        as_of_date AS forecast_date,
        'finance' AS forecast_kind,
        legal_entity_key,
        cost_center_key,
        gl_account_key,
        functional_currency_code AS currency_code,
        CAST(DATE_TRUNC('month', period_end_date) AS DATE) AS target_month,
        SUM(outturn_amount) AS amount
    FROM {{ ref('vw_finance_forecast_period') }}
    WHERE period_status = 'forecast'
    GROUP BY 1, 2, 3, 4, 5, 6, 7
    UNION ALL
    SELECT
        a.as_of_date,
        k.forecast_kind,
        CAST(NULL AS VARCHAR),
        CAST(NULL AS VARCHAR),
        CAST(NULL AS VARCHAR),
        r.currency_code,
        r.month_start,
        CASE k.forecast_kind
            WHEN 'recurring revenue' THEN r.contracted_recurring_revenue
            ELSE r.weighted_pipeline
        END
    FROM {{ ref('vw_revenue_forecast') }} AS r
    CROSS JOIN (
        SELECT 'recurring revenue' AS forecast_kind
        UNION ALL
        SELECT 'pipeline'
    ) AS k
    CROSS JOIN ({{ forecast_anchor() }}) AS a
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['FORECAST_DATE', 'FORECAST_KIND', 'LEGAL_ENTITY_KEY', 'COST_CENTER_KEY', 'GL_ACCOUNT_KEY', 'CURRENCY_CODE', 'TARGET_MONTH']) }}
        AS forecast_snapshot_key,
    forecast_date,
    forecast_kind,
    legal_entity_key,
    cost_center_key,
    gl_account_key,
    currency_code,
    target_month,
    amount
FROM forecasts
