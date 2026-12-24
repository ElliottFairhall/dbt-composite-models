-- The year side by side for each line: actual to date, forecast for the rest, the expected outturn
-- and the budget, from vw_finance_forecast_period. VARIANCE_TO_BUDGET is outturn less budget, signed
-- as in the ledger.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized='view'
) }}

SELECT
    LEGAL_ENTITY_KEY,
    COST_CENTER_KEY,
    GL_ACCOUNT_KEY,
    LEGAL_ENTITY_NAME,
    COST_CENTER_NAME,
    ACCOUNT_NUMBER,
    ACCOUNT_NAME,
    ACCOUNT_TYPE,
    FUNCTIONAL_CURRENCY_CODE,
    FISCAL_YEAR,
    AS_OF_DATE,
    COUNT(CASE WHEN PERIOD_STATUS = 'actual' THEN 1 END) AS ACTUAL_PERIODS,
    COUNT(CASE WHEN PERIOD_STATUS = 'forecast' THEN 1 END) AS FORECAST_PERIODS,
    SUM(CASE WHEN PERIOD_STATUS = 'actual' THEN OUTTURN_AMOUNT ELSE 0 END) AS ACTUAL_TO_DATE,
    SUM(CASE WHEN PERIOD_STATUS = 'forecast' THEN OUTTURN_AMOUNT ELSE 0 END) AS FORECAST_REMAINING,
    SUM(OUTTURN_AMOUNT) AS OUTTURN_AMOUNT,
    SUM(CASE WHEN PERIOD_STATUS = 'actual' THEN BUDGET_AMOUNT ELSE 0 END) AS BUDGET_TO_DATE,
    SUM(BUDGET_AMOUNT) AS BUDGET_AMOUNT,
    SUM(OUTTURN_AMOUNT) - SUM(BUDGET_AMOUNT) AS VARIANCE_TO_BUDGET
FROM {{ ref('vw_finance_forecast_period') }}
GROUP BY
    LEGAL_ENTITY_KEY, COST_CENTER_KEY, GL_ACCOUNT_KEY, LEGAL_ENTITY_NAME, COST_CENTER_NAME, ACCOUNT_NUMBER, ACCOUNT_NAME, ACCOUNT_TYPE,
    FUNCTIONAL_CURRENCY_CODE, FISCAL_YEAR, AS_OF_DATE
