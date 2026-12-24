-- New report: actual against budget and forecast by legal entity, period, cost centre and account.
-- Amounts are signed (debits positive), so for income and expense lines the actual is favourable
-- when it is at or below the budget: less cost, or more (negative) revenue. Set
-- budget_scenario_version and forecast_scenario_version when more than one version is loaded.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized=('dynamic_table' if target.type == 'snowflake' else 'table'),
    refresh_mode=var('report_refresh_mode', 'INCREMENTAL'),
    target_lag='1 hour',
    snowflake_warehouse=var('reporting_warehouse', target.get('warehouse'))
) }}

{%- set budget_version = var('budget_scenario_version', none) %}
{%- set forecast_version = var('forecast_scenario_version', none) %}

WITH pivoted AS (
    SELECT
        b.legal_entity_key,
        b.fiscal_year,
        b.fiscal_period,
        b.cost_center_key,
        b.gl_account_key,
        b.functional_currency_code,
        SUM(CASE WHEN b.scenario = 'Actual' THEN b.period_net ELSE 0 END) AS actual_amount,
        SUM(CASE
            WHEN
                b.scenario = 'Budget'
                {%- if budget_version %} AND b.SCENARIO_VERSION = '{{ budget_version }}'{% endif %}
                THEN b.period_net
            ELSE 0
        END)                                AS budget_amount,
        SUM(CASE
            WHEN
                b.scenario = 'Forecast'
                {%- if forecast_version %} AND b.SCENARIO_VERSION = '{{ forecast_version }}'{% endif %}
                THEN b.period_net
            ELSE 0
        END)                                AS forecast_amount,
        MAX(CASE WHEN b.scenario = 'Budget' THEN 1 ELSE 0 END)           AS has_budget
    FROM {{ current_keys('fact_gl_period_balance') }} AS b
    GROUP BY
        b.legal_entity_key,
        b.fiscal_year,
        b.fiscal_period,
        b.cost_center_key,
        b.gl_account_key,
        b.functional_currency_code
)

SELECT
    p.legal_entity_key,
    e.legal_entity_name,
    p.fiscal_year,
    p.fiscal_period,
    p.cost_center_key,
    c.cost_center_name,
    c.function_name,
    p.gl_account_key,
    a.account_number,
    a.account_name,
    a.account_type,
    a.financial_statement,
    p.functional_currency_code,
    p.actual_amount,
    p.budget_amount,
    p.forecast_amount,
    p.actual_amount - p.budget_amount                                 AS budget_variance,
    CASE
        WHEN p.budget_amount <> 0
            THEN (p.actual_amount - p.budget_amount) / ABS(p.budget_amount)
    END AS budget_variance_pct,
    p.actual_amount - p.forecast_amount                               AS forecast_variance,
    CASE
        WHEN a.account_type IN ('Revenue', 'Income', 'Expense', 'Cost of Sales')
            THEN p.actual_amount <= p.budget_amount
    END                  AS is_favourable,
    p.has_budget = 1                                                  AS has_budget
FROM pivoted AS p
INNER JOIN {{ source('pub_finance', 'dim_gl_account') }} AS a
    ON p.gl_account_key = a.gl_account_key
LEFT JOIN {{ current_keys('dim_cost_center') }} AS c
    ON p.cost_center_key = c.cost_center_key
LEFT JOIN {{ current_keys('dim_legal_entity') }} AS e
    ON p.legal_entity_key = e.legal_entity_key
