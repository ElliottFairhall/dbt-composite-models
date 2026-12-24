-- Actual, budget and forecast by legal entity, cost centre, account and period, as of one date (var
-- forecast_as_of_date, today when unset). A period that has ended is actual. A period still open takes
-- the loaded forecast where there is one, otherwise the line's average over the last three periods
-- that ended (run rate). Amounts are signed as in the ledger (debits positive). Set
-- budget_scenario_version and forecast_scenario_version when more than one version is loaded.
{{ config(
    enabled=var('reporting', true) and (var('domains', none) is none or ('finance' in var('domains'))),
    materialized='view'
) }}
{%- set budget_version = var('budget_scenario_version', none) %}
{%- set forecast_version = var('forecast_scenario_version', none) %}

WITH anchor AS (
    {{ forecast_anchor() }}
),

balances AS (
    SELECT
        b.legal_entity_id,
        b.legal_entity_key,
        b.cost_center_key,
        b.gl_account_key,
        b.functional_currency_code,
        b.fiscal_year,
        b.fiscal_period,
        MAX(CAST(b.period_end_date AS DATE)) AS period_end_date,
        SUM(CASE WHEN b.scenario = 'Actual' THEN b.period_net ELSE 0 END) AS actual_amount,
        SUM(CASE
            WHEN
                b.scenario = 'Budget'
                {%- if budget_version %} AND b.SCENARIO_VERSION = '{{ budget_version }}'{% endif %}
                THEN b.period_net
            ELSE 0
        END) AS budget_amount,
        SUM(CASE
            WHEN
                b.scenario = 'Forecast'
                {%- if forecast_version %} AND b.SCENARIO_VERSION = '{{ forecast_version }}'{% endif %}
                THEN b.period_net
        END) AS loaded_forecast
    FROM {{ current_keys('fact_gl_period_balance') }} AS b
    GROUP BY 1, 2, 3, 4, 5, 6, 7
),

periods AS (
    -- one end date a period: the accounting calendar's, else the latest a balance gives.
    -- Adjustment periods take no run rate
    SELECT
        legal_entity_id,
        fiscal_year,
        fiscal_period,
        COALESCE(MAX(calendar_end), MAX(balance_end)) AS period_end_date,
        MAX(is_adjustment) AS is_adjustment
    FROM (
        SELECT
            legal_entity_id,
            fiscal_year,
            fiscal_period,
            CAST(NULL AS DATE) AS calendar_end,
            period_end_date AS balance_end,
            0 AS is_adjustment
        FROM balances
        UNION ALL
        SELECT
            legal_entity_id,
            fiscal_year,
            fiscal_period,
            CAST(period_end_date AS DATE),
            CAST(NULL AS DATE),
            CASE WHEN is_adjustment_period THEN 1 ELSE 0 END
        FROM {{ live('dim_accounting_period') }} AS p
    ) AS known
    GROUP BY 1, 2, 3
),

recent AS (
    -- the last three periods of each entity that have ended
    SELECT
        p.legal_entity_id,
        p.fiscal_year,
        p.fiscal_period
    FROM periods AS p
    CROSS JOIN anchor AS a
    WHERE p.period_end_date < a.as_of_date AND p.is_adjustment = 0
    QUALIFY ROW_NUMBER() OVER (PARTITION BY p.legal_entity_id ORDER BY p.period_end_date DESC) <= 3
),

recent_count AS (
    SELECT
        legal_entity_id,
        COUNT(*) AS periods
    FROM recent
    GROUP BY 1
),

run_rate AS (
    -- a period with nothing posted counts as zero
    SELECT
        b.legal_entity_id,
        b.legal_entity_key,
        b.cost_center_key,
        b.gl_account_key,
        b.functional_currency_code,
        SUM(b.actual_amount) / MAX(n.periods) AS run_rate
    FROM balances AS b
    INNER JOIN recent AS r
        ON
            r.legal_entity_id = b.legal_entity_id AND r.fiscal_year = b.fiscal_year
            AND r.fiscal_period = b.fiscal_period
    INNER JOIN recent_count AS n ON n.legal_entity_id = b.legal_entity_id
    GROUP BY 1, 2, 3, 4, 5
),

line_years AS (
    SELECT DISTINCT
        legal_entity_id,
        legal_entity_key,
        cost_center_key,
        gl_account_key,
        functional_currency_code,
        fiscal_year
    FROM balances
)

SELECT
    l.legal_entity_key,
    e.legal_entity_name,
    l.cost_center_key,
    c.cost_center_name,
    l.gl_account_key,
    g.account_number,
    g.account_name,
    g.account_type,
    l.functional_currency_code,
    l.fiscal_year,
    p.fiscal_period,
    p.period_end_date,
    a.as_of_date,
    CASE WHEN p.period_end_date < a.as_of_date THEN 'actual' ELSE 'forecast' END AS period_status,
    COALESCE(b.actual_amount, 0) AS actual_amount,
    COALESCE(b.budget_amount, 0) AS budget_amount,
    b.loaded_forecast,
    CASE
        WHEN p.period_end_date < a.as_of_date THEN COALESCE(b.actual_amount, 0)
        WHEN b.loaded_forecast IS NOT NULL THEN b.loaded_forecast
        WHEN p.is_adjustment = 1 THEN 0
        ELSE COALESCE(r.run_rate, 0)
    END AS outturn_amount,
    CASE
        WHEN p.period_end_date < a.as_of_date THEN 'actual'
        WHEN b.loaded_forecast IS NOT NULL THEN 'loaded forecast'
        ELSE 'run rate'
    END AS outturn_basis
FROM line_years AS l
INNER JOIN periods AS p
    ON p.legal_entity_id = l.legal_entity_id AND p.fiscal_year = l.fiscal_year
CROSS JOIN anchor AS a
LEFT JOIN balances AS b
    ON
        b.legal_entity_key = l.legal_entity_key
        AND b.cost_center_key IS NOT DISTINCT FROM l.cost_center_key
        AND b.gl_account_key = l.gl_account_key
        AND b.functional_currency_code = l.functional_currency_code
        AND b.fiscal_year = p.fiscal_year
        AND b.fiscal_period = p.fiscal_period
LEFT JOIN run_rate AS r
    ON
        r.legal_entity_key = l.legal_entity_key
        AND r.cost_center_key IS NOT DISTINCT FROM l.cost_center_key
        AND r.gl_account_key = l.gl_account_key
        AND r.functional_currency_code = l.functional_currency_code
INNER JOIN {{ source('pub_finance', 'dim_gl_account') }} AS g
    ON g.gl_account_key = l.gl_account_key
LEFT JOIN {{ current_keys('dim_cost_center') }} AS c
    ON c.cost_center_key = l.cost_center_key
LEFT JOIN {{ current_keys('dim_legal_entity') }} AS e
    ON e.legal_entity_key = l.legal_entity_key
