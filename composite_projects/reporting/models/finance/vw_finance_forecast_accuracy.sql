-- How close loaded forecasts came to what happened, over each past window, by legal entity and
-- currency. Only finished periods that had a forecast count. The trailing windows are calendar
-- months; this quarter and this fiscal year are those of each entity's own ledger calendar, as
-- fiscal years differ between entities. BIAS is forecast less actual (positive: forecast too high);
-- WAPE is the absolute error of every line and period over the absolute actual.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized='view'
) }}

WITH periods AS (
    SELECT
        legal_entity_key,
        legal_entity_name,
        functional_currency_code,
        as_of_date,
        fiscal_year,
        fiscal_period,
        period_end_date,
        period_status,
        actual_amount,
        loaded_forecast
    FROM {{ ref('vw_finance_forecast_period') }}
),

scoreable AS (
    SELECT
        legal_entity_key,
        legal_entity_name,
        functional_currency_code,
        as_of_date,
        fiscal_year,
        fiscal_period,
        period_end_date,
        actual_amount,
        loaded_forecast
    FROM periods
    WHERE period_status = 'actual' AND loaded_forecast IS NOT NULL
),

current_period AS (
    -- the period each entity is in
    SELECT
        legal_entity_key,
        fiscal_year,
        fiscal_period
    FROM periods
    WHERE period_status = 'forecast'
    QUALIFY ROW_NUMBER() OVER (PARTITION BY legal_entity_key ORDER BY period_end_date) = 1
),

windowed AS (
    SELECT
        w.window_code,
        w.window_name,
        s.legal_entity_key,
        s.legal_entity_name,
        s.functional_currency_code,
        s.as_of_date,
        s.actual_amount,
        s.loaded_forecast
    FROM scoreable AS s
    INNER JOIN {{ ref('vw_forecast_window') }} AS w
        ON s.period_end_date BETWEEN w.start_date AND w.end_date
    WHERE w.window_code IN ('TRAILING_3_MONTHS', 'TRAILING_12_MONTHS')
    UNION ALL
    SELECT
        'CURRENT_FISCAL_YEAR',
        'This fiscal year',
        s.legal_entity_key,
        s.legal_entity_name,
        s.functional_currency_code,
        s.as_of_date,
        s.actual_amount,
        s.loaded_forecast
    FROM scoreable AS s
    INNER JOIN current_period AS c
        ON c.legal_entity_key = s.legal_entity_key AND c.fiscal_year = s.fiscal_year
    UNION ALL
    SELECT
        'CURRENT_QUARTER',
        'This fiscal quarter',
        s.legal_entity_key,
        s.legal_entity_name,
        s.functional_currency_code,
        s.as_of_date,
        s.actual_amount,
        s.loaded_forecast
    FROM scoreable AS s
    INNER JOIN current_period AS c
        ON
            c.legal_entity_key = s.legal_entity_key AND c.fiscal_year = s.fiscal_year
            AND CEIL(c.fiscal_period / 3.0) = CEIL(s.fiscal_period / 3.0)
)

SELECT
    window_code,
    window_name,
    legal_entity_key,
    legal_entity_name,
    functional_currency_code,
    as_of_date,
    COUNT(*) AS forecasts,
    SUM(actual_amount) AS actual_amount,
    SUM(loaded_forecast) AS forecast_amount,
    SUM(loaded_forecast) - SUM(actual_amount) AS bias,
    SUM(ABS(loaded_forecast - actual_amount)) AS absolute_error,
    CASE
        WHEN SUM(ABS(actual_amount)) <> 0
            THEN SUM(ABS(loaded_forecast - actual_amount)) / SUM(ABS(actual_amount))
    END AS wape
FROM windowed
GROUP BY 1, 2, 3, 4, 5, 6
